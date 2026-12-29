# Parity with Meld

What Meld does, taken from its source, and what Bloody Meld does today.
`[x]` works and is tested. `[ ]` is still to do. What is missing and what we do differently is explained at the end.

## Comparing files

- [x] Two and three panes, editing in place, undo and redo
- [x] Push, pull, copy above or below, and delete a change; next and previous change and conflict
- [x] Merge all changes that don't conflict
- [x] Overview maps, linked scrolling, changed characters marked inside a line
- [x] Go to line, change pane, save as, save all
- [x] Merge everything from only the left or only the right
- [x] Syntax highlighting
- [x] Line numbers, current line, spaces and tabs, and the overview map can be switched on and off
- [x] Line wrapping, by word or by letter
- [x] Tab width, and spaces instead of tabs
- [x] A font of your choice
- [x] Lock and unlock linked scrolling
- [x] Sync points
- [x] Text filters, with what they ignore shown dimmed
- [x] Search with regular expressions and whole words
- [x] Make a pane read-only
- [x] Swap the two sides
- [x] Copy the differences as a patch, or save them
- [x] Open in another program, open the folder, copy the full path
- [x] UTF-16 and other encodings, and reading a file again in another encoding
- [x] Notice when a file changes on disk
- [x] Say when files are identical, differ only in line endings, or are the same file
- [x] Offer to mark a Git conflict as resolved
- [x] Right-click menus
- [x] Picture comparison

## Comparing folders

- [x] Two and three folders, copying, trash, opening files, next and previous difference
- [x] Show or hide same, modified and new files
- [x] Name filters that can be switched one by one and edited
- [x] Ignore upper and lower case in names, and different ways to write accents
- [x] Compare by size and date only, with a chosen precision
- [x] Ignore symbolic links
- [x] Text filters apply to files in folders, and files that match only because of a filter say so
- [x] Choose the columns: size, date, permissions
- [x] Select several items at once
- [x] Mark two items and compare them
- [x] Expand and collapse everything in a folder
- [x] Find a name in the tree
- [x] Swap sides, copy paths, open in another program
- [x] Compare two archives as folders

## Version control

- [x] Git: what changed, compare, stage, unstage, revert, commit
- [x] A conflict opens with both sides around the merged file
- [x] Show unchanged, untracked and ignored files, as a flat list or a tree
- [x] Only one folder of a repository
- [x] Pull and push, and how many commits are waiting
- [x] Remove, delete from disk, mark as resolved
- [x] Select several files at once
- [x] Commit window with several lines, a margin, Git's prepared message, and earlier messages
- [x] The output of Git's commands
- [x] Choose which side is local, and the order of the panes in a conflict
- [x] Mercurial, Subversion, Bazaar, Darcs and CVS

## The app

- [x] Tabs, dark and light, text size, the same command line
- [x] Preferences, kept between runs, and the size of the window
- [x] Follow the system when it changes between light and dark
- [x] Recent comparisons
- [x] `--newtab` opens in the window that is already there
- [x] Open a saved `.meldcmp` comparison
- [x] A list of keyboard shortcuts, and About
- [x] File dialogs on Linux
- [ ] Drop files on the window
- [ ] Translations

## Not done

- **Drop files on the window.** Blood's window library has no support for it. Use the start screen,
  the "Open…" button above a pane, or the command line.
- **Translations.** The app is in English only. Meld has 52 translations, but they fit
  Meld's own sentences, so most would have to be written again.
- **Smaller things.** An overview map for folders; choosing the language for syntax colours; clearing the
  list of commands in version control; Escape to stop a folder scan; finding a name in the version
  control list; remembering a maximised window and which files (same, modified, new) are shown.
  In a low window, a long menu doesn't scroll along with the arrow keys.

## What we do differently

- **Git commits what is staged.** Meld commits the files you selected. With Git, Bloody Meld commits
  the staged files, as `git commit` does. The other version control programs commit the selected files.
- **The commit message is part of the version control tab**, not a separate window.
- **`--newtab` doesn't wait** until the tab is closed. Leave it out in `git difftool` and `git mergetool`.
- **Without arguments in a terminal it shows the help.** Meld opens an empty window; here that is
  `bloody-meld --newtab`. Opened from the desktop, both show the window.
- **`help` and `playground` are commands.** Write `./help` for a file with that name.
- **Pictures in a Git conflict** open side by side. To choose one, use `git checkout --ours` or `--theirs`.
- **Other defaults.** Line numbers, the current line and untracked files are shown from the start.
- **Some keys differ.** The list is under F1.
- **Quitting** asks about unsaved files, but not whether a saved merge is resolved. Closing its tab does.
- **Two open windows** share one settings file, and the last change wins.
- **Fonts must be fixed-width.** With any other font the usual one is used, and Preferences says so.
- **File dialogs on Linux** come from `zenity` or `kdialog`. Without them you type or paste the path.
- **Encodings** other than UTF-8, UTF-16 and Latin-1 are converted by the `iconv` program.
- **Archives** open with the `tar` and `unzip` programs, and are read-only.
- **Syntax colours** cover the languages Blood's highlighter knows, which is fewer than GtkSourceView.
- **Settings are our own.** They are in `~/.config/bloody-meld`; Meld's settings aren't imported.
