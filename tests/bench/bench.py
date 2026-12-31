#!/usr/bin/env python3
"""Measures Bloody Meld against Meld for Mac, as docs/benchmarks.md says. `make bench` runs it.

    python3 tests/bench/bench.py <bloody-meld folder> <Meld.app> [--rounds 5] [--only small,folders]

It makes the test files, times each program opening them with tests/bench/timer, measures the size of each
app and how often the automatic merge agrees with `git merge-file`, and writes build/bench/results.md.
Every picture the timer took is in build/bench: look at them before publishing anything.
"""
import argparse
import json
import os
import platform
import random
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "build", "bench")
TIMER = os.path.join(OUT, "timer")
SEED = 5

# name, lines, share of lines changed
FILES = [("small", 1000, 0.05), ("rewrite", 20000, 0.40), ("large", 100000, 0.01)]
FOLDERS = ("folders", 5000, 0.07)


def source(rng, n):
    """Lines that look like Python."""
    names = ["total", "items", "price", "count", "value", "result", "index", "name", "path", "data"]
    lines = []
    while len(lines) < n:
        f = f"{rng.choice(names)}_{len(lines)}"
        lines.append(f"def {f}({rng.choice(names)}, {rng.choice(names)}=None):")
        for _ in range(rng.randint(2, 8)):
            a, b = rng.choice(names), rng.choice(names)
            lines.append(rng.choice([
                f"    {a} = {b} + {rng.randint(0, 999)}",
                f"    if {a} > {b}:",
                f"        return {a}",
                f"    for {a} in {b}:",
                f"    {a}.append({b})",
                f"    # {a} goes with {b}",
            ]))
        lines.append("")
    return lines[:n]


def changed(rng, lines, share):
    """A third of the chosen lines edited, a third removed, a third with a new line after them."""
    out = []
    for line in lines:
        if rng.random() >= share:
            out.append(line)
            continue
        what = rng.randrange(3)
        if what == 0:
            out.append(line + f"  # edited {rng.randint(0, 99999)}")
        elif what == 2:
            out.append(line)
            out.append(f"    new_{rng.randint(0, 99999)} = None")
    return out


def write(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def make_files():
    """The same files every time, from a fixed seed."""
    rng = random.Random(SEED)
    at = os.path.join(OUT, "files")
    shutil.rmtree(at, ignore_errors=True)
    for name, n, share in FILES:
        base = source(rng, n)
        write(os.path.join(at, name, "a.py"), base)
        write(os.path.join(at, name, "b.py"), changed(rng, base, share))
    name, n, share = FOLDERS
    for i in range(n):
        rel = os.path.join(f"pkg{i // 100}", f"module{i}.py")
        base = source(rng, rng.randint(20, 80))
        write(os.path.join(at, name, "a", rel), base)
        r = rng.random()
        if r >= share:
            write(os.path.join(at, name, "b", rel), base)
        elif r < share / 3:
            write(os.path.join(at, name, "b", rel), changed(rng, base, 0.1))
        elif r < share * 2 / 3:
            pass  # removed
        else:
            write(os.path.join(at, name, "b", rel), base)
            write(os.path.join(at, name, "b", os.path.dirname(rel), f"new{i}.py"), source(rng, 30))
    return at


def size(path):
    """Bytes on disk of everything in a folder."""
    out = subprocess.run(["du", "-sk", path], capture_output=True, text=True, check=True).stdout
    return int(out.split()[0]) * 1024


def run(program, args, picture, home):
    """One timed opening. Each program has its own home folder, empty when the benchmark starts, so that
    neither reads your settings and both can keep caches from the untimed first run, as they would for anyone."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
    env["HOME"] = home
    for _ in range(3):
        out = subprocess.run([TIMER, picture, program, *args], env=env, capture_output=True, text=True, timeout=300)
        if out.returncode != 3:
            break
        print(f"  {out.stderr.strip()}")
    if out.returncode != 0:
        sys.exit(f"bench: {os.path.basename(program)} {' '.join(args)}: {out.stderr.strip()}")
    return json.loads(out.stdout)


def merges():
    report = os.path.join(OUT, "merges.json")
    if os.path.exists(report):
        os.remove(report)
    test = "meld.chunks.automatic merges agree with git merge-file"
    subprocess.run(["blood", "test", test, "--engine", "native", f"--timeout={test}=600"], cwd=ROOT, check=True,
                   env={**os.environ, "BLOODY_MELD_BENCH": report}, stdout=subprocess.DEVNULL)
    with open(report) as f:
        return json.load(f)


def spread(xs, fmt):
    return f"{fmt(statistics.median(xs))} ({fmt(min(xs))} to {fmt(max(xs))})"


def measure(programs, tests, homes, rounds):
    """Each test once in each program untimed, then the rounds, taking turns at going first."""
    results = {}
    for test, args in tests:
        print(f"{test}: once each without timing")
        for name, prog in programs.items():
            run(prog, args, os.path.join(OUT, f"{test}-{name.replace(' ', '-').lower()}-warmup.png"), homes[name])
        for r in range(rounds):
            order = list(programs.items()) if r % 2 == 0 else list(programs.items())[::-1]
            for name, prog in order:
                pic = os.path.join(OUT, f"{test}-{name.replace(' ', '-').lower()}-{r + 1}.png")
                got = run(prog, args, pic, homes[name])
                results.setdefault((test, name), []).append(got)
                print(f"{test}: round {r + 1}, {name}: {got['seconds']:.2f} s, {got['memory_mb']:.0f} MB")
    return results


def main():
    p = argparse.ArgumentParser()
    p.add_argument("ours", help="the folder of the build we publish")
    p.add_argument("meld", help="Meld.app")
    p.add_argument("--rounds", type=int, default=5)
    p.add_argument("--only", default="")
    a = p.parse_args()
    programs = {
        "Bloody Meld": os.path.join(a.ours, "bloody-meld"),
        "Meld": os.path.join(a.meld, "Contents", "MacOS", "Meld"),
    }
    for name, prog in programs.items():
        if not os.access(prog, os.X_OK):
            sys.exit(f"bench: no {name} at {prog}")
    print("Making the test files")
    files = make_files()
    tests = [(name, [os.path.join(files, name, "a.py"), os.path.join(files, name, "b.py")]) for name, _, _ in FILES]
    tests.append((FOLDERS[0], [os.path.join(files, FOLDERS[0], "a"), os.path.join(files, FOLDERS[0], "b")]))
    if a.only:
        tests = [t for t in tests if t[0] in a.only.split(",")]
    homes = {name: tempfile.mkdtemp(prefix="bloody-meld-bench-home-") for name in programs}
    try:
        results = measure(programs, tests, homes, a.rounds)
    finally:
        for h in homes.values():
            shutil.rmtree(h, ignore_errors=True)
    print("Merging 2,000 random files")
    m = merges()


    sizes = {"Bloody Meld": size(a.ours), "Meld": size(a.meld)}
    version = subprocess.run([programs["Bloody Meld"], "--version"], capture_output=True, text=True).stdout.strip()
    meld_version = subprocess.run(["defaults", "read", os.path.join(a.meld, "Contents", "Info.plist"),
                                   "CFBundleShortVersionString"], capture_output=True, text=True).stdout.strip() + "+" + subprocess.run(["defaults", "read", os.path.join(a.meld, "Contents", "Info.plist"), "CFBundleVersion"], capture_output=True, text=True).stdout.strip()
    commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    mac = subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string"], capture_output=True, text=True).stdout.strip()
    memory = int(subprocess.run(["sysctl", "-n", "hw.memsize"], capture_output=True, text=True).stdout) // 2**30

    lines = [
        f"Measured on {time.strftime('%d %B %Y')} on an {mac} with {memory} GB, macOS {platform.mac_ver()[0]}: "
        f"{version} (commit {commit}) and Meld for Mac {meld_version}. The median of {a.rounds} runs, with the "
        "fastest and the slowest in brackets.",
        "",
        "| Test | Opening, Bloody Meld | Opening, Meld | Memory, Bloody Meld | Memory, Meld |",
        "|---|---|---|---|---|",
    ]
    for test, _ in tests:
        ours, theirs = results[(test, "Bloody Meld")], results[(test, "Meld")]
        secs = lambda rs: spread([r["seconds"] for r in rs], lambda x: f"{x:.2f} s")
        mem = lambda rs: f"{statistics.median([r['memory_mb'] for r in rs]):.0f} MB"
        lines.append(f"| {test.capitalize()} | {secs(ours)} | {secs(theirs)} | {mem(ours)} | {mem(theirs)} |")
    lines += [
        "",
        f"Size: Bloody Meld {sizes['Bloody Meld'] / 2**20:.1f} MB, Meld {sizes['Meld'] / 2**20:.0f} MB.",
        "",
        f"Merges: in {m['merges']:,} random merges, Git merged {m['git_clean']:,} cleanly, and Bloody Meld gave the same "
        f"text in {m['clean_same']:,} of them. Git left a conflict in {m['git_conflict']:,}, and Bloody Meld left "
        f"something to decide in {m['conflict_same']:,} of them.",
    ]
    text = "\n".join(lines) + "\n"
    with open(os.path.join(OUT, "results.md"), "w") as f:
        f.write(text)
    print()
    print(text)
    print(f"Now look at the pictures in {OUT}: each has to show a finished comparison.")


if __name__ == "__main__":
    main()
