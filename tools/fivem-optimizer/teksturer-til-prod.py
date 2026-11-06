"""Flytter de konverterte klesteksturene (.ytd/.ydd) fra C:\\Shift\\dev til C:\\Shift\\prod.

Leser manifestene i C:\\Shift\\backup\\{teksturer-2026-10-20,teksturer-2026-10-21,ydd-2026-10-21,ydd-2026-10-21-resten}.
En fil kopieres bare når
  * dev-filen har sha256 = den konverterte i manifestet, og
  * prod-filen har sha256 = originalen i manifestet (prod er urørt).
Alt annet hoppes over og listes. Originalene ligger allerede i backupmappene (samme sha256),
så rollback for prod bruker dem: py -I teksturer-til-prod.py --rollback

  py -I tools/fivem-optimizer/teksturer-til-prod.py --dry-run
  py -I tools/fivem-optimizer/teksturer-til-prod.py
  py -I tools/fivem-optimizer/teksturer-til-prod.py --rollback
"""
import hashlib
import json
import os
import shutil
import sys

BACKUP = r"C:\Shift\backup"
DEV = r"C:\Shift\dev\resources\[klær]"
PROD = r"C:\Shift\prod\resources\[klær]"
BATCHES = ["teksturer-2026-10-20", "teksturer-2026-10-21", "ydd-2026-10-21", "ydd-2026-10-21-resten"]
LOG = os.path.join(BACKUP, "prod-teksturer-2026-10-21.json")


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def parse(batch):
    """-> {sti under [klær]: (original_sha, konvertert_sha, backupfil)}"""
    folder = os.path.join(BACKUP, batch)
    orig, conv = {}, {}

    def lines(name):
        p = os.path.join(folder, name)
        if not os.path.exists(p):
            return []
        with open(p, encoding="utf-8-sig") as f:
            return [l.rstrip("\n").split("  ", 1) for l in f]

    section = None
    for parts in lines("git-tilstand.txt"):
        if len(parts) == 1 and "konvertert" in parts[0]:
            section = "conv"
        elif len(parts) == 2 and len(parts[0]) == 64:
            rel = parts[1].replace("resources/[klær]/", "")
            (conv if section == "conv" else orig)[rel] = parts[0].lower()
    for parts in lines("installert.txt"):
        if len(parts) == 2 and len(parts[0]) == 64:
            conv[parts[1]] = parts[0].lower()
    # Batch 1 lister konverterte filer bare med filnavn.
    by_name = {os.path.basename(r): r for r in orig}
    out = {}
    for key, h in conv.items():
        rel = key if "/" in key else by_name.get(key)
        if rel and rel in orig:
            backup = os.path.join(folder, rel.replace("/", os.sep))
            if not os.path.exists(backup):  # batch 1 lagret backupen med hele stien
                backup = os.path.join(folder, rel.split("/", 1)[0], *rel.split("/")[1:])
            out[rel] = (orig[rel], h, backup)
    return out


def plan():
    files = {}
    for b in BATCHES:
        for rel, (o, c, bk) in parse(b).items():
            if rel in files:  # konvertert på nytt i en senere batch: første original, siste resultat
                files[rel] = (files[rel][0], c, files[rel][2])
            else:
                files[rel] = (o, c, bk)
    return files


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    if "--rollback" in sys.argv:
        with open(LOG, encoding="utf-8") as f:
            done = json.load(f)
        n = 0
        for rel, (o, _c, bk) in done.items():
            if sha(bk) != o:
                sys.exit("backupfilen stemmer ikke: " + bk)
            shutil.copyfile(bk, os.path.join(PROD, rel.replace("/", os.sep)))
            n += 1
        print("lagt tilbake i prod:", n)
        return
    dry = "--dry-run" in sys.argv
    files = plan()
    copy, skipped = {}, []
    for rel, (o, c, bk) in sorted(files.items()):
        d = os.path.join(DEV, rel.replace("/", os.sep))
        p = os.path.join(PROD, rel.replace("/", os.sep))
        if not os.path.exists(d) or sha(d) != c:
            skipped.append((rel, "dev er ikke den konverterte"))
            continue
        if not os.path.exists(p):
            skipped.append((rel, "finnes ikke i prod"))
            continue
        ph = sha(p)
        if ph == c:
            skipped.append((rel, "allerede i prod"))
            continue
        if ph != o:
            skipped.append((rel, "prod er endret (ikke originalen)"))
            continue
        if not os.path.exists(bk) or sha(bk) != o:
            skipped.append((rel, "mangler verifisert backup"))
            continue
        copy[rel] = (o, c, bk)
    print("i manifestene: %d, kopieres: %d, hoppes over: %d" % (len(files), len(copy), len(skipped)))
    reasons = {}
    for rel, why in skipped:
        reasons.setdefault(why, []).append(rel)
    for why, rels in reasons.items():
        print("  %s: %d (f.eks. %s)" % (why, len(rels), rels[0]))
    if dry:
        return
    for rel, (o, c, bk) in copy.items():
        dst = os.path.join(PROD, rel.replace("/", os.sep))
        tmp = dst + ".fxopt-tmp"
        shutil.copyfile(os.path.join(DEV, rel.replace("/", os.sep)), tmp)
        if sha(tmp) != c:
            os.remove(tmp)
            sys.exit("kopien ble feil: " + rel)
        os.replace(tmp, dst)
    previous = {}
    if os.path.exists(LOG):
        with open(LOG, encoding="utf-8") as f:
            previous = json.load(f)
    previous.update(copy)
    with open(LOG, "w", encoding="utf-8") as f:
        json.dump(previous, f, ensure_ascii=False, indent=0)
    print("kopiert til prod:", len(copy), "| logg:", LOG)


if __name__ == "__main__":
    main()
