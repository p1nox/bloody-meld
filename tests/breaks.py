#!/usr/bin/env python3
"""Breaks copies of the code in small ways and lists the breaks that no test notices.

    python3 tests/breaks.py [--seed N] [--count N] [--jobs N] [file ...]

A file is a name in src/ without its ending, such as "vc". Without any, it covers all of them, in
proportion to their size. The same seed gives the same breaks while the code stays the same.
"""
import argparse
import collections
import concurrent.futures
import functools
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
SWAPS = [(" == ", " != "), (" != ", " == "), (" < ", " <= "), (" > ", " >= "), (" && ", " || "), (" || ", " && "),
         (" + 1", " + 0"), (" - 1", " - 0"), ("true", "false"), ("false", "true")]


def breaks(name):
    """Every way to break one file: its name, the line, and what the line becomes."""
    found, in_test = [], False
    for number, line in enumerate((ROOT / "src" / f"{name}.blood").read_text().split("\n")):
        if line.startswith("test "):
            in_test = line.count("{") != line.count("}")
            continue
        if in_test:
            in_test = line != "}"
            continue
        if line.strip().startswith("//"):
            continue
        for old, new in SWAPS:
            for at in re.finditer(rf"\b{old}\b" if old.isalpha() else re.escape(old) + r"(?!\d)", line):
                found.append((name, number, line[:at.start()] + new + line[at.end():]))
    return found


@functools.cache
def parts():
    """The tests in two parts. The playground builds whole repositories, so it only runs when the rest miss a break."""
    spaces = set()
    for path in (ROOT / "src").glob("*.blood"):
        text = path.read_text()
        names = re.findall(r'^test "([^"]+)"', text, re.M)
        space = re.search(r"^namespace (\S+)", text, re.M)[1]
        # "meld." would match the tests of every other namespace too.
        spaces.update([f"{space}."] if "." in space else [f"{space}.{n}" for n in names] if names else [])
    slow = "meld.playground."
    return [[word for s in sorted(spaces - {slow}) for word in ("-k", s)], ["-k", slow]]


def guarded(folder):
    """On a Mac, broken code can't write to the home folder. Elsewhere, run this in a container."""
    if sys.platform != "darwin":
        return []
    home = os.path.expanduser("~")
    allowed = " ".join(f'(subpath "{p}")' for p in (f"{home}/.blood", f"{home}/.cache", f"{home}/Library/Caches", os.path.realpath(folder)))
    return ["sandbox-exec", "-p", f'(version 1)(allow default)(deny file-write* (subpath "{home}"))(allow file-write* {allowed})']


def verdict(folder, env):
    for part in parts():
        try:
            ran = subprocess.run([*guarded(folder), "blood", "test", "-x", *part], cwd=folder, env=env, capture_output=True, text=True, timeout=180)
        except subprocess.TimeoutExpired:
            return "caught"  # It never ends, which nobody would miss.
        text = ran.stdout + ran.stderr
        if re.search(r"failed=[1-9]", text):
            return "caught"
        if ran.returncode or not re.search(r"passed=[1-9]", text):
            return "doesn't build"
    return "missed"


def work(folder, items):
    folder.mkdir()
    for name in ("src", "native", "assets"):
        shutil.copytree(ROOT / name, folder / name)
    for name in ("package.blood", "package.lock"):
        shutil.copy(ROOT / name, folder)
    env = dict(os.environ, XDG_CONFIG_HOME=str(folder / "config"), BLOOD_JOBS="3")
    if verdict(folder, env) != "missed":
        sys.exit("The tests have to pass before anything is broken")
    out = []
    for name, number, broken in items:
        path = folder / "src" / f"{name}.blood"
        whole = path.read_text()
        lines = whole.split("\n")
        was, lines[number] = lines[number], broken
        path.write_text("\n".join(lines))
        out.append((verdict(folder, env), name, number + 1, was.strip(), broken.strip()))
        path.write_text(whole)
        print(".", end="", file=sys.stderr, flush=True)
    return out


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("--seed", type=int, default=1)
    ask.add_argument("--count", type=int, default=100)
    ask.add_argument("--jobs", type=int, default=4)
    ask.add_argument("files", nargs="*")
    args = ask.parse_args()
    names = args.files or sorted(p.stem for p in (ROOT / "src").glob("*.blood") if not p.stem.endswith("_tests"))
    every = [b for name in names for b in breaks(name)]
    chosen = random.Random(args.seed).sample(every, min(args.count, len(every)))
    with tempfile.TemporaryDirectory(prefix="bloody-meld-breaks-") as top, concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        jobs = [pool.submit(work, pathlib.Path(top) / str(i), chosen[i::args.jobs]) for i in range(args.jobs)]
        results = sorted(r for job in jobs for r in job.result())
    print(file=sys.stderr)
    for result, name, number, was, broken in results:
        if result == "missed":
            print(f"src/{name}.blood:{number}\n  - {was}\n  + {broken}")
    per = collections.defaultdict(collections.Counter)
    for result, name, *_ in results:
        per[name][result] += 1
    print()
    for name, count in [*sorted(per.items()), ("all", sum(per.values(), collections.Counter()))]:
        print(f"{name:12} {count['caught']} of {count['caught'] + count['missed']} caught")


if __name__ == "__main__":
    main()
