<p align="center">
  <img src="packaging/bloody-meld.png" width="160" height="160" alt="The Bloody Meld logo: a red drop inside a square spiral of crimson and charcoal">
</p>

<h1 align="center">bloody-meld</h1>

<p align="center">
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
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/merge-dark.png">
    <img src="docs/images/merge-light.png" width="900" alt="A three-way merge in Bloody Meld. The result is in the middle, with one version on each side. A new line is green, changed lines are blue, and a conflict is red. Arrows between the panes copy each change.">
  </picture>
</p>

This is an alpha, version 0.0.1. Expect rough edges, and keep your work in version control. To try it,
[build it](#build) and run `bloody-meld playground`.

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

- **[Let an agent resolve conflicts](#let-an-agent-resolve-conflicts)** with one line to paste. The instructions come with the program.
- **[See why each side changed](#see-why-each-side-changed).** Every conflict comes with the commits behind it, as text or JSON.
- **[See conflicts before you merge](#see-why-each-side-changed)**, without touching a file.
- **[Check a finished merge](#check-a-finished-merge)** for changes that were lost, and lines that come from neither side.
- **[Practise safely](#practise-on-a-sample)** on a sample repository full of conflicts, with known answers.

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

The arrows between the panes push a change into the middle. You can also type there.

### Version control

```sh
bloody-meld .    # what changed in this working copy
```

Open a file to compare it with the last commit. A file in conflict opens as a three-way merge.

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

These commands run in a terminal and don't open a window. `conflicts` and `check` never change a file, and need Git
2.40 or newer.

### Let an agent resolve conflicts

When a merge, rebase, cherry-pick or revert stops at conflicts, paste this to your agent:

> Run `bloody-meld agents` and follow it to resolve the conflicts in this repository.

The instructions always fit the version you have. To make your agent remember them for next time, paste this once:

> Run `bloody-meld agents --skill` and save what it prints as a personal skill called bloody-meld.

### See why each side changed

```sh
bloody-meld conflicts            # every conflict that is still open
bloody-meld conflicts feature    # what would conflict if you merged the branch "feature" now
bloody-meld conflicts --json     # all the details: the three texts, full commit messages and related lines
```

For the merge in the picture above, it prints:

```text
Merging feature into main: 1 conflict in 1 file

shop.py#1  both edited, lines 12–20
  ours    4e0ccca Round prices to cents
  theirs  708c256 Add tax to the total
  see     shop.py:19  return f"Total: {total(cart):.2f}"
```

### Check a finished merge

`bloody-meld check` compares the result with both sides. Here someone kept only our side, and the tax is gone:

```text
1 thing to look at

shop.py:12  lost: A conflict was resolved without their change
  -     price = sum(POTIONS[n] for n in cart)
  -     return price * (1 + TAX)
  +     price = 0
  +     for name in cart:
  +         price += POTIONS[name]

This can't tell whether the code works, so run the project's tests too.
```

It exits with 0 when there is nothing to look at and 1 when there is, so scripts can use it too.

### Practise on a sample

```sh
bloody-meld playground
```

It makes a repository that is stopped in the middle of a merge, for you or your agent to finish. The
[guide](docs/playground.md) says what a good result is.

## Build

You need [Blood](https://github.com/anomalyco/blood#install) 0.0.26 or newer.

```sh
make            # builds ./bloody-meld
make install    # copies it to ~/.local/bin (change with PREFIX=/usr/local);
                # on Linux, adds it to the applications menu too
make app        # macOS only: builds "build/Bloody Meld.app"
make check      # type-checks and runs the tests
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

I'm a fan of the original project, and that's why I've been fighting to have [Meld on my Mac since 2013](https://gist.github.com/p1nox/6102015). You can see all the fixes and tweaks of the past [13+ years](https://gist.github.com/p1nox/6102015/revisions) in the gist's history. Meld is still the merge tool I want, and I'm grateful to the people who kept bringing it to the Mac. A special shout-out to [@dehesselle](https://gitlab.com/dehesselle) for maintaining the [macOS version of Meld](https://gitlab.com/dehesselle/meld_macos).

In these times of "code generation abundance", and with Claude's 2x promotions every now and then, I had the idea of rewriting it in Blood, because why not, even if [Tampon](https://x.com/thekitze/status/2137107194650698108) is on the way? 😂 Why the aesthetics? "Blood is the key!" and the [Eternal Conflict](https://diablo.fandom.com/wiki/Eternal_Conflict) unleashed my memories of [Diablo](https://en.wikipedia.org/wiki/Diablo_(series)). Also, the name was too cool not to own 👹 🩸.

## Not here yet

- **Windows.** Bloody Meld runs on macOS and Linux only.
- **From Meld:** dropping files on the window, translations, and remembering a maximised window.

The [checklist](docs/parity.md) compares every feature with Meld's. The [design notes](docs/design.md)
explain the icon and interface choices, and the [plan](docs/plan.md) has what comes next. To help, start with
[contributing](CONTRIBUTING.md).

## Licence

GPL version 2 or later, like Meld, whose design, colours and merge rules this program follows. See
[COPYING](COPYING).

The Meld icon above is by the GNOME Design Team
([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)), and the Blood icon comes from
[Blood](https://github.com/anomalyco/blood) (MIT).
