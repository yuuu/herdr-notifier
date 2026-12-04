#!/bin/sh
# Build HerdrNotifier.app and install it.
#   PREFIX     where to put the app (default: ~/Applications)
#   BUNDLE_ID  the app's bundle identifier (default: io.github.yuuu.herdr-notifier)
#   HERDR_APP  the Herdr app, to copy its icon from (default: /Applications/Herdr.app)
set -eu
cd "$(dirname "$0")"
PREFIX="${PREFIX:-$HOME/Applications}"
BUNDLE_ID="${BUNDLE_ID:-io.github.yuuu.herdr-notifier}"
HERDR_APP="${HERDR_APP:-/Applications/Herdr.app}"
APP="$PREFIX/HerdrNotifier.app"

rm -rf build
mkdir -p build/HerdrNotifier.app/Contents/MacOS build/HerdrNotifier.app/Contents/Resources
swiftc -O Sources/main.swift -o build/HerdrNotifier.app/Contents/MacOS/HerdrNotifier
sed "s/@BUNDLE_ID@/$BUNDLE_ID/" Info.plist.in > build/HerdrNotifier.app/Contents/Info.plist

# The icon is Herdr's and is not part of this repository: copy it from the installed app.
ICON="$HERDR_APP/Contents/Resources/Herdr.icns"
if [ -f "$ICON" ]; then
  cp "$ICON" build/HerdrNotifier.app/Contents/Resources/AppIcon.icns
else
  echo "warning: $ICON not found; building without an icon" >&2
fi

codesign --force --sign - build/HerdrNotifier.app
mkdir -p "$PREFIX"
rm -rf "$APP"
mv build/HerdrNotifier.app "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
echo "installed: $APP"
