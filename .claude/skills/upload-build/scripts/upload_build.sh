#!/bin/bash
# Archives Tibia More from develop and sends it to App Store Connect.
#
# This repository is public. The App Store Connect key stays outside it, and this
# script never prints the key, its ID, the issuer ID or its path. xcodebuild echoes
# its own arguments, so everything it writes goes through redact() first.

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: upload_build.sh STEP

  check       Check the branch, the working tree and the key. Changes nothing
  archive     Check, then make the Release archive in build/upload
  validate    Check, then validate the archive with Apple, without uploading
  upload --confirm "VERSION COMMIT"
              Check, then upload the validated archive to App Store Connect

The key settings are read from ~/.appstoreconnect/tibiamore.env.
Set TIBIAMORE_ASC_ENV to use another file. It must also be outside the repository.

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

ENV_FILE="${TIBIAMORE_ASC_ENV:-$HOME/.appstoreconnect/tibiamore.env}"
OUTPUT="build/upload"
ARCHIVE="$OUTPUT/Tibia More.xcarchive"
KEY_ID=""
ISSUER_ID=""
KEY_PATH=""

PROBLEMS=()
problem() { PROBLEMS+=("$1"); }

# Hides the key settings in anything read from standard input.
redact() {
    local line
    while IFS= read -r line || [ -n "$line" ]; do
        if [ -n "$KEY_PATH" ]; then line="${line//"$KEY_PATH"/[key path]}"; fi
        if [ -n "$KEY_ID" ]; then line="${line//"$KEY_ID"/[key ID]}"; fi
        if [ -n "$ISSUER_ID" ]; then line="${line//"$ISSUER_ID"/[issuer ID]}"; fi
        printf '%s\n' "$line"
    done
}

lowercase() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# True when the path, or the file it links to, is in this checkout or any other worktree.
is_inside_repository() {
    local candidate folder
    for candidate in "$1" "$(realpath "$1")"; do
        candidate="$(realpath "$(dirname "$candidate")")/$(basename "$candidate")"
        while IFS= read -r folder; do
            if [ ! -d "$folder" ]; then continue; fi
            folder=$(realpath "$folder")
            case "$(lowercase "$candidate")" in
                "$(lowercase "$folder")"/*) return 0 ;;
            esac
        done < <(git worktree list --porcelain | sed -n 's/^worktree //p')
    done
    return 1
}

warn_if_readable_by_others() {
    case "$(stat -L -f %Lp "$1")" in
        *00) ;;
        *) echo "warning: other users of this Mac can read $2. Run chmod 600 on it." >&2 ;;
    esac
}

# Reads NAME=value from the env file without running it as shell code.
env_value() {
    local value
    value=$(sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$ENV_FILE" | tail -n 1 | tr -d '\r')
    value="${value%"${value##*[![:space:]]}"}"
    value="${value#[\"\']}"
    printf '%s' "${value%[\"\']}"
}

check_key() {
    if [ ! -f "$ENV_FILE" ]; then
        problem "The App Store Connect settings file doesn't exist. Create it from templates/tibiamore.env.example."
        return
    fi
    if is_inside_repository "$ENV_FILE"; then
        problem "The App Store Connect settings file is inside the repository, which is public. Move it out."
        return
    fi
    warn_if_readable_by_others "$ENV_FILE" "the settings file"

    KEY_ID=$(env_value ASC_KEY_ID)
    ISSUER_ID=$(env_value ASC_ISSUER_ID)
    KEY_PATH=$(env_value ASC_KEY_PATH)
    KEY_PATH="${KEY_PATH/#\~/$HOME}"
    KEY_PATH="${KEY_PATH/#\$HOME/$HOME}"

    if [ -z "$KEY_ID" ]; then problem "ASC_KEY_ID is empty in the settings file."; fi
    if [ -z "$ISSUER_ID" ]; then problem "ASC_ISSUER_ID is empty in the settings file."; fi
    if [ -z "$KEY_PATH" ]; then
        problem "ASC_KEY_PATH is empty in the settings file."
    elif [ "${KEY_PATH#/}" = "$KEY_PATH" ]; then
        problem "ASC_KEY_PATH must be a full path."
    elif [ ! -f "$KEY_PATH" ]; then
        problem "The key file named in ASC_KEY_PATH doesn't exist."
    elif is_inside_repository "$KEY_PATH"; then
        problem "The key is inside the repository, which is public. Move it out, and revoke it if it was ever pushed."
    else
        warn_if_readable_by_others "$KEY_PATH" "the key"
    fi
}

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

# Runs xcodebuild with the key and keeps a redacted log.
run_xcodebuild() {
    local log="$1"
    shift
    if ! xcodebuild "$@" -allowProvisioningUpdates \
        -authenticationKeyPath "$KEY_PATH" \
        -authenticationKeyID "$KEY_ID" \
        -authenticationKeyIssuerID "$ISSUER_ID" 2>&1 | redact > "$log"; then
        echo "error: xcodebuild failed." >&2
        if grep -qiE '(^|[: ])error: ' "$log"; then
            grep -iE '(^|[: ])error: ' "$log" | awk '!seen[$0]++' >&2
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
check_key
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
