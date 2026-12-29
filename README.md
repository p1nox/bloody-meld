# Bloody Meld

A visual diff and merge tool for macOS and Linux. It is a rewrite of
[Meld](https://gitlab.gnome.org/GNOME/meld) in [Blood](https://github.com/anomalyco/blood):
one native program, with no Python or GTK to install.

- Compare two or three files side by side, edit them in place, and push changes across with a click.
- Merge three ways. Changes that don't conflict merge by themselves; conflicts wait for you.
- Compare two or three folders, and copy files between them.
- See what changed in a Git working copy; stage, commit and revert.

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
| Alt+Delete | Delete the change; in folders, move to the trash |
| Alt+PageDown, Alt+PageUp | Next, previous pane |
| Ctrl+S, Ctrl+Shift+S, Ctrl+Shift+L | Save, save as, save all |
| Ctrl+Z, Ctrl+Shift+Z | Undo, redo |
| Ctrl+F, Ctrl+G, Ctrl+Shift+G | Find, next match, previous match |
| Ctrl+I | Go to line |
| Ctrl+R | Reload |
| Ctrl+T, Ctrl+W, Ctrl+PageDown, Ctrl+PageUp | New tab, close tab, next tab, previous tab |
| Ctrl+=, Ctrl+-, Ctrl+0 | Text size |

Click an arrow between two panes to push that change. Hold Shift to delete it instead, or Ctrl to copy
it above the other side's lines.

## Not here yet

These are in Meld but not in Bloody Meld: version control other than Git, Git push and pull, syntax
highlighting, picture comparison, custom text and file filters, regular expressions in search, manual
sync points, saved comparisons, UTF-16 files, saved preferences and translations.

On Linux, type or paste paths into the start screen: the window library has file dialogs on macOS only.

## Licence

GPL version 2 or later, like Meld, whose design, colours and merge rules this program follows. See
[COPYING](COPYING).
