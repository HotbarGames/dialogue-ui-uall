"""Did Dialogue UI, UALL Forever or ClassicUA change since this addon was last checked against them?

    python3 tools/drift.py            exit 0: nothing changed; exit 1: one line per change
    python3 tools/drift.py --update   record today's state in tools/drift.json
    exit 2: the AddOns folder is missing, or (--update) none of the checked files is in it

drift.json holds only version strings and sha1 sums of the installed files our code leans on
(UALLF's hooks behind our oracles, Dialogue UI's version for its private methods we wrap, ClassicUA's API):
no third-party text. Works from any folder (uadd's update skill runs it from ../uadd).
"""
import argparse
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
STATE = os.path.join(HERE, "drift.json")
LIVE_DIRS = ["/mnt/c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns",
             "C:/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns",
             "/c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns"]
VERSIONS = {"DialogueUI": "DialogueUI/DialogueUI.toc", "UALLF": "UALLF/UALLF.toc",
            "ClassicUA": "ClassicUA/ClassicUA_Vanilla.toc"}
HASHED = ["UALLF/DialogueUIHooks.lua", "UALLF/QuestHooks.lua", "UALLF/GossipHooks.lua",
          "UALLF/StorageHooks.lua", "UALLF/CastBarHooks.lua", "UALLF/ChatHooks.lua",
          "ClassicUA/scripts/api.lua"]
MISSING = "missing"


def live_dir():
    return next((d for d in LIVE_DIRS if os.path.isdir(d)), LIVE_DIRS[0])


def toc_version(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = re.match(r"\s*##\s*Version\s*:\s*(.*?)\s*$", line)
                if m:
                    return m.group(1)
    except OSError:
        return MISSING
    return "none"


def sha1(path):
    try:
        with open(path, "rb") as f:
            return hashlib.sha1(f.read()).hexdigest()
    except OSError:
        return MISSING


def snapshot(addons):
    snap = {"version " + name: toc_version(os.path.join(addons, rel)) for name, rel in VERSIONS.items()}
    snap.update({"sha1 " + rel: sha1(os.path.join(addons, rel)) for rel in HASHED})
    return snap


def changes(old, new):
    out = []
    for key in sorted(set(old) | set(new)):
        a, b = old.get(key, "not recorded"), new.get(key, "no longer checked")
        if a != b:
            if key.startswith("sha1 "):
                out.append(f"{key[5:]}: {'changed' if MISSING not in (a, b) else a + ' -> ' + b}")
            else:
                out.append(f"{key[8:] if key.startswith('version ') else key} version: {a} -> {b}")
    return out


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--update", action="store_true", help="record the current state")
    ap.add_argument("--addons", help="Interface/AddOns folder (default: the installed WoW Forever client)")
    ap.add_argument("--state", default=STATE, help=argparse.SUPPRESS)
    args = ap.parse_args(argv)
    addons = args.addons or live_dir()
    if not os.path.isdir(addons):
        print(f"AddOns folder not found: {addons}")
        return 2
    new = snapshot(addons)
    if args.update:
        if all(v == MISSING for v in new.values()):
            print(f"nothing found in {addons}: not recording (wrong --addons folder?)")
            return 2
        with open(args.state, "w", encoding="utf-8", newline="\n") as f:
            json.dump(new, f, indent=1, sort_keys=True)
            f.write("\n")
        print(f"recorded {len(new)} entries in {os.path.basename(args.state)}")
        return 0
    try:
        with open(args.state, encoding="utf-8") as f:
            old = json.load(f)
    except (OSError, ValueError):
        old = {}
    lines = changes(old, new)
    for line in lines:   # after a change: re-check the wrapped methods and oracles, then --update
        print(line)
    return 1 if lines else 0


if __name__ == "__main__":
    sys.exit(main())
