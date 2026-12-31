# Bloody Meld: plan

Written 29 December 2026, for version 0.0.1, an alpha. The steps are in the order to do them.

## Progress

| Step | Status | What is left |
|---|---|---|
| [1. Catch up with Meld](#1-catch-up-with-meld) | Done | Three things, [for later](#8-later) |
| [2. Help agents resolve conflicts](#2-help-agents-resolve-conflicts) | Commands done and measured | Review in the window (2f). `resolve` (2e) and an MCP server (2g) wait for a harder test |
| [3. Close the gaps in the tests](#3-close-the-gaps-in-the-tests) | Done | Nothing. Run the script that breaks the code before each release |
| [4. Documentation](#4-documentation) | Done | Nothing |
| [5. Release it](#5-release-it) | Done | Nothing. Run the benchmark again before announcing it |
| [6. A website](#6-a-website) | Done | Turning on GitHub Pages, which needs the owner |
| [7. Windows](#7-windows) | Not started | A real Windows machine to try it on |

## Where we are

| Question | Answer today |
|---|---|
| macOS | Builds and passes all tests on Apple silicon. Needs macOS 15 or newer. Intel Macs are untested. |
| Linux | Builds, passes all tests and works in a real window with X11, on ARM and Intel/AMD, on GitHub's machines. The downloads start on Ubuntu 22.04, Debian 12 and newer. Wayland is untested. |
| Windows | Doesn't work yet. See [step 7](#7-windows). |
| Published | [0.0.1](https://github.com/p1nox/bloody-meld/releases/tag/v0.0.1), on 31 December 2026, for macOS on Apple silicon and Linux on ARM and Intel/AMD. It installs with [one command](../README.md#install), and the tests run on GitHub for every change. |
| Tests | 202 pass on macOS and Linux, including the window code. On Linux, a real window is tested too. See [step 3](#3-close-the-gaps-in-the-tests). |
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

With step 5 came [how to install it](../README.md#install) with one command, and [how to release](../CONTRIBUTING.md#releasing).

## 5. Release it

**5a. Measure it against Meld.** Done: `make bench` packs the download, times both programs with a timer written
for this project, and writes the table. The results of 31 December 2026 are in the [guide](benchmarks.md#results)
and the [README](../README.md#benchmarks). Measure the published build again before announcing it, if anything
changed since.

On the way, the timer learnt two things: Meld can stop drawing for many seconds while it computes, so a still
picture isn't the end until the processes are idle too, and a fresh home folder on every run makes Meld rebuild its
font cache each time, so each program keeps one for the whole benchmark.

**5b. Finish the security review** of 29 December 2026. Done:

- Saving a file opened from a folder comparison, and moving to the trash from a folder or a version control tab,
  ask first when a link leads out of the folder, and say where it goes. Copying already did.
- The lists of recent comparisons and commit messages are readable only by the user.
- Errors in the terminal go through the same filter as `conflicts` and `check`, so they can't carry terminal codes.
- `packaging/blood.sh` installs Blood with a checksum for the installer and for the toolchain. The Linux tests, the
  automatic tests and the release builds all use it.

The review still didn't cover most of the window code, or Blood's libraries.

**5c. Put the project online.**

- Done: the tests run on every change, on macOS with Apple silicon and on Linux on ARM and Intel/AMD, with a badge
  in the README. Blood has no build for Intel Macs, so those aren't tested.
- Done: a [changelog](../CHANGELOG.md), a form for reporting bugs, and a [security page](../SECURITY.md).
- Done: the README shows a conflict being resolved, recorded in the Linux container with `make animation`.
- Done: a description, topics, a preview image for shared links
  (`docs/images/social-preview.png`), and private vulnerability reporting, which the security page points to.

**5d. Publish the builds.** Done: pushing a tag such as `v0.0.1` runs the [release
workflow](../.github/workflows/release.yml). It tests again, builds a download for macOS on Apple silicon, Linux on ARM
and Linux on Intel/AMD with `make dist`, and publishes them with `SHA256SUMS.txt`, not as a pre-release.

- Each download has `COPYING`, the licences, and `SOURCE.txt` with a link to the source of that version.
- The Linux downloads have `libwgpu_native.so` and its licence, and the program looks next to itself first.
- They are built on Ubuntu 22.04, with glibc 2.35, so they start on Ubuntu 22.04, Debian 12 and newer systems.
  Built on Debian 13 they needed glibc 2.38.

**5e. Install with one command.** Done: [install.sh](../install.sh) and the [README](../README.md#install).

- It picks the download, checks its checksum, and installs to `~/.local/bin` as `bloody-meld` and `bmeld`, without
  `sudo`. Running it again updates.
- It stops with a clear message on an Intel Mac, a system other than macOS and Linux, Linux without glibc 2.35, and
  a download that doesn't match its checksum. It says when `~/.local/bin` isn't in `PATH`, and when Linux has no
  Vulkan driver.
- `tests/linux/install-test.sh` tries it in a clean container; the release workflow runs it on Ubuntu 22.04. It was
  tried on Ubuntu 22.04 and 24.04 and Debian 12 on ARM, and on this Mac.

## 6. A website

Done: one page in [site/](../site/index.html) for people who haven't heard of Bloody Meld, at
`p1nox.github.io/bloody-meld`. It has what it does, the install command, the animation, a screenshot in the
visitor's theme, the benchmark, and links to the documentation.

- It is plain HTML and CSS, with no build step: `make site` puts it together with its pictures in `build/site`, and
  [a workflow](../.github/workflows/site.yml) publishes that on every change to `main`.
- It follows the [design notes](design.md): Cinder as the icon, blue links and buttons because red means a conflict,
  the colours of changes with words that say what each means, both themes, and a still picture for visitors who ask
  for less motion.
- Left, for the owner: in the repository's settings, under Pages, set the source to "GitHub Actions". Then link
  to the site from the README and the repository's About box.
- When the benchmark is measured again, change its numbers on the page too.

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
- **The app for the Dock.** Should `install.sh` also install `Bloody Meld.app` on a Mac? It installs the command only, for now.
- **An Apple Developer account**, needed only for an app that people download in a browser or with a Homebrew cask.
  macOS blocks those unless they are signed and notarised. The install script doesn't need it.
