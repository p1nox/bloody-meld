# Bloody Meld

A visual diff and merge tool for macOS and Linux. It is a rewrite of
[Meld](https://gitlab.gnome.org/GNOME/meld) in [Blood](https://github.com/anomalyco/blood):
one native program, with no Python or GTK to install.

- Compare two or three files side by side, edit them in place, and push changes across with a click.
  With syntax colours, line wrapping, search with regular expressions, and filters for what to ignore.
- Merge three ways. Changes that don't conflict merge by themselves; conflicts wait for you.
- Compare two or three folders or archives, and copy files between them.
- Compare pictures.
- See what changed in a Git working copy; stage, commit, revert, pull and push. Mercurial, Subversion,
  Bazaar, Darcs and CVS work too.

## Build

You need [Blood](https://github.com/anomalyco/blood#install) 0.0.26 or newer.

```sh
make            # builds ./bloody-meld
make install    # copies it to ~/.local/bin (change with PREFIX=/usr/local)
make app        # macOS only: builds "build/Bloody Meld.app"
make check      # type-checks and runs the tests
```

**macOS** needs the Xcode Command Line Tools, 16.3 or newer.

**Linux** needs Clang 19 or newer, a Vulkan driver, and these packages (Debian and Ubuntu names):

```sh
sudo apt install clang-19 lld-19 libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev libdbus-1-dev mesa-vulkan-drivers
```

It also needs [wgpu-native](https://github.com/gfx-rs/wgpu-native/releases) v29. Unpack a release and
copy its `include` files to `/usr/local/include` and `lib/libwgpu_native.so` to `/usr/local/lib`, then
run `sudo ldconfig`.

## Use

```sh
bloody-meld old.txt new.txt                # two files
bloody-meld mine.txt base.txt theirs.txt   # three files; merge into the middle one
bloody-meld folder1 folder2                # folders
bloody-meld .                              # what changed in this Git working copy
bloody-meld --newtab old.txt new.txt       # in the window that is already open, without waiting for it
bloody-meld --help                         # everything else
```

As Git's diff and merge tool:

```sh
git config --global diff.tool bloody-meld
git config --global difftool.bloody-meld.cmd 'bloody-meld "$LOCAL" "$REMOTE"'
git config --global merge.tool bloody-meld
git config --global mergetool.bloody-meld.cmd 'bloody-meld --auto-merge "$LOCAL" "$BASE" "$REMOTE" --output "$MERGED"'
```

The merge starts from the common ancestor in the middle, with everything that doesn't conflict already
merged. Save it with Ctrl+S (⌘S) and close the window.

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
| Ctrl+R | Reload |
| Ctrl+M (⇧⌘M on macOS) | Commit |
| Ctrl+Shift+O | Open in another program |
| Ctrl+comma, F1, F10 | Preferences, all shortcuts, menu |
| Ctrl+T, Ctrl+W, Ctrl+PageDown, Ctrl+PageUp | New tab, close tab, next tab, previous tab |
| Ctrl+=, Ctrl+-, Ctrl+0 | Text size |

Click an arrow between two panes to push that change. Hold Shift to delete it instead, or Ctrl to copy
it above the other side's lines.

## Not here yet

- **Windows.** Bloody Meld runs on macOS and Linux only.
- **From Meld:** dropping files on the window, and translations.

The [checklist](docs/parity.md) compares every feature with Meld's. The [design notes](docs/design.md)
explain the icon and interface choices, and the [plan](docs/plan.md) has what comes next.

On Linux, install `zenity` or `kdialog` to choose files in a dialog. Without them you can type or
paste paths.

## Licence

GPL version 2 or later, like Meld, whose design, colours and merge rules this program follows. See
[COPYING](COPYING).
