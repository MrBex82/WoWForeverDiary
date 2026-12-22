#!/bin/sh
# The update test: opens every view of the current addon with the saved diaries of real characters.
# Usage:  sh tools/update_sim.sh [folder with WTF copies]     (default: the newest in D:/Git/WFD-Backups)
# A saved diary that fails to load or to open shows up here before a player's does.
# The diaries are tested side by side, four at a time.
cd "$(dirname "$0")/.." || exit 1
if [ "$1" = "--one" ]; then
    f="$2"
    account="$(dirname "$f")/../../../SavedVariables/WoWForeverDiary.lua"
    [ -f "$account" ] || account=""
    out=$(lua tools/ui_sim.lua WoWForeverDiary "$f" $account 2>&1) && exit 0
    printf 'FAILED: %s\n%s\n' "$f" "$(echo "$out" | grep -v "^Methods" | tail -8)"
    exit 1
fi
root="${1:-$(ls -d /d/Git/WFD-Backups/*/ 2>/dev/null | tail -1)}"
[ -d "$root" ] || { echo "no folder with saved diaries: $root"; exit 1; }
list=$(find "$root" -name WoWForeverDiary.lua -path "*SavedVariables*" | grep "/[^/]*-[^/]*/SavedVariables/")
n=$(echo "$list" | grep -c .)
fail=0
echo "$list" | xargs -d '\n' -P 4 -n 1 sh tools/update_sim.sh --one || fail=1
echo "update test: $n saved diaries, $([ $fail = 0 ] && echo all open || echo errors)"
exit $fail
