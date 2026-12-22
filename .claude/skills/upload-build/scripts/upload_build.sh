#!/bin/bash
# Archives Tibia More from develop and sends it to App Store Connect.
#
# Signing and uploading use the Apple account signed in to Xcode, so there is no
# App Store Connect key to keep. Don't add one: this repository is public.

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: upload_build.sh STEP

  check       Check the branch and the working tree. Changes nothing
  archive     Check, then make the Release archive in build/upload
  validate    Check, then validate the archive with Apple, without uploading
  upload --confirm "VERSION COMMIT"
              Check, then upload the validated archive to App Store Connect

Uses the Apple account in Xcode > Settings > Accounts.

Exit codes: 1 a check or step failed, 2 wrong usage
EOF
}

STEP="${1:-}"
CONFIRMATION=""
case "$STEP" in
    check|archive|validate)
        if [ $# -ne 1 ]; then usage >&2; exit 2; fi ;;
    upload)
        if [ $# -ne 3 ] || [ "$2" != "--confirm" ]; then usage >&2; exit 2; fi
        CONFIRMATION="$3" ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

SKILL_DIR=$(cd "$(dirname "$0")/.." && pwd -P)
ROOT=$(git -C "$SKILL_DIR" rev-parse --show-toplevel)
cd "$ROOT"

OUTPUT="build/upload"
ARCHIVE="$OUTPUT/Tibia More.xcarchive"

PROBLEMS=()
problem() { PROBLEMS+=("$1"); }

check_secrets_in_checkout() {
    local found
    found=$(find . \( -path ./.git -o -path ./build -o -path ./.claude/worktrees \) -prune -o \
        \( -name '*.p8' -o -name '*.p12' -o -name '*.mobileprovision' -o -name '.env*' -o -name '*.env' \) -print)
    if [ -n "$found" ]; then
        problem "Files that look like credentials are inside the repository: $(printf '%s' "$found" | tr '\n' ' ')"
    fi
}

check_git() {
    BRANCH=$(git branch --show-current)
    COMMIT=$(git rev-parse HEAD)
    if [ "$BRANCH" != "develop" ]; then
        problem "Builds are made only from develop. This is ${BRANCH:-a detached commit}."
    fi
    if [ -n "$(git status --porcelain)" ]; then
        problem "There are uncommitted changes."
    fi
    if ! git fetch --quiet origin develop; then
        problem "Couldn't reach origin to compare develop."
    elif [ "$BRANCH" = "develop" ] && [ "$COMMIT" != "$(git rev-parse FETCH_HEAD)" ]; then
        problem "Local develop doesn't match origin/develop. Pull or push first."
    fi
}

read_version() {
    local settings
    settings=$(xcodebuild -showBuildSettings -project "Tibia More.xcodeproj" \
        -scheme "Tibia More" -configuration Release 2>/dev/null)
    VERSION=$(sed -n 's/^ *MARKETING_VERSION = //p' <<< "$settings" | head -n 1)
    BUILD=$(sed -n 's/^ *CURRENT_PROJECT_VERSION = //p' <<< "$settings" | head -n 1)
}

summary() {
    echo "Version: $VERSION"
    echo "Build:   $BUILD in the project (Xcode picks the next free number when it uploads)"
    echo "Commit:  ${COMMIT:0:7} $(git log -1 --format=%s)"
    echo "Branch:  ${BRANCH:-detached HEAD}"
}

# Runs xcodebuild with the account signed in to Xcode and keeps a log.
run_xcodebuild() {
    local log="$1"
    shift
    if ! xcodebuild "$@" -allowProvisioningUpdates > "$log" 2>&1; then
        echo "error: xcodebuild failed." >&2
        if grep -qiE '(^|[: ])error: ' "$log"; then
            # The line after an error explains it.
            grep -iE -A 1 '(^|[: ])error: ' "$log" | grep -v '^--$' | awk '!seen[$0]++' >&2
        else
            tail -n 30 "$log" >&2
        fi
        echo "Full log: $log" >&2
        exit 1
    fi
}

require_marker() {
    if [ ! -d "$ARCHIVE" ] || [ "$(cat "$OUTPUT/$1" 2>/dev/null)" != "$VERSION $COMMIT" ]; then
        echo "error: this commit hasn't been $1 yet." >&2
        exit 1
    fi
}

check_git
check_secrets_in_checkout
read_version
summary

if [ ${#PROBLEMS[@]} -gt 0 ]; then
    echo >&2
    echo "Stopped. Nothing was built or sent:" >&2
    printf '  - %s\n' "${PROBLEMS[@]}" >&2
    exit 1
fi
echo "Checks passed."

case "$STEP" in
    archive)
        rm -rf "$OUTPUT/archived" "$OUTPUT/validated" "$ARCHIVE"
        mkdir -p "$OUTPUT"
        echo "Archiving..."
        run_xcodebuild "$OUTPUT/archive.log" archive \
            -project "Tibia More.xcodeproj" \
            -scheme "Tibia More" \
            -configuration Release \
            -destination "generic/platform=iOS" \
            -archivePath "$ARCHIVE" \
            -derivedDataPath "$OUTPUT/DerivedData"
        echo "$VERSION $COMMIT" > "$OUTPUT/archived"
        echo "Archived: $ARCHIVE" ;;
    validate)
        require_marker archived
        rm -rf "$OUTPUT/validated" "$OUTPUT/validation"
        echo "Validating with Apple..."
        run_xcodebuild "$OUTPUT/validate.log" -exportArchive \
            -archivePath "$ARCHIVE" \
            -exportPath "$OUTPUT/validation" \
            -exportOptionsPlist "$SKILL_DIR/templates/ExportOptions-validate.plist"
        echo "$VERSION $COMMIT" > "$OUTPUT/validated"
        echo "Validated. Nothing was uploaded."
        echo "After the user confirms: upload_build.sh upload --confirm \"$VERSION ${COMMIT:0:7}\"" ;;
    upload)
        require_marker validated
        if [ "$CONFIRMATION" != "$VERSION ${COMMIT:0:7}" ]; then
            echo "error: the confirmation doesn't match version $VERSION and commit ${COMMIT:0:7}." >&2
            exit 1
        fi
        rm -rf "$OUTPUT/export"
        echo "Uploading..."
        run_xcodebuild "$OUTPUT/upload.log" -exportArchive \
            -archivePath "$ARCHIVE" \
            -exportPath "$OUTPUT/export" \
            -exportOptionsPlist "$SKILL_DIR/templates/ExportOptions-upload.plist"
        # An archive can't be uploaded twice by accident: the next upload needs a new validation.
        rm -f "$OUTPUT/validated"
        echo "$(date '+%Y-%m-%d %H:%M') $VERSION $COMMIT" >> "$OUTPUT/history.txt"
        echo "Uploaded $VERSION from commit $COMMIT."
        echo "Choose the build and submit it for review in App Store Connect." ;;
esac
