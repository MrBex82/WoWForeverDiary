"""Every Lua file of the addon stands in the TOC exactly once, and every file named there exists: a file that is
missing from it is simply not loaded by the game, without a word.

Usage:  python tools/check_toc.py
"""
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "WoWForeverDiary")
TOC = "WoWForeverDiary.toc"
# loaded by the game itself, without a line in the TOC
BY_ITSELF = {"Bindings.xml"}


def main():
    listed = []
    with open(os.path.join(ROOT, TOC), encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#"):
                listed.append(line.replace("\\", "/"))
    there = set()
    for folder, _, names in os.walk(ROOT):
        for name in names:
            if name.endswith((".lua", ".xml")):
                there.add(os.path.relpath(os.path.join(folder, name), ROOT).replace("\\", "/"))
    # (compared with their capitals: the game on Windows does not mind them, other systems do)
    problems = ["not in the TOC: " + n for n in sorted(there - set(listed) - BY_ITSELF)]
    problems += ["in the TOC, but no such file: " + n for n in sorted(set(listed) - there)]
    problems += ["twice in the TOC: " + n for n in sorted({n for n in listed if listed.count(n) > 1})]
    for p in problems:
        print(p)
    if not listed:
        print("no files in the TOC")
        return 1
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
