#!/bin/zsh
[ -n "${ZSH_VERSION:-}" ] || exec /bin/zsh "$0" "$@"
set -euo pipefail

source "${0:A:h}/update-files.sh"
if is_test_install; then
    print -r -- "Refused: test install, quit.sh never quits the app. Nothing was changed." >&2
    exit 2
fi

PROCESS_PATTERN='/(Logbook|LogReader)\.app/Contents/MacOS/(Logbook|LogReader)( |$)'

pgrep -f "$PROCESS_PATTERN" >/dev/null || exit 0
osascript -e 'tell application id "com.dev.com.LogReader" to quit' >/dev/null 2>&1 || true

for _ in {1..50}; do
    pgrep -f "$PROCESS_PATTERN" >/dev/null || exit 0
    sleep 0.2
done
pkill -f "$PROCESS_PATTERN" || true
