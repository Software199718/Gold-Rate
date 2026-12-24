// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  test('Parses live feed and rejects malformed numbers', () {
    final rows = parseRates(
      '\t30612\tGOLD  FUTURE\t129602\t129635\t130000\t128000\tdefault\ninvalid\n\tbad\tInvalid\tNaN\t2\t3\t4',
    );
    expect(rows, hasLength(1));
    expect(rows.single.name, 'GOLD FUTURE');
    expect(rows.single.bid, 129602);
    expect(rows.single.high, 130000);
    expect(rows.single.low, 128000);
  });
  testWidgets('Changed prices flash and return to plain', (tester) async {
    Widget price(double value) => MaterialApp(home: TickPrice(value: value));
    Color? color() =>
        (tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration
                as BoxDecoration)
            .color;
    await tester.pumpWidget(price(100));
    await tester.pumpWidget(price(99));
    await tester.pump(const Duration(milliseconds: 100));
    expect(color(), red);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));
    expect(color(), cream);
    await tester.pumpWidget(price(101));
    await tester.pump(const Duration(milliseconds: 100));
    expect(color(), teal);
    await tester.pumpWidget(const SizedBox());
  });
}
