# Run after an Android emulator is fully booted.
$adbPath = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$apkPath = Join-Path $PSScriptRoot 'frontend\build\app\outputs\flutter-apk\app-debug.apk'
& $adbPath -s emulator-5554 wait-for-device
$bootDeadline = (Get-Date).AddMinutes(5)
while ((& $adbPath -s emulator-5554 shell getprop sys.boot_completed) -notmatch '1') {
    if ((Get-Date) -gt $bootDeadline) { throw 'Android did not finish booting within five minutes.' }
    Start-Sleep -Seconds 2
}
& $adbPath install -r $apkPath
if ($LASTEXITCODE -eq 0) { & $adbPath shell am start -n com.example.frontend/.MainActivity }
