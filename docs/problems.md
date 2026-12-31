# Common problems

If yours isn't here, [open an issue](https://github.com/p1nox/bloody-meld/issues) with what
`bloody-meld --version` says, your system, and what the terminal prints.

## Starting it

**`command not found: bloody-meld`.** `make install` puts it in `~/.local/bin`, and your shell doesn't look
there. Add this to `~/.zshrc` or `~/.bashrc` and open a new terminal:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

**It prints the help instead of opening a window.** That is what it does in a terminal without any files. For an
empty window, run `bloody-meld --newtab`.

## On Linux

When a window can't open, the program prints several lines. **The first one is the reason**; the ones after it
can point the wrong way.

| The first line | What to do |
|---|---|
| `error while loading shared libraries: libwgpu_native.so` | Install [wgpu-native](../README.md#build), then run `sudo ldconfig`. |
| `ui wgpu: no Vulkan graphics adapter` | Install a Vulkan driver. On Debian and Ubuntu that is `mesa-vulkan-drivers`, which also works without a graphics card. |
| `ui linux: no Wayland (WAYLAND_DISPLAY) or X11 (DISPLAY) display` | There is no screen to open a window on, as in a plain SSH session. The commands that only print, such as `bloody-meld conflicts`, work there. |
| `ui text: Fontconfig found no sans-serif face` | Install a font, such as `fonts-dejavu`. |

**The build says `unable to find library -lwgpu_native`.** wgpu-native is missing here too.

**“Install zenity or kdialog to choose files”.** Install one of them, or type or paste the path.

## With Git

**`git difftool` or `git mergetool` goes on before you are done.** Take `--newtab` out of its command. With it, the
files go to a window that is already open, and the command doesn't wait.

**`git mergetool` asks “Was the merge successful?”.** Check the output file before answering. Save the
middle pane with Ctrl+S (⌘S) before closing the window.

**Stage or Mark as resolved reports leftover markers.** Look for a divider such as `=======` on
its own line. Its width can vary by file. Underlines already in either input can stay. If you added
a new underline that looks like a divider, review it before staging the file directly with Git.
If another tool staged the resolution, refresh the comparison before staging further edits.

**The file looks finished but Git still lists it as unmerged.** After you remove the last marker,
`bloody-meld conflicts --json` lists the path in `pending`. Review it, then use `git add -- path` to keep
it or `git rm -- path` to accept a deletion.

**The report still shows markers after you removed them.** Once a file is staged, both reports check
the staged copy. Use `git diff -- path` to see your unstaged edits and `git diff --cached -- path` to see
what Git would commit. Stage the corrected file and run `bloody-meld check` again.

**The window says the saved merge changed.** Another program may have edited the file or changed its
permissions. Check the contents and executable bit before staging it. “Read again as…” changes how you
view the file. It cannot approve a different version for staging or clear markers in the saved file.

**“This needs Git 2.40 or newer”.** `bloody-meld conflicts` and `bloody-meld check` do. The window works with
older versions.

**A push or pull fails at once instead of asking for a password.** The window has no place to type one. Use an SSH key or
Git's credential helper, or run the command in a terminal.

## In the window

**A pane is read-only from the start, or saving asks for another name.** You may not write that file. Save it under another
name, or change its permissions (`chmod u+w file`) and reload it. A lock you set yourself stays on after reloading.

**“Couldn't save …” even though the file is writable.** Saving needs space and permission to create a copy in
the same folder. For a file with one name, Bloody Meld writes and syncs the copy before replacing the original.

**A file has several hard links.** Saving updates the shared file in place so all its names still work. A crash
can interrupt that write. Look for the complete new text in a folder whose name starts with
`bloody-meld-recovery` beside the file. If the write fails, the error message gives the path to the copy.

**A recent merge opens without merging again.** Before repeating an in-place merge, Bloody Meld
checks the middle file against the original ancestor. If it has changed, or the history entry predates
this check, the window shows the current middle file. To merge again, open the original inputs
with `--auto-merge`. Use `--output` to keep the ancestor for future merges.

**“Replace the previous result?”** Reopening a recent merge with a separate output starts from the original inputs.
To inspect the previous result, cancel and choose Reload. To keep both versions, cancel and save
the new merge under a different name.

**The output file changed before the first save.** With `--output`, Reload shows the new contents
when another program creates or changes the result. Reload discards unsaved edits, so use Save As
first if you want to keep them. If the destination changes again while you decide whether to overwrite
it, Bloody Meld asks again.

**An automatic merge failed to read one of the files.** Check that all three inputs are readable text
files. Bloody Meld leaves the middle pane alone. You can save manual edits to that pane, including
under a fresh name with Save As.

**The merge has lines starting with `(??)`.** Automatic merging marks places where the two sides disagree.
Resolve those lines before saving. After saving to `--output`, Reload reads that result. To merge again from
the original ancestor, reopen the three input files.

**“There is no font called …” in Preferences.** Use the name of the family, as other programs show it. Only fonts where
every letter is as wide as the others work.

**“Copy to another folder?” when copying between folders.** The folder you copy to has a link that leads out of it, and the
copy would follow it. The question says where it would write. If you didn't expect that, cancel.

**On a Mac, “Open in another program” shows a PDF or a web page as text.** Without a program in Preferences, everything
but pictures goes to the text editor, because the Mac would run a script instead of showing it. Use “Open the folder” and
open the file from the Finder.

**A file named `check`, `conflicts`, `agents`, `playground` or `help` doesn't open.** Those are commands. Write
`./check` for the file.
