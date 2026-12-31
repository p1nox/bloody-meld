<p align="center">
  <img src="packaging/bloody-meld.png" width="160" height="160" alt="The Bloody Meld logo: a red drop inside a square spiral of crimson and charcoal">
</p>

<h1 align="center">bloody-meld</h1>

<p align="center">
  <a href="https://github.com/p1nox/bloody-meld/actions/workflows/test.yml"><img src="https://github.com/p1nox/bloody-meld/actions/workflows/test.yml/badge.svg" alt="Tests"></a>
  <a href="https://deepwiki.com/p1nox/bloody-meld"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>
  <a href="https://discord.gg/Y7hfXE7kh3"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&amp;logoColor=white" alt="Join the Discord"></a>
  <a href="COPYING"><img src="https://img.shields.io/badge/license-GPL--2.0--or--later-blue" alt="License: GPL v2 or later"></a>
</p>

<p align="center">
  <img src="assets/icons/meld.svg" height="16" alt=""> <a href="https://gitlab.gnome.org/GNOME/meld">Meld</a> rewritten in
  <img src="assets/icons/blood.svg" height="16" alt=""> <a href="https://github.com/anomalyco/blood">Blood</a> as one
  self-contained native program, with no Python or GTK.
</p>

<p align="center">
  <img src="docs/images/resolve.gif" width="825" alt="Resolving a conflict in Bloody Meld: both sides added a function in the same place. The function from the left goes into the result, the one from the right goes below it, the brace they shared is typed in, and the file is saved.">
</p>

<p align="center">
  <img src="docs/images/merge-light.png" width="900" alt="A three-way merge in Bloody Meld, in the light theme. The result is in the middle, with one version on each side. A new line is green, changed lines are blue, and a conflict is red. Arrows between the panes copy each change.">
</p>

This is an alpha, version 0.0.1. Expect rough edges, and keep your work in version control. To try it,
[install it](#install) and [practise on a sample](#practise-on-a-sample).

## Install

On macOS with Apple silicon (version 15 or newer), or Linux on ARM or Intel/AMD:

```sh
curl -fsSL https://raw.githubusercontent.com/p1nox/bloody-meld/main/install.sh | sh
```

It installs to `~/.local/bin`, as `bloody-meld` and the shorter `bmeld`. Run it again to update. On Linux it needs glibc 2.35 or
newer (Ubuntu 22.04, Debian 12 and later) and a Vulkan driver, and it says so when one is missing. To remove it,
delete `~/.local/bin/bloody-meld`, `~/.local/bin/bmeld` and `~/.local/share/bloody-meld`, and on Linux also
`bloody-meld.desktop` in `~/.local/share/applications` and `bloody-meld.png` in `~/.local/share/icons/hicolor/256x256/apps`.

You can also download a release from the [releases page](https://github.com/p1nox/bloody-meld/releases), or
[build it](#build).

## Features

**Traditional**, for you, in a window:

- **[Compare files](#files-folders-and-pictures)**, two or three side by side. Edit them in place, and push changes across with a click.
- **[Compare folders, archives and pictures](#files-folders-and-pictures)**, and copy files between folders.
- **[Merge three ways](#three-way-merges).** Changes that don't conflict can merge by themselves; conflicts wait for you.
- **[See what changed in Git](#version-control)**, and stage, commit, revert, pull and push. Mercurial, Subversion,
  Bazaar, Darcs and CVS work too.
- **[Plug it into Git](#as-gits-diff-and-merge-tool)** as its diff and merge tool.
- **[Keep your keys](docs/keys.md).** The shortcuts are Meld's, or close to them.

**Agentic**, for you and your coding agent, in a terminal:

- **[Let an agent resolve conflicts](#let-an-agent-resolve-conflicts)** with one line to paste.
- **[Nothing else to install](#agentic-usage).** No skills, plugins or servers: the commands and the instructions for agents are all in
  the program.
- **[See why each side changed](#see-why-each-side-changed).** Every conflict comes with the commits behind it, as text or JSON.
- **[See conflicts before you merge](#see-why-each-side-changed)**, without touching a file.
- **[Check a finished merge](#check-a-finished-merge)** for changes that were lost, and lines that come from neither side.

To test any of this without risking your own work, you or your agent can [practise on a sample](#practise-on-a-sample).

## Benchmarks

Against Meld for Mac 3.22.3, on an Apple M2 Pro with 16 GB, from starting the program to a finished comparison on
the screen. The median of 5 runs:

| Test | Bloody Meld | Meld | Memory, Bloody Meld | Memory, Meld |
|---|---|---|---|---|
| Small file, 1,000 lines | 0.49 s | 5.03 s | 65 MB | 105 MB |
| Rewrite, 20,000 lines, 40% changed | 0.48 s | 5.99 s | 73 MB | 136 MB |
| Large file, 100,000 lines | 0.25 s | 24.80 s | 76 MB | 188 MB |
| Folders, 5,000 files | 0.70 s | 4.60 s | 86 MB | 82 MB |

The app is 5.1 MB, against Meld's 141 MB. In 2,000 random merges, wherever Git merged cleanly, Bloody Meld gave
the same result. The [benchmark guide](docs/benchmarks.md#results) has how it was measured, the fastest and slowest
runs, and what to keep in mind. Run it yourself with `make bench`.

## Traditional usage

### Files, folders and pictures

```sh
bloody-meld old.txt new.txt             # two files
bloody-meld folder1 folder2             # folders, or archives such as a.zip b.zip
bloody-meld before.png after.png        # pictures
bloody-meld --newtab old.txt new.txt    # in the window that is already open, without waiting for it
bloody-meld --newtab                    # an empty window
bloody-meld --help                      # everything else
```

You also get syntax colours in four schemes, line wrapping, search with regular expressions, and filters for what
to ignore.

### Three-way merges

```sh
bloody-meld mine.txt base.txt theirs.txt                 # merge into the middle one
bloody-meld --auto-merge mine.txt base.txt theirs.txt    # start with everything that doesn't conflict merged
```

Automatic merging marks unresolved lines with `(??)`. Use the arrows between the panes to push a change into
the middle, or type there to combine changes. Add `--output result.txt` to save to a separate file.
Automatic merging includes changes to blank lines and the final newline even when **Ignore blank lines**
hides them. Recent comparisons remember the merge mode and the output path. If an in-place
merge changed the middle file, reopening shows the saved result. If a separate output already
exists, saving asks before replacing it.

### Version control

```sh
bloody-meld .    # what changed in this working copy
```

Open a file to compare it with the last commit. A file in conflict opens as a three-way merge.
Stage and Mark as resolved check all selected Git conflicts before staging anything.
They flag leftover markers, including a lone `=======` divider. Bloody Meld uses the marker width
Git recorded in `AUTO_MERGE` when available, so a change to `conflict-marker-size` during the merge
doesn't hide the original markers.
Before a commit from a subfolder, it checks for staged changes outside that folder, including
submodule revisions that Git's display settings hide.

**Be careful with a repository that came as an archive or a copied folder.** Its own Git settings can name programs to run, and
Git runs them as soon as you open that folder or a file in it, or use `conflicts` or `check` there, as it does for
`git status`. The other version control programs have settings like that too. A repository you cloned yourself doesn't
bring any along, and comparing two folders (`bloody-meld folder1 folder2`) doesn't start Git.

### As Git's diff and merge tool

```sh
git config --global diff.tool bloody-meld
git config --global difftool.bloody-meld.cmd 'bloody-meld "$LOCAL" "$REMOTE"'
git config --global merge.tool bloody-meld
git config --global mergetool.bloody-meld.cmd 'bloody-meld --auto-merge "$LOCAL" "$BASE" "$REMOTE" --output "$MERGED"'
```

`git mergetool` then starts from the common ancestor in the middle, with everything that doesn't conflict already
merged. Save it with Ctrl+S (⌘S) and close the window.

## Agentic usage

**Everything is in the program.** Bloody Meld has no skill, plugin or MCP server to install or download. An agent only needs to run
`bloody-meld`, which also tells it what to do, so the instructions always fit the version you have.

These commands run in a terminal and don't open a window. `conflicts` and `check` leave the working tree
and index alone. Both need Git 2.40 or newer.

### Let an agent resolve conflicts

When a merge, rebase, cherry-pick or revert stops at conflicts, paste this to your agent:

> Run `bloody-meld agents` and follow it to resolve the conflicts in this repository.

This is a real session on the [sample](#practise-on-a-sample), shortened to one of its 28 conflicts:

<p align="center">
  <img src="docs/images/agent.png" width="900" alt="An agent runs bloody-meld agents, reads the conflict in eternal_conflict.cpp with the commit messages of both sides, and combines both changes. It then runs bloody-meld check, compiles the code, and fixes necromancer.cpp, which Git had merged without a conflict but which no longer compiled.">
</p>

You can paste that line each time. If you want your agent to remember it, paste this once. It saves a note of a few lines that says
to run `bloody-meld agents`:

> Run `bloody-meld agents --skill` and save what it prints as a personal skill called bloody-meld.

### See why each side changed

```sh
bloody-meld conflicts            # unresolved conflicts and files still waiting for staging
bloody-meld conflicts feature    # what would conflict if you merged the branch "feature" now
bloody-meld conflicts --json     # all the details: the three texts, full commit messages and related lines
```

For the file in the pictures above, it prints:

```text
Merging feature into main: 28 conflicts in 16 files
…
eternal_conflict.cpp#1  both edited, lines 18–22
  ours    eaacd19 Make every hit do at least 1 damage
  theirs  1179019 Open Act V and Hell difficulty

…
```

### Check a finished merge

`bloody-meld check` compares the result with both sides. Here someone kept only our side, and the bonus for Hell is gone:

```text
eternal_conflict.cpp:18  lost: A conflict was resolved without their change
  -     return hit * HELL_PERCENT / 100;
```

During a merge, `conflicts` and `check` read the working file for paths Git still lists as unmerged.
Once you remove the last marker in a text file, `conflicts --json` counts its conflicts as resolved
and lists the path in `pending` until you stage the file or its deletion.
After you stage a path, both inspect the staged copy. If you edit it again, `check` flags the unstaged
changes. [Compare the two copies](docs/problems.md#with-git) before staging again.
After the merge, `check` inspects the merge commit at HEAD.

It exits with 0 if it detects no problems, 1 if it finds something to review, and 2 if it cannot check the merge.
Review `git diff --cached` before committing and run the project's tests too.

## Practise on a sample

```sh
bloody-meld playground
```

It makes a small repository that is stopped in the middle of a merge, for you or your agent to finish. The pictures
above come from it. The [guide](docs/playground.md) says what a good result is, so you can see how well it went.

## Build

You need [Blood](https://github.com/anomalyco/blood#get-started) 0.0.26 or newer.

```sh
make            # builds ./bloody-meld
make install    # copies it to ~/.local/bin (change with PREFIX=/usr/local);
                # on Linux, adds it to the applications menu too
make app        # macOS only: builds "build/Bloody Meld.app"
make check      # type-checks and runs the tests
make dist       # packs the download for this system in build/dist, as a release does
make bench      # macOS only: measures it against Meld, see docs/benchmarks.md
```

`make install` also adds `bmeld`, a shorter name for the same command: `bmeld old.txt new.txt`. If something goes
wrong, see the [common problems](docs/problems.md).

**macOS** needs version 15 or newer, and the Xcode Command Line Tools, 16.3 or newer.

**Linux** needs Clang 19 or newer, a Vulkan driver, and these packages (Debian and Ubuntu names):

```sh
sudo apt install clang-19 lld-19 libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev libdbus-1-dev mesa-vulkan-drivers
```

It also needs [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29. Unpack a release and
copy its `include` files to `/usr/local/include` and `lib/libwgpu_native.so` to `/usr/local/lib`, then
run `sudo ldconfig`.

To choose files in a dialog on Linux, install `zenity` or `kdialog`. Without them you can type or paste
paths.

## Motivation

I'm a fan of the original project, and that's why I've been fighting to have [Meld on my Mac since 2013](https://gist.github.com/p1nox/6102015). You can see all the fixes and tweaks of the past [13+ years](https://gist.github.com/p1nox/6102015/revisions) in the gist's history. Meld has been my favorite merge tool since the beginning, and I'm grateful to the people who kept bringing it to Mac. A special shout-out to [@dehesselle](https://gitlab.com/dehesselle) for maintaining the [macOS version of Meld](https://gitlab.com/dehesselle/meld_macos).

In these times of "code gen abundance" and occasional promotions from AI providers, I had the idea of rewriting it in Blood. Because why not, even if [Tampon](https://x.com/thekitze/status/2137107194650698108) is on the way? 😂. Why the aesthetics? ["Blood is the key!"](https://youtu.be/0SSYzl9fXOQ?t=155) + [Eternal Conflict](https://diablo.fandom.com/wiki/Eternal_Conflict) = [Diablo](https://en.wikipedia.org/wiki/Diablo_(series)) and [Meld](https://meldmerge.org/), the circle is complete 👹🩸🔀.

## Not here yet

- **Windows.** Bloody Meld runs on macOS and Linux only.
- **From Meld:** dropping files on the window, translations, and remembering a maximised window.

The [checklist](docs/parity.md) compares every feature with Meld's. The [design notes](docs/design.md)
explain the icon and interface choices, and the [plan](docs/plan.md) has what comes next. To help, start with
[contributing](CONTRIBUTING.md).

## Licence

Copyright © 2026 Raul Pino, and the Meld authors for the parts ported from Meld.

GPL version 2 or later, like Meld, whose design, colours and merge rules this program follows. See
[COPYING](COPYING). Parts of Blood are included under [their own licences](packaging/licenses/blood).

Bloody Meld is not affiliated with Meld or GNOME.

The Meld icon above is by the GNOME Design Team
([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)), and the Blood icon comes from
[Blood](https://github.com/anomalyco/blood) (MIT).

The angels and demons in the sample are a homage to Diablo II. Its code is made up and doesn't come from the game. Diablo is a
trademark of Blizzard Entertainment, which has nothing to do with this project.
