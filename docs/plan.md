# Bloody Meld: plan

Written 29 December 2026, for version 0.0.1, an alpha. The steps are in the order to do them.

## Progress

| Step | Status | What is left |
|---|---|---|
| [1. Catch up with Meld](#1-catch-up-with-meld) | Done | Three things, [for later](#8-later) |
| [2. Help agents resolve conflicts](#2-help-agents-resolve-conflicts) | Commands done and measured | Review in the window (2f). `resolve` (2e) and an MCP server (2g) wait for a harder test |
| [3. Close the gaps in the tests](#3-close-the-gaps-in-the-tests) | Done | Nothing. Run the script that breaks the code before each release |
| [4. Documentation](#4-documentation) | Done | How to install with the script, after step 5 |
| [5. Release it](#5-release-it) | Not started | Everything, starting with the [benchmarks](benchmarks.md) |
| [6. A website](#6-a-website) | Not started | Needs step 5 |
| [7. Windows](#7-windows) | Not started | A real Windows machine to try it on |

## Where we are

| Question | Answer today |
|---|---|
| macOS | Builds and passes all tests on Apple silicon. Needs macOS 15 or newer. Intel Macs are untested. |
| Linux | Builds, passes all tests and works in a real window on ARM with X11. On Intel/AMD it was only tried in an emulator, where it works too. Wayland is untested. |
| Windows | Doesn't work yet. See [step 7](#7-windows). |
| Published | No. The GitHub repository is public but empty, and there is no release or automatic testing. See [step 5](#5-release-it). |
| Tests | 197 pass on macOS and Linux, including the window code. On Linux, a real window is tested too. See [step 3](#3-close-the-gaps-in-the-tests). |
| Missing from Meld | Dropping files on the window, translations, and remembering a maximised window. See [step 8](#8-later). |

## 1. Catch up with Meld

This is a rewrite of Meld, so doing what Meld does comes before anything new. The
[parity checklist](parity.md) lists what Meld does; 62 of its 65 items work, and the
other three are [for later](#8-later). Done, and tried by hand on a Mac.

## 2. Help agents resolve conflicts

### What the research says

- **Conflicts are common.** In 107,000 pull requests written by agents, [27.7% had
  conflicts](https://arxiv.org/abs/2604.03551), with 11 conflicting regions each on average.
- **Agents are not good at this yet.** On 185 real files, the best of 36 models matched what the
  maintainers committed [26.5% of the time](https://neurips.cc/virtual/2026/poster/139812).
- **A tidier format is not enough.** In the same study, asking only for the conflicting blocks gave output
  closer to the right answer, but no more exact matches.
- **Wrong answers look right.** Of 80 outputs at least 99% similar to the right answer but not equal to
  it, 40 were judged likely unsafe to commit.
- **Relevant context beats more context.** Adding more of the nearby lines [doesn't reliably
  help](https://arxiv.org/abs/2409.14121). Adding the related code [did help](https://arxiv.org/abs/2605.17279)
  two of the three models tried, and hurt the smallest.
- **Knowing what the other side did matters most.** A message of about 130 tokens describing the other
  change cut failures [from 2.5 per run to 0.04](https://arxiv.org/abs/2609.25396) in a controlled test. The
  message was always complete and correct, so expect less in practice.

### What already exists

| Tool | What it does |
|---|---|
| [Weave](https://github.com/Ataraxy-Labs/weave) | Merges by function instead of by line. Explains conflicts, checks the result, and has JSON output and an MCP server. |
| [Mergiraf](https://mergiraf.org) | Merges by code structure. |
| [mergelock](https://github.com/sadayamuthu/mergelock) | Finds branches that merge cleanly but break each other. |
| [gfix](https://www.gfix.space) | Resolves conflicts with AI and records every decision. Closed source. |

Smarter merging is well covered, so we shouldn't build another merge engine. Git can already use Weave
or Mergiraf first, and Bloody Meld can take what is left. Two things stand out as open: **why each side
changed**, and **a person and an agent working on the same merge**. A visual tool is the right place for
the second.

### What to build, in order

These are commands, like `help` and `playground` today: the command wins, and `./conflicts` means a file
with that name.

**2a. `bloody-meld conflicts --json`: everything needed to decide, in one call.** Done. For each conflict:

- an id that stays the same while others are resolved, the file, the lines, and the kind (both edited, edited and deleted, both added, renamed);
- the three texts: the common ancestor and both sides;
- **the commits on each side that touched those lines, with their full messages.** Git can answer this
  with `git log -L`;
- what else each side changed that mentions the same names, such as a function's new arguments;
- which changes in the file merged without a conflict, so they aren't undone by accident.

```json
{
  "id": "src/price.py#1", "file": "src/price.py", "lines": [12, 18], "kind": "both edited",
  "base": "return total",
  "ours":   { "text": "return round(total, 2)", "commits": [{ "id": "a1b2c3d", "message": "Round prices to cents" }] },
  "theirs": { "text": "return total * (1 + tax)", "commits": [{ "id": "d4e5f6a", "message": "Add tax to the total" }] },
  "related": [{ "side": "theirs", "file": "src/cart.py", "line": 40, "text": "price(items, tax=0.2)" }]
}
```

When the last marker is removed, the path moves to `pending` until staged. The `resolved` count
tracks the original conflicts throughout. Without `--json` it prints a summary. With a branch name, it shows the conflicts a merge
*would* have, without touching any file (`git merge-tree`).

**2b. `bloody-meld check`: is this resolution safe?** Done. It compares the resolved files with both sides.
It reports conflict markers, missing changes, new lines, edits outside conflicts and file mode changes.
During a merge it also flags tracked files that differ from the staged result.

It exits with 0 when it finds no issues, 1 when something needs review and 2 when it can't check.
It reminds you to run the project's tests.

It ran on all 151 merges in Meld's own history. It had nothing to say about the ones Git did by itself, and
found something to look at in 13 of the 16 with conflicts. In 500 random merges it named every line that
was dropped from one side.

**2c. Teach agents to use it.** Done. `bloody-meld agents` prints the instructions, so they always fit the
installed version. `bloody-meld agents --skill` prints a small skill file that only points there. The
[README](../README.md#agentic-usage) has a prompt for each. Tools such as
[agent-browser](https://github.com/vercel-labs/agent-browser) do it the same way. We don't publish it in a
directory of skills: that would be a second copy to keep up to date.

**2d. Measure it.** Done, on a small scale: [no clear benefit](#what-we-measured) for the agent we tried. So
2e and 2g wait until a harder test shows a benefit. 2f is for people, and this didn't test it.

**2e. `bloody-meld resolve <id> --take ours|theirs|both`, or `--with file`, plus `--why "…"`.** Resolves one
conflict and keeps the reason. The agent doesn't rewrite the whole file, so it can't damage the rest of it.

**2f. Review in the window.** `bloody-meld review` opens the merge with the agent's answers in the middle
and its reasons next to them. The person accepts, edits or rejects each one. An agent that isn't sure can
leave a conflict for the person, with a question. I found nothing like this on the pages of the tools above.

**2g. An MCP server.** `bloody-meld mcp` offers the same commands to agents that prefer MCP (Blood has an
`mcp` package). This comes last because agents can already run commands.

**An idea for `check`:** one side changes a function and the other adds a call to it, as in `necromancer.cpp`
in the playground. Git merges that without a conflict, and `check` doesn't notice it yet.

### What we measured

On 29 December 2026, Claude Sonnet 5.6 resolved the [playground](playground.md) and four real merges from
Meld's history, once with plain Git and once following `bloody-meld agents`. A file counts as right in the
playground when it does what both sides wanted, and in Meld when it equals what the maintainers committed,
apart from spaces at the ends of lines and empty lines.

| Merge | Files right, plain Git | Files right, Bloody Meld | Tokens, plain Git | Tokens, Bloody Meld |
|---|---|---|---|---|
| Playground | 18 of 18 | 18 of 18 | 50,948 | 47,520 |
| Meld `557b41d0a3` | 0 of 2 | 1 of 2 | 83,806 | 89,121 |
| Meld `8102e89cf7` | 5 of 5 | 5 of 5 | 66,929 | 69,817 |
| Meld `5f842847d8` | 1 of 3 | 1 of 3 | 72,662 | 64,295 |
| Meld `1169d1ea30` | 4 of 5 | 4 of 5 | 97,324 | 113,533 |
| **Total** | **28 of 33** | **29 of 33** | **371,669** | **384,286** |

- **The answers are as good either way.** The one extra file differs by an unused import. Where an answer isn't
  the maintainers', it is 1 to 5 lines away.
- **The cost is about the same:** 3% more tokens, and 258 seconds instead of 227.
- **`check` reports too much.** It listed four lost changes in `8102e89cf7`, where the conflicted files equal the
  maintainers'. Two of them had only moved to another indentation, and it no longer calls those lost.

The playground was a small shop in Python then, with the same kinds of conflicts. This is one run of each, with one model. Meld is public, so the model may have seen these merges before. A test
that could show a difference needs a smaller model, or newer and harder merges, and several runs of each.

The commit messages and code in these reports are written by other people. The instructions tell agents
to treat them as information, not as instructions.

## 3. Close the gaps in the tests

Blood has no coverage report, so [a script](../tests/breaks.py) breaks copies of the code in small ways
(`<` to `<=`, `true` to `false`) and lists the breaks that no test notices:

```sh
python3 tests/breaks.py --seed 2
```

Use another seed each time, look at what it lists, and run it before each release. On a Mac, the broken copies
can't write to your home folder. On Linux, run it in a container.

| When | Tests | Breaks caught |
|---|---|---|
| First version | 37 | 51 of 91 |
| 29 December 2026, before adding tests for what was missed | 121 | 55 of 114 |
| Later that day, with other breaks | 128 | 59 of 94 |
| After the security review, only in `conflicts`, `dirdiff` and `commands` | 138 | 28 of 46 |

The samples differ, so compare them loosely. Many of the missed breaks change nothing a person would notice.
In the last one, `commands` had only 2 of 14 caught: mostly which menu items are grey, and some keys. The two in `dirdiff`
that mattered have tests now.

Done:

- **Losing work:** saving while quitting, saving over a file that changed, and what is moved to the trash or replaced.
- **Commands:** each one for a change, from both sides, with its real keys. Undo, finding and replacing too.
- **Moving the cursor** and selecting with the keys, and clicking the arrows between three panes.
- **What the window says.** Tests read the whole window as text: lists, menus and preferences. That needs no saved
  pictures and works the same on both systems.
- **Conflicts Git can't show as three texts**, such as edited against deleted, renames, links and submodules.
- **Links that lead out of a folder**, and names that Git takes for patterns, such as `[id].tsx`.
- **Colours and marks:** each kind of change, the words that differ, the current line, the selection, and what was found.
- **The program itself.** `make check` also runs the commands that work without a window.
- **A real window, on Linux.** `make check-linux` builds the project in a container and uses it with real keys: the
  clipboard, files that change on disk, the system's dark setting, the dialog for files, resolving, committing and
  pushing with Git, and `git mergetool`.

Regression tests added after the 30 December review cover the following cases.

- Reloading an output created, changed or deleted before the first save.
- Changes while confirming an overwrite or exporting a patch.
- Changes to the contents or executable bit of a saved Git resolution, including reading it again
  with a different encoding.
- Saving manual edits after an automatic merge cannot read an input, and warning about
  unresolved markers even after replacing a side with a binary file.
- Preserving the final newline in automatic merges and flagging changes to blank lines, line
  endings, byte-order marks and the final newline in staged files.
- Reading the current Git index for commits and conflict reports, including submodule
  revisions hidden by Git's display settings.
- Checking blank lines on either side of a conflict with the two sides kept in either order.
- Detecting leftover dividers even when the merge changes Git's marker size. Checking the
  entire selection before staging and protecting resolutions staged in another program.
- Tracking partial markers alongside complete Git conflicts and keeping conflict IDs and counts
  consistent while a file awaits staging.
- Reopening an automatic merge with its output path, protecting a result saved over the ancestor,
  confirming before replacing a separate result and reading older comparison histories.

The real window on a Mac, Wayland, most menus and deliberately damaged files and archives also need
coverage. The macOS tests currently draw without opening a window.

## 4. Documentation

Done:

- the [README](../README.md): a picture of a merge, the features, using it by hand and with an agent, and building;
- the [keys and shortcuts](keys.md);
- the [playground guide](playground.md), which walks through a first merge;
- [common problems](problems.md), with the messages that the program really prints;
- [how to contribute](../CONTRIBUTING.md): the tests, how the code is arranged, and what came from Meld.

Still missing: how to install with the script, after step 5.

## 5. Release it

**5a. Measure it against Meld.** Compare opening time, memory and size with Meld for Mac. The
[benchmark guide](benchmarks.md) says how to do it fairly.

- Write `make bench`: the test files, the timer and the table of results.
- Run it, look at the pictures it saves, and put the results in the guide and the README.
- Measure the published build again before announcing it, if anything changed since.

**5b. Finish the security review** of 29 December 2026. It didn't cover most of the window code, or Blood's libraries.
What it found in copying files and in opening them on a Mac is fixed. Still to do:

- Say so when saving a file, or moving it to the trash, goes through a link that leads out of the folder. Copying does.
- Keep the lists of recent comparisons and commit messages readable only by the user.
- Take control characters out of error messages in the terminal, as `conflicts` and `check` do for what they print.
- Check the Blood installer in `tests/linux/Dockerfile` against a checksum, as is done for wgpu-native.

**5c. Put the project online.**

- Push to GitHub (`p1nox/bloody-meld`). The repository is public already, but empty.
- Run the tests automatically on macOS and Linux for every change, on both ARM and Intel/AMD. On Linux that is
  `make check-linux`. Show the result as a badge in the README.
- Give the repository a description, topics, and a preview image for shared links.
- Add a changelog, a form for reporting bugs, and a security page that says how to report a problem privately.
- Add a short animation of a conflict being resolved to the README.

**5d. Publish the builds.** Tag a version, and have the automatic builds attach one download each for macOS on
Apple silicon, Linux on ARM and Linux on Intel/AMD, with a file of checksums.

- Put `COPYING` and `packaging/licenses` in each download, and link to the source of that version next to it: the
  GPL asks for both.
- Put `wgpu-native` and its licence in the Linux downloads, because few people have it. Our program looks for it in
  `/usr/local/lib`, so the release build must also look next to itself.
- Build the Linux downloads on the oldest system we want to support. A program built with a newer glibc doesn't
  start on an older one.

**5e. Install with one command**, as [Ollama](https://ollama.com/download) does:

```sh
curl -fsSL https://raw.githubusercontent.com/p1nox/bloody-meld/main/install.sh | sh
```

- `install.sh` picks the download for the system, verifies its checksum, and installs to `~/.local/bin` without
  `sudo`, with `bmeld` as the shorter name. Running it again updates.
- It stops with a clear message on a system we don't support, and says so when `~/.local/bin` isn't in `PATH` or,
  on Linux, when there is no Vulkan driver.
- Its code is in a function that is called on the last line, so half a download does nothing.
- It uses GitHub's link to the latest release, which skips anything marked as a pre-release. Don't mark 0.0.1 as one.
- On a Mac it installs the command only at first. macOS doesn't block it, because `curl` doesn't mark files as
  downloaded, as browsers do.
- Test it on a clean Mac and in clean Linux containers. Then put it in the README.

## 6. A website

A small site on GitHub Pages, kept in this repository, for people who haven't heard of Bloody Meld.

- One page: what it does, a screenshot of a merge, how to install it with the script, and links to the
  documentation. It follows the [design notes](design.md), with Cinder as the icon.
- Keep it in a `site/` folder, apart from `docs/`, and have GitHub publish it on every change to `main`.
- It would be at `p1nox.github.io/bloody-meld`. This needs step 5 first: the page needs an
  install command that works.

## 7. Windows

Blood calls its Windows support experimental. A build for Windows from this Mac stopped in Blood's own
Windows graphics code. This Mac doesn't have Microsoft's Windows files, which that code needs, so that says
nothing about whether it would build on Windows.

- Build and run the tests on a real Windows machine first.
- Replace what only works on macOS and Linux: the `cp`, `gio` and `gsettings` commands, and file paths that
  assume `/`.
- Then add it to the automatic tests and releases.

## 8. Later

None of this holds up the steps above. The last three things Meld does that we don't:

- **Translations.** The app is in English only. Meld's 52 translations fit its own sentences, so most would have
  to be written again.
- **Dropping files on the window.** Blood's window library has to support it first.
- **Remembering a maximised window.** Blood has to say whether the window is maximised first.

Installing with Homebrew also comes later, with the downloads from step 5:

- **Our own tap**, a repository named `homebrew-tap` with one formula that downloads the built programs. Building from
  source isn't practical there, because Blood itself isn't in Homebrew's main list.
- **On Linux**, the formula can depend on Homebrew's `wgpu-native`. It has 29.0.1.1, the version tested here. The
  program must then look in Homebrew's folder too.
- **For the macOS app**, a cask. That needs a signed and notarised app.
- **Homebrew's main list** has [rules](https://docs.brew.sh/Package-Acceptance-Policy): a repository at least 30 days
  old with 75 stars, 30 forks or 30 watchers. When the owner submits it, that rises to 225 stars, 90 forks or 90
  watchers. It would also need Blood to be there first.

## Decisions needed

- **The icon on a Mac.** Recent versions of macOS put Cinder on a light grey tile, as they do with every icon
  that doesn't fill their rounded square. Keep that, or make a Mac version with its own dark background.
- **The app for the Dock.** Should `install.sh` also install `Bloody Meld.app` on a Mac? The plan is the command only at first.
- **An Apple Developer account**, needed only for an app that people download in a browser or with a Homebrew cask.
  macOS blocks those unless they are signed and notarised. The install script doesn't need it.
