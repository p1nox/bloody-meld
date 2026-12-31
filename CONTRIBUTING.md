# Contributing

Bugs, ideas and changes are welcome. The [roadmap](docs/roadmap.md) says what comes next, and the
[checklist](docs/parity.md) what Meld does that we don't. For something big, open an issue first.

## Build and test

[The README](README.md#build) says what you need to build it.

| Command | What it does | When |
|---|---|---|
| `make check` | Checks the types, runs the tests, and tries the commands of the program | Before every change you send |
| `make check-linux` | The same on Linux in a container, then uses a real window. It needs Docker, 2 GB of free space for it, and a few minutes | When you change `main.blood`, `native/`, or something about Linux |
| `python3 tests/breaks.py` | Breaks copies of the code and lists the breaks that no test notices. It takes several minutes | To find what isn't tested |
| `make bench` | Measures it against Meld for Mac: see the [benchmark guide](docs/benchmarks.md) | Before a release that changes how files are read, compared or drawn |
| `make animation` | Records the animation in the README and on the website, in the Linux container. Copy `resolve.gif` and `resolve.png` from `build/linux` to `docs/images` | When the window looks different |
| `make site` | Puts the [website](site/) together in `build/site`, to open in a browser. GitHub publishes it on every change to `main` | When you change the page or the README, or the pictures it shows |

Run one test, or a group, with `blood test -k 'part of its name'`. When `make check-linux` finds a problem in the window, there is
a picture of it in `build/linux`.

## Releasing

1. Set the version in `package.blood`, and say what changed in [CHANGELOG.md](CHANGELOG.md).
2. Run `make check`, `make check-linux` and `python3 tests/breaks.py`, and `make bench` if the speed may have changed.
3. Commit, then tag and push: `git tag v0.0.2 && git push origin main v0.0.2`.

The [release workflow](.github/workflows/release.yml) then tests it again, builds the downloads, installs the Linux
ones with `install.sh` on Ubuntu 22.04, and publishes the release with its checksums. The Linux downloads are built
on Ubuntu 22.04 (`make dist-linux`), so that they start on every newer system. Don't mark a release as a pre-release:
`install.sh` would skip it.

## How it is arranged

Every file in `src`, apart from the tests, starts with a line that says what it is for. From the bottom up:

| Files | What they do |
|---|---|
| `buffer`, `chunks`, `filters`, `accents`, `highlight` | Text: lines, differences, merging, what to ignore, and colours |
| `filediff`, `dirdiff`, `vc`, `picture` | What a tab holds: a comparison of files, folders or pictures, or a working copy |
| `app`, `commands` | The state of the window, what each command does, its keys and its menus |
| `fileview`, `view`, `panels`, `list`, `theme` | Drawing. They read the state and send messages, and never change files |
| `main`, `native/mac.m` | The loop around it: the clipboard, timers, dialogs, and the programs it starts |
| `cli`, `conflicts`, `agents`, `playground` | The commands that work without a window |
| `prefs` | What is kept between runs |

A key or a click becomes a message. `App.on` deals with it, and then the window is drawn again from the state. So most
things can be tested without a screen.

## Writing tests

- Tests of one function sit next to it. Longer ones are in `src/*_tests.blood`.
- `rig(paths)` in `window_tests.blood` opens a window that isn't on the screen. Use it with real clicks and keys:
  `r.click(x, y)`, `r.press(.Save)`.
- `drawn(r)` gives what the window says, a row at a time, and `painted(r, colour)` where a colour is. There are no
  saved pictures to keep up to date.
- What needs a real window goes in `tests/linux/window.sh`. Check its effect, such as a saved file or a commit.
- Make files in `fresh()`, a new temporary folder, and remove it with `defer`.

When you fix a bug, add a test that fails without the fix. Anything that saves, replaces or removes files needs one.

## What came from Meld

The rules for three-way merging in `chunks.blood` are ported from Meld's `matchers/diffutil.py` and `matchers/merge.py`.
Scrolling the panes together, in `chunks.blood` and `filediff.blood`, is ported from its `filediff.py` and `misc.py`. The filters
you start with are copied from Meld, and the arguments, the colours and the keys follow it. The rest is written from scratch.

When you aren't sure how something should work, see what [Meld](https://gitlab.gnome.org/GNOME/meld) does. If we do it
differently on purpose, say so in the [checklist](docs/parity.md#what-we-do-differently).

Like Meld, this is under the [GPL, version 2 or later](COPYING), and so is what you contribute.
If you port or copy more of Meld, copy the copyright lines of the file it comes from. Its `meld/vc` folder has a licence of its own (BSD),
which has to be copied too.

Built programs contain parts of Blood, so its licences are in `packaging/licenses/blood`, and `make install` and `make app` include
them. When you move to a newer Blood, copy them again from `~/.blood/toolchains/<version>`.
