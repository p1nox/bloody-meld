# bloody-meld

<p align="center">
  <img src="packaging/bloody-meld.png" width="160" height="160" alt="The Bloody Meld logo: a red drop inside a square spiral of crimson and charcoal">
</p>

<p align="center">
  <a href="https://deepwiki.com/p1nox/bloody-meld"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>
  <a href="https://discord.gg/Y7hfXE7kh3"><img src="https://img.shields.io/badge/Discord-join-5865F2?logo=discord&amp;logoColor=white" alt="Join the Discord"></a>
  <a href="COPYING"><img src="https://img.shields.io/badge/license-GPL--2.0--or--later-blue" alt="License: GPL v2 or later"></a>
</p>

<img src="assets/icons/meld.svg" height="16" alt=""> [Meld](https://gitlab.gnome.org/GNOME/meld) rewritten in
<img src="assets/icons/blood.svg" height="16" alt=""> [Blood](https://github.com/anomalyco/blood) as one
self-contained native program, with no Python or GTK.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/merge-dark.png">
    <img src="docs/images/merge-light.png" width="900" alt="A three-way merge in Bloody Meld. The result is in the middle, with one version on each side. A new line is green, changed lines are blue, and a conflict is red. Arrows between the panes copy each change.">
  </picture>
</p>

This is an alpha, version 0.0.1. Expect rough edges, and keep your work in version control.

- Compare two or three files side by side, edit them in place, and push changes across with a click.
  You also get syntax colours in four schemes, line wrapping, search with regular expressions, and filters for what to ignore.
- Merge three ways. Changes that don't conflict merge by themselves; conflicts wait for you.
- Compare two or three folders or archives, and copy files between them.
- Compare pictures.
- Give a coding agent what it needs to resolve conflicts, and check that the result lost nothing. See
  [below](#with-a-coding-agent).
- See what changed in a Git working copy, and stage, commit, revert, pull and push. Mercurial, Subversion,
  Bazaar, Darcs and CVS work too.

## Build

You need [Blood](https://github.com/anomalyco/blood#install) 0.0.26 or newer.

```sh
make            # builds ./bloody-meld
make install    # copies it to ~/.local/bin (change with PREFIX=/usr/local);
                # on Linux, adds it to the applications menu too
make app        # macOS only: builds "build/Bloody Meld.app"
make check      # type-checks and runs the tests
```

If something goes wrong, see the [common problems](docs/problems.md).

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

## Use

```sh
bloody-meld old.txt new.txt                # two files
bloody-meld mine.txt base.txt theirs.txt   # three files; merge into the middle one
bloody-meld folder1 folder2                # folders
bloody-meld .                              # what changed in this Git working copy
bloody-meld --newtab old.txt new.txt       # in the window that is already open, without waiting for it
bloody-meld --newtab                       # an empty window
bloody-meld --help                         # everything else
```

`make install` also adds `bmeld`, a shorter name for the same command: `bmeld old.txt new.txt`.

To try a merge without risking your own work, run `bloody-meld playground`. It makes a sample repository
full of conflicts; the [guide](docs/playground.md) says what to expect.

To use it as Git's diff and merge tool:

```sh
git config --global diff.tool bloody-meld
git config --global difftool.bloody-meld.cmd 'bloody-meld "$LOCAL" "$REMOTE"'
git config --global merge.tool bloody-meld
git config --global mergetool.bloody-meld.cmd 'bloody-meld --auto-merge "$LOCAL" "$BASE" "$REMOTE" --output "$MERGED"'
```

The merge starts from the common ancestor in the middle, with everything that doesn't conflict already
merged. Save it with Ctrl+S (⌘S) and close the window.

## With a coding agent

When a merge, rebase, cherry-pick or revert stops at conflicts, paste this to your agent:

> Run `bloody-meld agents` and follow it to resolve the conflicts in this repository.

The instructions come with the program, so they always fit the version you have. To make your agent
remember them for next time, paste this once:

> Run `bloody-meld agents --skill` and save what it prints as a personal skill called bloody-meld.

It uses two commands that are useful without an agent too. They need Git 2.40 or newer, and never change a file.

```sh
bloody-meld conflicts            # every conflict, with the commits on each side that explain it
bloody-meld conflicts my-branch  # what would conflict if you merged my-branch now
bloody-meld check                # what a resolved merge lost, added, or changed for no reason
```

## Keys

On macOS, use ⌘ for Ctrl and ⌃⌘ for Alt.

| Keys | What they do |
|---|---|
| Alt+Down, Alt+Up (or Ctrl+D, Ctrl+E) | Next, previous change |
| Ctrl+K, Ctrl+J | Next, previous conflict |
| Alt+Left, Alt+Right | Push the change left or right; in folders, copy the file |
| Alt+Shift+Right, Alt+Shift+Left | Pull the change from the left or right |
| Alt+[, Alt+; | Copy the change above or below the one on the left |
| Alt+], Alt+' | Copy the change above or below the one on the right |
| Alt+\ | Swap the sides |
| Alt+Delete | Delete the change; in folders, move to the trash; in version control, revert |
| Alt+PageDown, Alt+PageUp | Next, previous pane |
| Ctrl+S, Ctrl+Shift+S, Ctrl+Shift+L | Save, save as, save all |
| Ctrl+Z, Ctrl+Shift+Z | Undo, redo |
| Ctrl+F, Ctrl+G, Ctrl+Shift+G | Find, next match, previous match |
| Ctrl+I | Go to line |
| Escape | Close the search; in folders, stop the scan |
| Ctrl+R | Reload |
| Ctrl+M (⇧⌘M on macOS) | Commit |
| Ctrl+Shift+O | Open in another program |
| Ctrl+comma, F1, F10 | Preferences, all shortcuts, menu |
| Ctrl+T, Ctrl+W, Ctrl+PageDown, Ctrl+PageUp | New tab, close tab, next tab, previous tab |
| Ctrl+=, Ctrl+-, Ctrl+0 | Text size |

Click an arrow between two panes to push that change. Hold Shift to delete it instead, or Ctrl to copy
it above the other side's lines.

## Motivation

I'm a fan of the original project, and that's why I've been fighting to have
[Meld on my Mac since 2013](https://gist.github.com/p1nox/6102015). You can see all the fixes and tweaks of
the past [13+ years](https://gist.github.com/p1nox/6102015/revisions) in the gist's history. Meld is still
the merge tool I want, and I'm grateful to the people who kept bringing it to the Mac. A special shout-out to
[@dehesselle](https://gitlab.com/dehesselle) for maintaining the
[macOS version of Meld](https://gitlab.com/dehesselle/meld_macos).

But in these times of "code generation abundance", and with Claude's 2x promotions every now and then, I had
to rewrite it in the new kid on the block, Blood, even if
[Tampon](https://x.com/thekitze/status/2137107194650698108) is on the way 😂. I'm also a fan of Diablo, so you
can see the resemblance in the logo, and the name was too cool not to own 👹 🩸.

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
