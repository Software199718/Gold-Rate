$ErrorActionPreference = 'Stop'
$adbPath = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
if ((& $adbPath devices | Out-String) -notmatch 'emulator-5554\s') {
    & (Join-Path $PSScriptRoot 'start-emulator.ps1')
}
$deadline = (Get-Date).AddMinutes(5)
Write-Host 'Waiting for Android emulator-5554 to finish booting...'
while ((Get-Date) -lt $deadline) {
    $devices = & $adbPath devices | Out-String
    if ($devices -match 'emulator-5554\s+device\b') {
        $booted = & $adbPath -s emulator-5554 shell getprop sys.boot_completed 2>$null
        if ("$booted".Trim() -eq '1') {
            Write-Host 'Android emulator-5554 is ready.'
            exit 0
        }
    }
    Start-Sleep -Seconds 2
}
throw 'Android emulator-5554 did not boot within five minutes. See .android-avd/emulator-error.log.'
