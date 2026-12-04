$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter is not on PATH.' }
# Generate Android platform files using your installed Flutter SDK.
$source = Get-Content 'lib/main.dart' -Raw
$pubspec = Get-Content 'pubspec.yaml' -Raw
flutter create --platforms=android --org com.groveapp --project-name grove --no-pub .
if ($LASTEXITCODE -ne 0) { throw 'flutter create failed' }
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'lib/main.dart'), $source, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'pubspec.yaml'), $pubspec, [Text.UTF8Encoding]::new($false))
$manifest = 'android/app/src/main/AndroidManifest.xml'
(Get-Content $manifest -Raw).Replace('android:label="grove"','android:label="Grove"') | Set-Content $manifest -Encoding utf8
if (Test-Path 'test/widget_test.dart') { Remove-Item 'test/widget_test.dart' }
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed' }
flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw 'APK build failed' }
Write-Host 'APK: build/app/outputs/flutter-apk/app-release.apk'
