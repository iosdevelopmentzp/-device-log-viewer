#!/bin/zsh

LOGREADER_LIVE_SUPPORT="$HOME/Library/Application Support/LogReader"
LOGREADER_LIVE_TARGET="/Applications/Logbook.app"
LOGREADER_SUPPORT="${LOGREADER_SUPPORT_DIR:-$LOGREADER_LIVE_SUPPORT}"
LOGREADER_TARGET="${LOGREADER_INSTALL_TARGET:-$LOGREADER_LIVE_TARGET}"
UPDATE_SOURCE="$LOGREADER_SUPPORT/source"
UPDATE_DIR="$LOGREADER_SUPPORT/update"

is_test_install() {
    [[ -n "${LOGREADER_INSTALL_TARGET:-}" || -n "${LOGREADER_SUPPORT_DIR:-}" ]]
}

is_in_applications() {
    local folder="${1:A}"
    while true; do
        [[ "${folder:l}" == "/applications" || "$folder" -ef /Applications ]] && return 0
        [[ "$folder" == "/" ]] && return 1
        folder="${folder:h}"
    done
}

target_problem() {
    local target="${LOGREADER_TARGET:A}" home="${HOME:A}"
    local -a parts=(${(s:/:)target})
    if ! is_test_install && [[ "$LOGREADER_TARGET" == "$LOGREADER_LIVE_TARGET" ]]; then
        return 0
    elif [[ "$target" == "/" || "$target" == "$home" || "$home/" == "$target/"* ]]; then
        print -r -- "LOGREADER_INSTALL_TARGET is / or the home folder or above it"
    elif [[ "${${target:t}:l}" != *.app ]]; then
        print -r -- "LOGREADER_INSTALL_TARGET does not end in .app"
    elif is_in_applications "$target"; then
        print -r -- "LOGREADER_INSTALL_TARGET is in /Applications"
    elif (( ${#parts} < 3 )); then
        print -r -- "LOGREADER_INSTALL_TARGET has fewer than 3 path parts"
    fi
}

support_problem() {
    is_test_install || return 0
    local support="${LOGREADER_SUPPORT:A}" home="${HOME:A}"
    local -a parts=(${(s:/:)support})
    if [[ -z "${LOGREADER_INSTALL_TARGET:-}" || -z "${LOGREADER_SUPPORT_DIR:-}" ]]; then
        print -r -- "set both LOGREADER_INSTALL_TARGET and LOGREADER_SUPPORT_DIR"
    elif [[ "${support:l}" == "${${LOGREADER_LIVE_SUPPORT:A}:l}" || "$support" -ef "$LOGREADER_LIVE_SUPPORT" ]]; then
        print -r -- "LOGREADER_SUPPORT_DIR is the real support folder"
    elif [[ "$support" == "/" || "$support" == "$home" || "$home/" == "$support/"* ]]; then
        print -r -- "LOGREADER_SUPPORT_DIR is / or the home folder or above it"
    elif (( ${#parts} < 3 )); then
        print -r -- "LOGREADER_SUPPORT_DIR has fewer than 3 path parts"
    fi
}

refuse_unsafe_paths() {
    local problem
    problem="$(support_problem)"
    [[ -n "$problem" ]] || problem="$(target_problem)"
    [[ -n "$problem" ]] || return 0
    if is_test_install; then
        print -r -- "Refused: test install, $problem. Nothing was changed." >&2
    else
        print -r -- "Refused: $problem. Nothing was changed." >&2
    fi
    exit 2
}

iso_now() {
    date -u +%Y-%m-%dT%H:%M:%SZ
}

json_string() {
    if [[ -z "$1" ]]; then
        print -rn -- null
        return
    fi
    local value="${1//\\/\\\\}"
    value="${value//\"/\\\"}"
    print -rn -- "\"$value\""
}

write_json() {
    local file="$1" content="$2" temp
    mkdir -p "${file:h}"
    temp="$(mktemp "$file.XXXXXX")"
    print -r -- "$content" > "$temp"
    mv -f "$temp" "$file"
}

write_status() {
    [[ -n "${UPDATE_STATUS_FILE:-}" ]] || return 0
    local phase="$1" commit="${2:-}" message="${3:-}"
    write_json "$UPDATE_STATUS_FILE" \
        "{\"phase\": \"$phase\", \"startedAt\": \"${UPDATE_STARTED_AT:-$(iso_now)}\", \"commit\": $(json_string "$commit"), \"message\": $(json_string "$message")}"
}

refuse_unsafe_paths
