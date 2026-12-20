#!/bin/sh
# The update test: opens every view of the current addon with the saved diaries of real characters.
# Usage:  sh tools/update_sim.sh [folder with WTF copies]     (default: the newest in D:/Git/WFD-Backups)
# A saved diary that fails to load or to open shows up here before a player's does.
cd "$(dirname "$0")/.." || exit 1
root="${1:-$(ls -d /d/Git/WFD-Backups/*/ 2>/dev/null | tail -1)}"
[ -d "$root" ] || { echo "no folder with saved diaries: $root"; exit 1; }
fail=0; n=0
for f in $(find "$root" -name WoWForeverDiary.lua -path "*SavedVariables*" | grep "/[^/]*-[^/]*/SavedVariables/"); do
    account="$(dirname "$f")/../../../SavedVariables/WoWForeverDiary.lua"
    [ -f "$account" ] || account=""
    n=$((n + 1))
    out=$(lua tools/ui_sim.lua WoWForeverDiary "$f" $account 2>&1) || { echo "FAILED: $f"; echo "$out" | grep -v "^Methods" | tail -8; fail=1; }
done
echo "update test: $n saved diaries, $([ $fail = 0 ] && echo all open || echo errors)"
exit $fail
