"""Legger perflab-tidtakeren inn i (eller tar den ut av) ressurser på DEV.

Tidtakeren er én linje øverst i fxmanifest.lua:
    client_script '@shift_perflab/shim/shim.lua' -- perflab-shim
Den gjør ingenting før `setr perflab_shim 1` står i shift_perflab/perflab.cfg (og dev er restartet).

Bruk:
    py perflab_shim.py status
    py perflab_shim.py add shift_hud ox_target qbx_core
    py perflab_shim.py remove --all

Nekter å røre prod (C:/Shift/prod) og escrow-ressurser (.fxap). Lager backup før endring.
"""
import argparse
import os
import shutil
import sys
import time

DEV_RESOURCES = r"C:\Shift\dev\resources"
BACKUP = r"C:\Shift\backup\perflab-shim"
LINE = "client_script '@shift_perflab/shim/shim.lua' -- perflab-shim\n"
MARK = "-- perflab-shim"


def find_resources(root):
    """navn -> mappe for alle ressurser (mapper med fxmanifest.lua) under root."""
    found = {}
    for dp, dn, fn in os.walk(root):
        dn[:] = [d for d in dn if d not in ("node_modules", ".git", "stream")]
        if "fxmanifest.lua" in fn:
            found.setdefault(os.path.basename(dp), dp)
            dn[:] = []
    return found


def is_escrowed(path):
    return os.path.exists(os.path.join(path, ".fxap"))


def has_shim(manifest_text):
    return MARK in manifest_text


def add(path):
    mf = os.path.join(path, "fxmanifest.lua")
    with open(mf, encoding="utf-8") as f:
        text = f.read()
    if has_shim(text):
        return "har allerede tidtaker"
    backup(mf)
    with open(mf, "w", encoding="utf-8", newline="") as f:
        f.write(LINE + text)
    return "lagt inn"


def remove(path):
    mf = os.path.join(path, "fxmanifest.lua")
    with open(mf, encoding="utf-8") as f:
        lines = f.readlines()
    kept = [l for l in lines if MARK not in l]
    if len(kept) == len(lines):
        return "hadde ingen tidtaker"
    with open(mf, "w", encoding="utf-8", newline="") as f:
        f.writelines(kept)
    return "fjernet"


def backup(manifest):
    rel = os.path.relpath(manifest, DEV_RESOURCES)
    dst = os.path.join(BACKUP, time.strftime("%Y-%m-%d"), rel)
    if not os.path.exists(dst):
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(manifest, dst)


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("cmd", choices=["status", "add", "remove"])
    p.add_argument("resources", nargs="*")
    p.add_argument("--all", action="store_true", help="remove: fra alle ressurser som har den")
    p.add_argument("--root", default=DEV_RESOURCES)
    a = p.parse_args(argv)

    root = os.path.abspath(a.root)
    if "\\prod" in root.lower() or "/prod" in root.lower():
        print("Nekter: tidtakeren skal bare inn på dev.")
        return 2
    res = find_resources(root)

    if a.cmd == "status":
        with_shim = []
        for name, path in sorted(res.items()):
            with open(os.path.join(path, "fxmanifest.lua"), encoding="utf-8", errors="replace") as f:
                if has_shim(f.read()):
                    with_shim.append(name)
        print("Med tidtaker: " + (", ".join(with_shim) if with_shim else "ingen"))
        return 0

    targets = a.resources
    if a.cmd == "remove" and a.all:
        targets = [n for n, pth in res.items() if has_shim(open(os.path.join(pth, "fxmanifest.lua"), encoding="utf-8", errors="replace").read())]
    if not targets:
        print("Ingen ressurser oppgitt.")
        return 1
    code = 0
    for name in targets:
        path = res.get(name)
        if not path:
            print(f"{name}: finnes ikke under {root}")
            code = 1
            continue
        if a.cmd == "add" and is_escrowed(path):
            print(f"{name}: escrow, hoppes over (mål den med av/på-test i stedet)")
            continue
        if name == "shift_perflab":
            print(f"{name}: hoppes over")
            continue
        print(f"{name}: " + (add(path) if a.cmd == "add" else remove(path)))
    print("Husk: setr perflab_shim 1 i shift_perflab/perflab.cfg, og restart dev.")
    return code


if __name__ == "__main__":
    sys.exit(main())
