#!/bin/bash
# Builds the current checkout and opens it in the iOS Simulator.
# It installs over the existing app and never erases or uninstalls anything,
# so characters saved in the simulator are kept.

set -euo pipefail

DEVICE="iPhone 18 Pro"
OS_VERSION=""
CONFIGURATION="Debug"
APPEARANCE=""
LANGUAGE=""
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: run_simulator.sh [options]

  --device NAME     Simulator name (default: "iPhone 18 Pro")
  --os VERSION      iOS version, such as 18.5 (default: newest installed with that device)
  --dark, --light   Set the simulator's appearance (default: leave it as it is)
  --language CODE   Open the app in this language, such as pt-BR (this launch only)
  --release         Build Release, which uses the production API (default: Debug, dev API)
  --dry-run         Show what would be built and where, then stop
  --list            List the installed simulators, then stop

Exit codes: 1 build or launch failed, 2 wrong usage, 3 simulator not found
EOF
}

# Prints "UDID<TAB>name<TAB>iOS version<TAB>state" for the newest match, or exits with 3.
find_simulator() {
    xcrun simctl list devices available -j | python3 -c '
import json, re, sys

name, wanted = sys.argv[1], sys.argv[2]
found = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"\.iOS-([\d-]+)$", runtime)
    if not match:
        continue
    version = tuple(int(part) for part in match.group(1).split("-"))
    for device in devices:
        found.append((version, device["name"], device["udid"], device["state"]))

def text(version):
    return ".".join(str(part) for part in version)

if name == "--list":
    for version, device, _, state in sorted(found):
        print(f"iOS {text(version)}  {device}" + ("  (running)" if state == "Booted" else ""))
    sys.exit(0)

matches = [
    entry for entry in found
    if entry[1].lower() == name.lower() and (not wanted or text(entry[0]) == wanted)
]
if not matches:
    sys.exit(3)
version, device, udid, state = max(matches)
print("\t".join((udid, device, text(version), state)))
' "$1" "${2:-}"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --device|--os|--language)
            if [ $# -lt 2 ]; then
                echo "error: $1 needs a value" >&2
                exit 2
            fi
            case "$1" in
                --device) DEVICE="$2" ;;
                --os) OS_VERSION="$2" ;;
                --language) LANGUAGE="$2" ;;
            esac
            shift 2 ;;
        --dark) APPEARANCE="dark"; shift ;;
        --light) APPEARANCE="light"; shift ;;
        --release) CONFIGURATION="Release"; shift ;;
        --dry-run) DRY_RUN=1; shift ;;
        --list) find_simulator --list; exit 0 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "error: unknown option $1" >&2; usage >&2; exit 2 ;;
    esac
done

cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

if ! SIMULATOR=$(find_simulator "$DEVICE" "$OS_VERSION"); then
    echo "error: no simulator named \"$DEVICE\"${OS_VERSION:+ with iOS $OS_VERSION}. Installed simulators:" >&2
    find_simulator --list >&2
    exit 3
fi
IFS=$'\t' read -r UDID DEVICE OS_VERSION STATE <<< "$SIMULATOR"

BRANCH=$(git branch --show-current)
COMMIT=$(git rev-parse --short HEAD)
CHANGES=""
if [ -n "$(git status --porcelain)" ]; then
    CHANGES=", with uncommitted changes"
fi
if [ "$CONFIGURATION" = "Release" ]; then API="production API"; else API="dev API"; fi

DERIVED_DATA="build/simulator"
LOG="$DERIVED_DATA/build.log"
APP="$DERIVED_DATA/Build/Products/$CONFIGURATION-iphonesimulator/Tibia More.app"

echo "Branch:    ${BRANCH:-detached HEAD} ($COMMIT$CHANGES)"
echo "Build:     $CONFIGURATION, $API"
echo "Simulator: $DEVICE, iOS $OS_VERSION ($UDID)"

if [ "$DRY_RUN" = 1 ]; then
    exit 0
fi

mkdir -p "$DERIVED_DATA"
echo "Building..."
if ! xcodebuild build \
    -project "Tibia More.xcodeproj" \
    -scheme "Tibia More" \
    -configuration "$CONFIGURATION" \
    -destination "id=$UDID" \
    -derivedDataPath "$DERIVED_DATA" > "$LOG" 2>&1; then
    echo "error: the build failed. Nothing was installed." >&2
    # Errors in a source file explain the most. Then any other error, then the end of the log.
    if grep -qE '^/.*:[0-9]+:[0-9]+: (fatal )?error: ' "$LOG"; then
        grep -E '^/.*:[0-9]+:[0-9]+: (fatal )?error: ' "$LOG" | awk '!seen[$0]++' | sed "s|^.*$(basename "$PWD")/||" >&2
    elif grep -qE '(^|[: ])error: ' "$LOG"; then
        grep -E '(^|[: ])error: ' "$LOG" | awk '!seen[$0]++' >&2
    else
        tail -n 30 "$LOG" >&2
    fi
    echo "Full log: $LOG" >&2
    exit 1
fi

read_plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$APP/Info.plist"; }
BUNDLE_ID=$(read_plist CFBundleIdentifier)
VERSION=$(read_plist CFBundleShortVersionString)
BUILD=$(read_plist CFBundleVersion)

if [ "$STATE" != "Booted" ]; then
    # Another process may have started it while the app was building.
    xcrun simctl boot "$UDID" 2>/dev/null || true
fi
xcrun simctl bootstatus "$UDID" > /dev/null

# Xcode 27 replaced the Simulator app with Device Hub, which has no documented way
# to preselect a device. The app runs either way, so a missing window isn't an error.
DEVELOPER_DIR_PATH=$(xcode-select -p)
WINDOW_NOTE=""
if [ -d "$DEVELOPER_DIR_PATH/Applications/Simulator.app" ]; then
    open -a "$DEVELOPER_DIR_PATH/Applications/Simulator.app" --args -CurrentDeviceUDID "$UDID" || true
elif open -a "$DEVELOPER_DIR_PATH/../Applications/DeviceHub.app" 2>/dev/null; then
    WINDOW_NOTE="Window:    Device Hub. Pick $DEVICE ($OS_VERSION) there if another device is showing"
else
    WINDOW_NOTE="Window:    couldn't open the simulator window. Open it from Xcode"
fi

if [ -n "$APPEARANCE" ]; then
    xcrun simctl ui "$UDID" appearance "$APPEARANCE"
fi

LAUNCH_ARGUMENTS=()
if [ -n "$LANGUAGE" ]; then
    LAUNCH_ARGUMENTS=(-AppleLanguages "($LANGUAGE)" -AppleLocale "${LANGUAGE//-/_}")
fi

xcrun simctl install "$UDID" "$APP"
xcrun simctl launch --terminate-running-process "$UDID" "$BUNDLE_ID" \
    ${LAUNCH_ARGUMENTS[@]+"${LAUNCH_ARGUMENTS[@]}"} > /dev/null

echo "Running:   Tibia More $VERSION ($BUILD), $(xcrun simctl ui "$UDID" appearance) mode${LANGUAGE:+, language $LANGUAGE}"
if [ -n "$WINDOW_NOTE" ]; then
    echo "$WINDOW_NOTE"
fi
