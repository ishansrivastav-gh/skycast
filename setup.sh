#!/usr/bin/env bash
# One-time project setup for macOS / Linux / Git Bash.
# Generates android/ and ios/ folders and adds the permissions SkyCast needs.
set -e
cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter was not found in PATH. Install it: https://docs.flutter.dev/get-started/install"
  exit 1
fi

echo "==> Generating android/ and ios/ platform folders"
flutter create --project-name skycast --org com.skycast --platforms=android,ios .

MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q "ACCESS_COARSE_LOCATION" "$MANIFEST"; then
  echo "==> Adding Internet + location permissions to AndroidManifest.xml"
  awk '
    { print }
    /<manifest/ && !done {
      print "    <uses-permission android:name=\"android.permission.INTERNET\" />"
      print "    <uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\" />"
      print "    <uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\" />"
      done = 1
    }
  ' "$MANIFEST" > "$MANIFEST.tmp" && mv "$MANIFEST.tmp" "$MANIFEST"
fi

PLIST=ios/Runner/Info.plist
if [ -f "$PLIST" ] && ! grep -q "NSLocationWhenInUseUsageDescription" "$PLIST"; then
  echo "==> Adding location usage description to Info.plist"
  awk '
    /<\/dict>/ { last = NR }
    { lines[NR] = $0 }
    END {
      for (i = 1; i <= NR; i++) {
        if (i == last) {
          print "\t<key>NSLocationWhenInUseUsageDescription</key>"
          print "\t<string>SkyCast uses your location to show local weather.</string>"
        }
        print lines[i]
      }
    }
  ' "$PLIST" > "$PLIST.tmp" && mv "$PLIST.tmp" "$PLIST"
fi

echo "==> Installing packages"
flutter pub get

echo ""
echo "Done. Run the app with:  flutter run"
echo "Run checks with:         flutter analyze && flutter test"
