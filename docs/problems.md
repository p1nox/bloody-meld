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

**`git mergetool` asks “Was the merge successful?”.** The result wasn't saved. Save it with Ctrl+S (⌘S) before
closing the window.

**“This needs Git 2.40 or newer”.** `bloody-meld conflicts` and `bloody-meld check` do. The window works with
older versions.

**A push or pull fails at once instead of asking for a password.** The window has no place to type one. Use an SSH key or
Git's credential helper, or run the command in a terminal.

## In the window

**“There is no font called …” in Preferences.** Use the name of the family, as other programs show it. Only fonts where
every letter is as wide as the others work.

**“Copy to another folder?” when copying between folders.** The folder you copy to has a link that leads out of it, and the
copy would follow it. The question says where it would write. If you didn't expect that, cancel.

**On a Mac, “Open in another program” shows a PDF or a web page as text.** Without a program in Preferences, everything
but pictures goes to the text editor, because the Mac would run a script instead of showing it. Use “Open the folder” and
open the file from the Finder.

**A file named `check`, `conflicts`, `agents`, `playground` or `help` doesn't open.** Those are commands. Write
`./check` for the file.
