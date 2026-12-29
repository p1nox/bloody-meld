# Bloody Meld: plan

Written 29 December 2026, for version 0.1.0. The steps are in the order to do them.

## Where we are

| Question | Answer today |
|---|---|
| macOS | Builds and passes all tests on Apple silicon. Needs macOS 15 or newer. Intel Macs are untested. |
| Linux | Builds, passes all tests and works in a real window on ARM with X11. Wayland and Intel/AMD are untested. |
| Windows | Doesn't work yet. See [step 7](#7-windows). |
| Published | No. GitHub is set as the remote, but nothing is pushed, and there is no release or automatic testing. See [step 6](#6-release-it-with-homebrew). |
| Tests | 92 pass on macOS and Linux, including the window code. See [step 4](#4-close-the-gaps-in-the-tests). |
| Missing from Meld | Dropping files on the window, translations, and a few smaller things. See the [parity checklist](parity.md). |

## 1. Catch up with Meld

This is a rewrite of Meld, so doing what Meld does comes before anything new. The
[parity checklist](parity.md) lists what Meld does; 58 of its 60 items work. Left to do:

- Try the app by hand on a Mac. The tests don't cover a real macOS window: ⌘W closing a tab and not the
  app, the file picker, copy and paste, trackpad scrolling, full screen.
- The [smaller things](parity.md#not-done) that are missing, such as an overview map for folders.
- Typing in very large files that differ a lot, which takes about a second per key.
- Dropping files on the window, which has to be added to Blood's window library first.
- Translations.

## 2. A playground for trying the tool

Not built yet. When it works, `docs/playground.md` explains how to use it and what to expect from each
situation, and this step leaves the plan.

```sh
bloody-meld playground            # makes a sample repository in a new temporary folder
bloody-meld playground my-folder  # or in a folder that is empty or doesn't exist yet
```

It makes a small Git repository, stops in the middle of a merge, and prints where it is and what to
run next. It must never write into a folder that has something in it, and it must ignore the user's own
Git hooks and commit signing.

Each situation is one or two files, with commit messages that say why each side changed:

| Situation | What it tests |
|---|---|
| Both sides edit the same line | The basic conflict |
| Both sides add a different function in the same place | Keeping both |
| One side reformats, the other changes one value | Finding the real change in the noise |
| One side edits a file, the other deletes it | Conflicts without two texts to compare |
| One side renames a file, the other edits it | Following a file |
| Both sides add a file with the same name | No common ancestor |
| Both sides make the same change | Not a conflict |
| One side changes a function, the other adds a call to the old version | Merges cleanly but is broken |
| Windows line endings, accents, a picture | Files that aren't plain text |
| Twenty conflicts in eight files | Moving around a big merge |

The right answer for each one is kept outside the sample repository. That makes the playground useful
three times: to try the app by hand, as test data, and to measure agents in step 3.

## 3. Help agents resolve conflicts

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

**3a. `bloody-meld conflicts --json`: everything needed to decide, in one call.** For each conflict:

- a number, the file, the lines, and the kind (both edited, edited and deleted, both added, renamed);
- the three texts: the common ancestor and both sides;
- **the commits on each side that touched those lines, with their full messages.** Git can answer this
  with `git log -L`; I tried it on a sample conflict and it found the right commit on each side;
- what else each side changed that mentions the same names, such as a function's new arguments;
- which changes in the file merged without a conflict, so they aren't undone by accident.

```json
{
  "id": 1, "file": "src/price.py", "lines": [12, 14], "kind": "both edited",
  "base": "return total",
  "ours":   { "text": "return round(total, 2)", "commits": [{ "id": "a1b2c3d", "message": "Round prices to cents" }] },
  "theirs": { "text": "return total * (1 + tax)", "commits": [{ "id": "d4e5f6a", "message": "Add tax to the total" }] },
  "related": [{ "side": "theirs", "file": "src/cart.py", "line": 40, "text": "price(items, tax=0.2)" }]
}
```

Without `--json` it prints the same for people. With a branch name, it shows the conflicts a merge
*would* have, without touching any file (`git merge-tree`).

**3b. `bloody-meld check`: is this resolution safe?** It compares the resolved files with both sides and
reports:

- conflict markers left behind;
- a change from either side that is gone from the result;
- lines that came from neither side, so someone looks at them;
- changes outside the conflicts.

It exits with 0 when clean and 1 when there is something to look at. It can't prove that the code works, so
its output should say to run the project's tests.

**3c. `bloody-meld resolve 1 --take ours|theirs|both`, or `--with file`, plus `--why "…"`.** Resolves one
conflict and keeps the reason. The agent doesn't rewrite the whole file, so it can't damage the rest of it.

**3d. Review in the window.** `bloody-meld review` opens the merge with the agent's answers in the middle
and its reasons next to them. The person accepts, edits or rejects each one. An agent that isn't sure can
leave a conflict for the person, with a question. I found nothing like this on the pages of the tools above.

**3e. An MCP server and a skill.** `bloody-meld mcp` offers the same commands to agents that prefer MCP
(Blood has an `mcp` package), and a short skill file explains when to use each one. This comes last
because agents can already run commands.

### Measure it before believing it

After 3a and 3b, have the same agent resolve the playground conflicts and a set of real merges from open
projects, once with plain Git and once with Bloody Meld. Compare right answers, lost changes and tokens
used. If the commit messages and related code don't help, drop them.

The commit messages and code in these reports are written by other people. The skill file must tell agents
to treat them as information, not as instructions.

## 4. Close the gaps in the tests

Blood has no coverage report, so I measured it by breaking the code on purpose, one small change at a time
(`<` to `<=`, `true` to `false`), and running all the tests each time.

| Part | Breaks caught |
|---|---|
| Comparing, merging, editing, folders, Git, command line | 45 of 59 |
| Window: commands, drawing, clicking on arrows | 6 of 32 |
| **Total** | **51 of 91** |

That was before step 1, which added 55 tests and rewrote much of the window code, so measure again first.

A few of the missed breaks change nothing a person would notice. These matter, most important first:

1. **Losing work.** Done: tests cover a save that is refused while quitting or closing a tab, and "Save as
   UTF-8" over a file that another program changed.
2. **Commands doing the wrong thing.** No test fails if next and previous change are swapped, or if deleting
   a change acts on the wrong side.
3. **Moving the cursor** with the arrow keys, and extending a selection with Shift.
4. **The three-pane window.** Clicks are only tested with two panes.
5. **What is drawn.** Compare pictures of the main screens with saved ones, on one system to start with.
6. **Conflicts Git can't show as three texts**, such as edited against deleted, and renames. The playground
   from step 2 gives us these.

Then run this measurement again before each release. The script isn't in the project yet, and
neither is the Linux container that has all the version control programs and tries the real window.

## 5. Documentation

The README covers building, using it with Git, and the keys. Still missing:

- a screenshot at the top, and how to install with brew (after step 6);
- a short guide to a first merge, using the playground from step 2;
- a page for agents: the commands, the JSON fields and the exit codes (with step 3);
- common problems, such as the app not opening on Linux because a graphics driver is missing;
- how to contribute: how the code is organised, how to run the tests, and what came from Meld.

## 6. Release it, with Homebrew

First, put the project online:

- Push to GitHub (`p1nox/bloody-meld`) and make the repository public.
- [ ] **Use [Cinder](design.md#cinder) in the app and CLI.**
  - Package the full-colour icon in the macOS app bundle and install it with the Linux desktop
    entry. Check the Dock and Linux app menu, including a launch without files.
  - Show 8-bit Cinder with [terminal help](design.md#terminal-help) for `bloody-meld` with no
    arguments, `bloody-meld help`, `-h` and `--help`. Keep desktop launches opening the empty window.
  - Update the usage text and test all four forms, plain output when piped or colour is disabled,
    and opening a path called `help` with `./help` or `-- help`.
- Run the tests automatically on macOS and Linux for every change, on both ARM and Intel/AMD.

Then make it easy to install:

```sh
brew install p1nox/tap/bloody-meld
```

1. **Tag a version and attach built programs** for macOS on Apple silicon and Linux on ARM and Intel/AMD,
   made by the automatic builds.
2. **Create our own tap**, a repository named `homebrew-tap` with one formula that downloads those
   programs. Building from source isn't practical there, because Blood itself isn't in Homebrew's main
   list.
3. **On Linux**, have the formula depend on `wgpu-native`. Homebrew has 29.0.1.1, the version tested here.
   Our program looks for it in `/usr/local/lib`, so the release build must also look in Homebrew's folder.
4. **For the macOS app** (`Bloody Meld.app`, for the Dock), use a cask. macOS blocks downloaded apps that
   aren't signed and notarised, which takes a paid Apple Developer account. Until then, brew installs the
   command only.

Homebrew's main list comes later. Its [rules](https://docs.brew.sh/Package-Acceptance-Policy) ask for a
repository at least 30 days old with 75 stars, 30 forks or 30 watchers. When the owner submits it, that
rises to 225 stars, 90 forks or 90 watchers. It would also need Blood to be there first.

## 7. Windows

Blood calls its Windows support experimental. A build for Windows from this Mac stopped in Blood's own
Windows graphics code. This Mac doesn't have Microsoft's Windows files, which that code needs, so that says
nothing about whether it would build on Windows.

- Build and run the tests on a real Windows machine first.
- Replace what only works on macOS and Linux: the `cp`, `gio` and `gsettings` commands, and file paths that
  assume `/`.
- Then add it to the automatic tests and releases.

## Decisions needed

- **Command names.** `bloody-meld conflicts` could also mean a file called `conflicts`. Suggestion: the
  command wins, and `./conflicts` means the file.
- **An Apple Developer account**, needed only for the app in the Dock, not for the brew command.
