#!/bin/sh
# Checks before a commit: Lua syntax of every file, complete translations, no unused or missing keys, every file
# in the TOC, the interface, the events and the saved diaries in the fake game.
# The checks do not depend on each other: they run side by side, each writes into a file of its own, and what they
# say is shown in the same order as always. One that fails fails the whole run.
# Install as a hook once with:  sh tools/install_hooks.sh
cd "$(dirname "$0")/.." || exit 1
PY=py
command -v py >/dev/null 2>&1 || PY=python
out=$(mktemp -d) || exit 1
trap 'rm -rf "$out"' EXIT
trap 'exit 1' HUP INT TERM

syntax() {
    # (all files at once; only when one fails each by itself, to name every broken one)
    git ls-files 'WoWForeverDiary/*.lua' > "$out/files"
    [ -s "$out/files" ] || { echo "no Lua files found"; return 1; }
    xargs luac -p < "$out/files" >/dev/null 2>&1 && return 0
    while read -r f; do luac -p "$f" || echo "Syntax error in $f"; done < "$out/files"
    return 1
}
# the interface loads and every view opens (a fake game, see the file)
interface() {
    text=$(lua tools/ui_sim.lua WoWForeverDiary 2>&1) && return 0
    echo "$text" | grep -v "^Methods"
    return 1
}
# the events of a quest run through the real modules: every number comes out once (a module loaded twice shows here)
events() {
    text=$(lua tools/replay_sim.lua WoWForeverDiary 2>&1) && return 0
    echo "$text"
    return 1
}
# inside some dungeons the game keeps names secret: nothing throws on them and none is kept in the diary
secrets() {
    text=$(lua tools/secret_sim.lua WoWForeverDiary 2>&1) && return 0
    echo "$text"
    return 1
}

names=""
# start NAME COMMAND...: runs the command in the background
start() {
    name=$1
    shift
    names="$names $name"
    ( "$@" > "$out/$name" 2>&1; echo $? > "$out/$name.exit" ) &
}
start syntax syntax
start locales $PY tools/check_locales.py
start usage $PY tools/check_usage.py
start toc $PY tools/check_toc.py
if command -v lua >/dev/null 2>&1; then
    start interface interface
    start events events
    start secrets secrets
    # the update test: the saved diaries of real characters (newest backup) open in every view; only where they exist
    if [ -d /d/Git/WFD-Backups ]; then start update sh tools/update_sim.sh; fi
fi
wait

fail=0
for name in $names; do
    cat "$out/$name"
    # (a check that did not come to its end counts as failed)
    code=$(cat "$out/$name.exit" 2>/dev/null)
    if [ "$code" != 0 ]; then echo "FAILED: $name"; fail=1; fi
done
exit $fail
