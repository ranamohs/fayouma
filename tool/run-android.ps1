$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot)
$tools = Join-Path $root 'android-tools'
$env:ANDROID_HOME = Join-Path $tools 'sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:JAVA_HOME = (Get-ChildItem $tools -Directory -Filter 'jdk17*' | Select-Object -First 1).FullName
$env:Path = "$env:JAVA_HOME\bin;$env:ANDROID_HOME\platform-tools;$env:ANDROID_HOME\emulator;$root\flutter-sdk\bin;$env:Path"
Set-Location (Split-Path $PSScriptRoot)
# Kotlin cannot relativize plugin sources on C: against a checkout on E:.
$pubCache = if ($env:PUB_CACHE) { $env:PUB_CACHE } else { "$env:LOCALAPPDATA\Pub\Cache" }
if ([IO.Path]::GetPathRoot($pubCache) -ne [IO.Path]::GetPathRoot($root)) {
    $env:GRADLE_OPTS = "$env:GRADLE_OPTS -Dorg.gradle.project.kotlin.incremental=false"
}
$name = 'Fayouma_API_33'
$image = 'system-images;android-33;default;x86_64'
if (!(Test-Path "$env:ANDROID_HOME\system-images\android-33\default\x86_64\package.xml")) {
    & "$tools\cmdline-tools\bin\sdkmanager.bat" "--sdk_root=$env:ANDROID_HOME" 'platform-tools' 'emulator' $image 'platforms;android-36' 'build-tools;35.0.0'
    if ($LASTEXITCODE) { throw 'Android SDK installation failed' }
}
if ($name -notin @(emulator.exe -list-avds)) {
    'no' | & "$env:ANDROID_HOME\cmdline-tools\latest\bin\avdmanager.bat" create avd -n $name -k $image -d pixel_5
    if ($LASTEXITCODE) { throw 'Could not create Fayouma emulator' }
}
function Find-FayoumaDevice {
    foreach ($line in (adb.exe devices)) {
        if ($line -match '^(emulator-\d+)\s+device$') {
            $serial = $Matches[1]
            if ((adb.exe -s $serial shell getprop ro.boot.qemu.avd_name) -eq $name) { return $serial }
        }
    }
}
adb.exe start-server
$device = Find-FayoumaDevice
if (!$device) {
    $acceleration = @(emulator.exe -accel-check)
    Write-Host ($acceleration -join ' ')
    if ($LASTEXITCODE -or '0' -notin $acceleration) { throw 'Restart Windows to activate Windows Hypervisor Platform.' }
    $process = Start-Process emulator.exe -ArgumentList '-avd',$name,'-gpu','auto','-no-boot-anim' -PassThru
}
$deadline = (Get-Date).AddMinutes(6)
while (!$device -or (adb.exe -s $device shell getprop sys.boot_completed) -ne '1') {
    if ($process.HasExited -or (Get-Date) -gt $deadline) { throw 'Emulator did not boot' }
    Start-Sleep -Seconds 3
    $device = Find-FayoumaDevice
}
flutter.bat run -d $device -t lib/main_preview.dart --dart-define=DIRECTORY_PREVIEW=true
exit $LASTEXITCODE
