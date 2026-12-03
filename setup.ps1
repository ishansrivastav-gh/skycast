# One-time project setup for Windows (PowerShell).
# Generates android/ and ios/ folders and adds the permissions SkyCast needs.
# Run from the project folder:  powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "Flutter was not found in PATH. Install it: https://docs.flutter.dev/get-started/install"
  exit 1
}

Write-Host "==> Generating android/ and ios/ platform folders"
flutter create --project-name skycast --org com.skycast --platforms=android,ios .

$manifest = "android/app/src/main/AndroidManifest.xml"
$text = Get-Content $manifest -Raw
if ($text -notmatch "ACCESS_COARSE_LOCATION") {
  Write-Host "==> Adding Internet + location permissions to AndroidManifest.xml"
  $perms = @"
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
"@
  $text = [regex]::Replace($text, '(<manifest[^>]*>)', "`$1`r`n$perms", 1)
  Set-Content -Path $manifest -Value $text -NoNewline
}

$plist = "ios/Runner/Info.plist"
if (Test-Path $plist) {
  $p = Get-Content $plist -Raw
  if ($p -notmatch "NSLocationWhenInUseUsageDescription") {
    Write-Host "==> Adding location usage description to Info.plist"
    $entry = "`t<key>NSLocationWhenInUseUsageDescription</key>`r`n`t<string>SkyCast uses your location to show local weather.</string>`r`n</dict>"
    $idx = $p.LastIndexOf("</dict>")
    $p = $p.Substring(0, $idx) + $entry + $p.Substring($idx + 7)
    Set-Content -Path $plist -Value $p -NoNewline
  }
}

Write-Host "==> Installing packages"
flutter pub get

Write-Host ""
Write-Host "Done. Run the app with:  flutter run"
Write-Host "Run checks with:         flutter analyze; flutter test"
