#!/bin/bash
# ---------------------------------------------------------------------------
# Creates a clickable macOS .app shortcut in ~/Applications/ that runs launch.sh.
# Defaults to SAFE OFFLINE MODE (--offline / -insecure).
#
# Usage:
#   bash make-app.sh                 # creates ~/Applications/CS2 Offline (Wine).app
#   bash make-app.sh --online        # creates ~/Applications/CS2 Online (Wine).app (AT YOUR OWN RISK)
# ---------------------------------------------------------------------------
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
MODE="offline"
NAME="CS2 Offline (Wine)"

while [ $# -gt 0 ]; do
  case "$1" in
    --offline) MODE="offline"; NAME="CS2 Offline (Wine)"; shift ;;
    --online)  MODE="online";  NAME="CS2 Online (Wine)";  shift ;;
    -h|--help)
      echo "Usage: bash make-app.sh [--offline | --online]"
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'. Use --offline or --online." >&2
      exit 1
      ;;
  esac
done

APP="$HOME/Applications/$NAME.app"
BUNDLE_ID="com.community.cs2onmacoswine.${MODE}"
ESCAPED_DIR="$(printf '%q' "$DIR/launch.sh")"

mkdir -p "$APP/Contents/MacOS"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>${NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${NAME}</string>
    <key>CFBundleExecutable</key>
    <string>run</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

cat > "$APP/Contents/MacOS/run" <<EOF
#!/bin/bash
set -euo pipefail
exec ${ESCAPED_DIR} --${MODE}
EOF

chmod +x "$APP/Contents/MacOS/run"
echo "==> Created shortcut: $APP"
echo "    Mode: --${MODE}"
