"""Brings the versions in one Cargo.lock in line with another's, as far as semver allows: sync-lock.py <from> <to>"""
import subprocess, sys, tomllib

def packages(path):
    return [(p["name"], p["version"]) for p in tomllib.load(open(path, "rb"))["package"]]

def compatible(a, b):
    a, b = a.split("."), b.split(".")
    return a[0] == b[0] and (a[0] != "0" or a[1] == b[1])

wanted = {}
for name, version in packages(sys.argv[1]):
    wanted.setdefault(name, []).append(version)
for _ in range(4):  # one can wait for another
    behind = [(n, v, w) for n, v in packages(sys.argv[2]) if n in wanted and v not in wanted[n] for w in wanted[n] if compatible(v, w)]
    for n, v, w in behind:
        failed = subprocess.run(["cargo", "update", "-q", "-p", f"{n}@{v}", "--precise", w], capture_output=True).returncode
        print(n, v, "->", w, "failed" if failed else "")
    if not behind:
        break
