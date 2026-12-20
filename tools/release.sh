#!/bin/sh
# Prepares a release and checks everything that was forgotten before.
# Usage:  sh tools/release.sh 0.5.1            checks and builds release/WoWForeverDiary-0.5.1.zip
#         sh tools/release.sh 0.5.1 --publish  also tags, pushes and creates the GitHub release (asks first)
# CurseForge stays by hand: see release/CHECKLISTE.md
cd "$(dirname "$0")/.." || exit 1
v="$1"; [ -n "$v" ] || { echo "usage: sh tools/release.sh X.Y.Z [--publish]"; exit 1; }
fail=0
bad() { echo "NO: $1"; fail=1; }
ok()  { echo "ok: $1"; }

toc=$(sed -n 's/^## Version: *//p' WoWForeverDiary/WoWForeverDiary.toc | tr -d '\r')
core=$(sed -n 's/^WFD.version = "\(.*\)"/\1/p' WoWForeverDiary/Core.lua | tr -d '\r')
[ "$toc" = "$v" ] && ok "toc version $toc" || bad "toc says '$toc', not $v"
[ "$core" = "$v" ] && ok "Core.lua version $core" || bad "Core.lua says '$core', not $v"

cl="release/CHANGELOG-$v.md"
if [ -f "$cl" ]; then
    grep -q '^## English' "$cl" && grep -q '^## Deutsch' "$cl" && ok "changelog has English and German" || bad "$cl needs '## English' and '## Deutsch'"
else bad "$cl is missing"; fi
grep -q "$v" CurseForge_Beschreibung.md 2>/dev/null && ok "description mentions $v" || echo "check: CurseForge_Beschreibung.md does not mention $v (new part highlighted?)"

git rev-parse -q --verify "refs/tags/v$v" >/dev/null && bad "tag v$v already exists"
git ls-remote --tags origin "v$v" 2>/dev/null | grep -q . && bad "tag v$v already on GitHub"
gh release view "v$v" >/dev/null 2>&1 && bad "GitHub release v$v already exists"
echo "last releases:"; gh release list --limit 3 2>/dev/null
[ -z "$(git status --porcelain --untracked-files=no)" ] && ok "no uncommitted changes" || bad "uncommitted changes"
sh tools/check_all.sh >/dev/null 2>&1 && ok "check_all green" || bad "check_all failed (run it)"

[ $fail = 0 ] || { echo "Not ready."; exit 1; }
zip="release/WoWForeverDiary-$v.zip"
git archive --format=zip -o "$zip" HEAD WoWForeverDiary && ok "built $zip ($(du -h "$zip" | cut -f1))"
if [ "$2" = "--publish" ]; then
    printf "Tag v$v, push and create the GitHub release? [y/N] "; read a
    [ "$a" = "y" ] || { echo "stopped"; exit 0; }
    git tag "v$v" && git push origin HEAD "v$v" && gh release create "v$v" "$zip" --title "$v" --notes-file "$cl"
fi
echo "Next: CurseForge by hand (release/CHECKLISTE.md)."
