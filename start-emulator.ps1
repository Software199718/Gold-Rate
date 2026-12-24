$env:ANDROID_AVD_HOME = Join-Path $PSScriptRoot '.android-avd'
$emulatorPath = Join-Path $env:LOCALAPPDATA 'Android\Sdk\emulator\emulator.exe'
& $emulatorPath -accel-check
if ($LASTEXITCODE -ne 0) { throw 'Android emulator hardware acceleration is unavailable.' }
Start-Process -FilePath $emulatorPath -ArgumentList '-avd Frontend -port 5554 -accel on -gpu swiftshader -no-snapshot -no-boot-anim -memory 1536 -cores 2 -feature -Vulkan' -WindowStyle Normal -RedirectStandardOutput (Join-Path $PSScriptRoot '.android-avd\emulator-run.log') -RedirectStandardError (Join-Path $PSScriptRoot '.android-avd\emulator-error.log')
