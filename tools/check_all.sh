#!/bin/sh
# Checks before a commit: Lua syntax of every file, complete translations, no unused or missing keys.
# Install as a hook once with:  sh tools/install_hooks.sh
cd "$(dirname "$0")/.." || exit 1
fail=0
for f in $(git ls-files 'WoWForeverDiary/*.lua'); do
    luac -p "$f" || { echo "Syntax error in $f"; fail=1; }
done
PY=py
command -v py >/dev/null 2>&1 || PY=python
$PY tools/check_locales.py || fail=1
$PY tools/check_usage.py || fail=1
# the interface loads and every view opens (a fake game, see the file)
if command -v lua >/dev/null 2>&1; then
    out=$(lua tools/ui_sim.lua WoWForeverDiary 2>&1) || { echo "$out" | grep -v "^Methods"; fail=1; }
fi
# the events of a quest run through the real modules: every number comes out once (a module loaded twice shows here)
if command -v lua >/dev/null 2>&1; then
    out=$(lua tools/replay_sim.lua WoWForeverDiary 2>&1) || { echo "$out"; fail=1; }
    # the update test: the saved diaries of real characters (newest backup) open in every view; only where they exist
    if [ -d /d/Git/WFD-Backups ]; then sh tools/update_sim.sh || fail=1; fi
fi
exit $fail
