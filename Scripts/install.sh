#!/bin/zsh
[ -n "${ZSH_VERSION:-}" ] || exec /bin/zsh "$0" "$@"
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/Scripts/update-files.sh"

TARGET="$LOGREADER_TARGET"
LEGACY_TARGET="${TARGET:h}/LogReader.app"
BUNDLE_ID="com.dev.com.LogReader"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
DERIVED="$ROOT/DerivedData/Install"
IDENTITY="${LOGREADER_SIGN_IDENTITY:-}"
IDENTITY_FILE="$HOME/.config/logreader/sign-identity"
if [[ -z "$IDENTITY" && -f "$IDENTITY_FILE" ]]; then
    IDENTITY="$(tr -d '[:space:]' < "$IDENTITY_FILE")"
fi

remove_legacy_app() {
    [[ -d "$LEGACY_TARGET" && "${LEGACY_TARGET:A}" != "${TARGET:A}" ]] || return 0
    local legacy_id
    legacy_id="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$LEGACY_TARGET/Contents/Info.plist" 2>/dev/null || true)"
    if [[ "$legacy_id" != "$BUNDLE_ID" ]]; then
        echo "Kept $LEGACY_TARGET: its bundle ID is ${legacy_id:-unknown}, not $BUNDLE_ID"
        return 0
    fi
    "$LSREGISTER" -u "$LEGACY_TARGET" >/dev/null 2>&1 || true
    if rm -rf "$LEGACY_TARGET"; then
        echo "Removed $LEGACY_TARGET"
    else
        echo "Warning: could not remove $LEGACY_TARGET. Delete it by hand."
    fi
}

remove_legacy_product() {
    local product="$DERIVED/Build/Products/Release/LogReader.app"
    [[ -d "$product" ]] || return 0
    "$LSREGISTER" -u "$product" >/dev/null 2>&1 || true
    rm -rf "$product" || echo "Warning: could not remove $product"
}

if [[ "${ROOT:A}" != "${UPDATE_SOURCE:A}" ]]; then
    if [[ -d "$UPDATE_SOURCE/.git" ]]; then
        git -C "$UPDATE_SOURCE" remote set-url origin "$ROOT"
    else
        mkdir -p "$LOGREADER_SUPPORT"
        git clone --quiet --config core.hooksPath=/dev/null --branch main "$ROOT" "$UPDATE_SOURCE"
    fi
fi

write_status building
remove_legacy_product
LOGREADER_DERIVED_DATA="$DERIVED" "$ROOT/Scripts/build.sh" Release
APP="$DERIVED/Build/Products/Release/Logbook.app"

write_status installing
STAGED="$TARGET.new"
rm -rf "$STAGED"
cp -R "$APP" "$STAGED"
if [[ -n "$IDENTITY" ]]; then
    codesign --force --sign "$IDENTITY" --preserve-metadata=identifier,entitlements "$STAGED"
fi

if ! is_test_install; then
    "$ROOT/Scripts/quit.sh"
fi
rm -rf "$TARGET"
mv "$STAGED" "$TARGET"
touch "$TARGET"

COMMIT="$(git -C "$ROOT" rev-parse HEAD)"
write_json "$UPDATE_DIR/installed.json" \
    "{\"commit\": \"$COMMIT\", \"branch\": \"main\", \"source\": $(json_string "$UPDATE_SOURCE"), \"installedAt\": \"$(iso_now)\"}"
if [[ -n "${UPDATE_STATUS_FILE:-}" ]]; then
    write_status done "$COMMIT"
else
    rm -f "$UPDATE_DIR/status.json"
fi

if ! is_test_install; then
    open "$TARGET"
fi
remove_legacy_app
echo "Installed $TARGET at ${COMMIT[1,7]} (signed: ${IDENTITY:-ad-hoc})"
