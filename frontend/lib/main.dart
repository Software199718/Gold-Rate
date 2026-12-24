import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

// Stable Material entry point supported by the installed Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const teal = Color(0xFF006A64);
const gold = Color(0xFFF5C21B);
const red = Color(0xFFA11E1E);
const cream = Color(0xFFFDF4E6);
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: teal,
      systemNavigationBarColor: teal,
    ),
  );
  runApp(const AryanGoldApp());
}

class AryanGoldApp extends StatelessWidget {
  const AryanGoldApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Aryan Gold',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      scaffoldBackgroundColor: cream,
      fontFamily: 'Montserrat',
      colorScheme: const ColorScheme.light(
        primary: teal,
        onPrimary: cream,
        secondary: gold,
        onSecondary: teal,
        error: red,
        onError: cream,
        surface: cream,
        onSurface: teal,
      ),
      dividerColor: gold,
      splashFactory: NoSplash.splashFactory,
    ),
    home: const Home(),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(size: const Size(82, 82), painter: BrandMark()),
      const SizedBox(height: 8),
      const Text(
        'ARYAN GOLD',
        style: TextStyle(
          color: teal,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    ],
  );
}

class BrandMark extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100, s.height / 100);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = red;
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3, 3, 94, 94),
        const Radius.circular(5),
      ),
      p,
    );
    p
      ..strokeWidth = 5
      ..color = gold;
    c.drawRect(const Rect.fromLTWH(8, 8, 84, 84), p);
    p.strokeWidth = 8;
    c.drawArc(
      const Rect.fromLTWH(21, 21, 58, 58),
      .08,
      math.pi * 1.88,
      false,
      p,
    );
    c.drawLine(const Offset(58, 52), const Offset(79, 52), p);
    c.drawRect(const Rect.fromLTWH(0, 46, 19, 7), Paint()..color = cream);
    c.drawRect(const Rect.fromLTWH(81, 46, 19, 7), Paint()..color = cream);
    final a = Path()
      ..moveTo(32, 61)
      ..lineTo(49, 28)
      ..lineTo(69, 65)
      ..lineTo(57, 65)
      ..lineTo(53, 57)
      ..lineTo(43, 57)
      ..lineTo(39, 65)
      ..lineTo(29, 65)
      ..close();
    c.drawPath(a, Paint()..color = gold);
    c.drawPath(
      Path()
        ..moveTo(46, 49)
        ..lineTo(49, 43)
        ..lineTo(52, 49)
        ..close(),
      Paint()..color = cream,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Rate {
  final String code, name;
  final double bid, ask, high, low;
  const Rate(this.code, this.name, this.bid, this.ask, this.high, this.low);
}

List<Rate> parseRates(String text) {
  final rows = <Rate>[];
  for (final line in const LineSplitter().convert(text)) {
    final f = line.split('\t');
    if (f.length < 7 || f[2].trim().isEmpty) continue;
    final nums = f.sublist(3, 7).map(double.tryParse).toList();
    if (nums.any((n) => n == null || !n.isFinite)) continue;
    rows.add(
      Rate(
        f[1].trim(),
        f[2].replaceAll(RegExp(r'\s+'), ' ').trim(),
        nums[0]!,
        nums[1]!,
        nums[2]!,
        nums[3]!,
      ),
    );
  }
  return rows;
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  Timer? poll, clock;
  bool busy = false, failed = false, active = true;
  List<Rate> rows = [];
  DateTime? updated;
  int tab = 0;
  final dismissed = <String>{};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    fetch();
    poll = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (active) fetch();
    });
    clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && active) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active) fetch();
  }

  Future<void> fetch() async {
    if (busy) return;
    busy = true;
    try {
      final req = await client
          .getUrl(
            Uri.parse(
              'https://bcast.aryangold.xyz:7768/VOTSBroadcastStreaming/Services/xml/GetLiveRateByTemplateID/aryan',
            ),
          )
          .timeout(const Duration(seconds: 10));
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw const HttpException('Feed unavailable');
      final parsed = parseRates(
        await res
            .transform(utf8.decoder)
            .join()
            .timeout(const Duration(seconds: 10)),
      );
      if (parsed.isEmpty) throw const FormatException('Empty feed');
      if (mounted) {
        setState(() {
          rows = parsed;
          updated = DateTime.now();
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      busy = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    poll?.cancel();
    clock?.cancel();
    client.close(force: true);
    super.dispose();
  }

  String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
  void account() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: cream,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, color: teal, size: 32),
          const SizedBox(height: 12),
          const Text(
            'Aryan Gold booking desk',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Please contact Aryan Gold to connect your trading account.\n+91 85535 57652',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    // Match the website's feed positions: market 5–6, products 7+, futures 3–4.
    final market = rows
        .skip(5)
        .take(2)
        .where((r) => !dismissed.contains(r.code))
        .toList();
    final products = rows.skip(7).toList();
    final futures = rows.skip(3).take(2).toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: cream,
        title: const Text(
          'ARYAN GOLD',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        actions: [
          IconButton(
            onPressed: account,
            icon: const Icon(Icons.person_outline),
            tooltip: 'Trading account',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: fetch,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 24),
            children: [
              const Center(child: Brand()),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                color: gold,
                child: const Text(
                  'WELCOME FOR EASY WAY OF BULLION TRADING',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: teal,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: failed ? red : teal,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    failed ? 'CONNECTION INTERRUPTED' : 'LIVE RATES',
                    style: TextStyle(
                      color: failed ? red : teal,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    updated == null
                        ? 'Connecting…'
                        : 'Updated ${time(updated!)}',
                    style: const TextStyle(color: teal, fontSize: 10),
                  ),
                ],
              ),
              if (failed)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    updated == null
                        ? 'Unable to reach the live feed. Pull down to retry.'
                        : 'Showing last received rates. Reconnecting…',
                    style: const TextStyle(color: red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              if (tab == 0) ...[
                if (rows.isEmpty && !failed)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(color: teal),
                    ),
                  ),
                for (final r in market)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                    decoration: BoxDecoration(
                      color: teal,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: const TextStyle(
                                  color: cream,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Time : ${time(DateTime.now())}',
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: TickPrice(value: r.bid, dark: true),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 3,
                          child: TickPrice(value: r.ask, dark: true),
                        ),
                        IconButton(
                          onPressed: () =>
                              setState(() => dismissed.add(r.code)),
                          icon: const Icon(Icons.close, size: 16, color: gold),
                          tooltip: 'Hide ${r.name}',
                        ),
                      ],
                    ),
                  ),
                if (products.isNotEmpty)
                  RateTable(rows: products, onTap: account),
                if (futures.isNotEmpty)
                  RateTable(rows: futures, onTap: account),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: gold),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ARYAN UPDATE',
                        style: TextStyle(
                          color: red,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Welcome to Aryan Gold — live gold and silver rates, secure bullion ordering and dedicated customer support.',
                        style: TextStyle(
                          color: teal,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: teal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'START TRADING WITH ARYAN GOLD',
                        style: TextStyle(
                          color: gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Open Your Bullion Account',
                        style: TextStyle(
                          color: cream,
                          fontWeight: FontWeight.w800,
                          fontSize: 23,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Live-rate booking • Secure orders\nDedicated support',
                        style: TextStyle(
                          color: cream,
                          height: 1.8,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: teal,
                        ),
                        onPressed: account,
                        child: const Text('OPEN ACCOUNT'),
                      ),
                    ],
                  ),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: Column(
                    children: [
                      const Icon(Icons.lock_outline, color: teal, size: 40),
                      const SizedBox(height: 16),
                      Text(
                        tab == 1
                            ? 'Connect your trading account to place orders.'
                            : tab == 2
                            ? 'Connect your account to view pending orders.'
                            : 'Contact Aryan Gold\n+91 85535 57652',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: teal, fontSize: 18),
                      ),
                      TextButton(
                        onPressed: account,
                        child: const Text('Contact booking desk'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              const Text(
                'Honesty • Trust • Service • Commitment • Prosperity',
                textAlign: TextAlign.center,
                style: TextStyle(color: teal, fontSize: 10),
              ),
              const SizedBox(height: 10),
              const Text(
                '© ARYAN GOLD',
                textAlign: TextAlign.center,
                style: TextStyle(color: teal, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: teal,
        indicatorColor: gold,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(color: cream, fontSize: 10),
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart, color: cream),
            selectedIcon: Icon(Icons.bar_chart, color: teal),
            label: 'Live Rates',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, color: cream),
            selectedIcon: Icon(Icons.receipt_long_outlined, color: teal),
            label: 'Order',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz, color: cream),
            selectedIcon: Icon(Icons.swap_horiz, color: teal),
            label: 'Pending Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined, color: cream),
            selectedIcon: Icon(Icons.chat_outlined, color: teal),
            label: 'Message',
          ),
        ],
      ),
    );
  }
}

class RateTable extends StatelessWidget {
  final List<Rate> rows;
  final VoidCallback onTap;
  const RateTable({super.key, required this.rows, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      border: Border.all(color: gold),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      children: [
        Container(
          color: gold,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: const Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  'DESCRIPTION',
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'BID',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'ASK',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final r in rows)
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: gold)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      r.name,
                      style: const TextStyle(
                        color: teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        TickPrice(key: ValueKey('${r.code}-bid'), value: r.bid),
                        const SizedBox(height: 6),
                        Text(
                          'L : ${r.low.round()}',
                          style: const TextStyle(color: teal, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        TickPrice(key: ValueKey('${r.code}-ask'), value: r.ask),
                        const SizedBox(height: 6),
                        Text(
                          'H : ${r.high.round()}',
                          style: const TextStyle(color: teal, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class TickPrice extends StatefulWidget {
  final double value;
  final bool dark;
  const TickPrice({super.key, required this.value, this.dark = false});
  @override
  State<TickPrice> createState() => _TickPriceState();
}

class _TickPriceState extends State<TickPrice> {
  int direction = 0;
  Timer? reset;
  @override
  void didUpdateWidget(covariant TickPrice old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      direction = widget.value > old.value ? 1 : -1;
      reset?.cancel();
      reset = Timer(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => direction = 0);
      });
    }
  }

  @override
  void dispose() {
    reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 80),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
    decoration: BoxDecoration(
      color: direction < 0
          ? red
          : direction > 0
          ? (widget.dark ? gold : teal)
          : (widget.dark ? teal : cream),
      borderRadius: BorderRadius.circular(4),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        widget.value.round().toString(),
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: direction < 0
              ? cream
              : direction > 0
              ? (widget.dark ? teal : cream)
              : (widget.dark ? cream : teal),
        ),
      ),
    ),
  );
}
