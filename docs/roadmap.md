# Roadmap

What comes after 0.0.1. Done work is in the [changelog](../CHANGELOG.md) and the git history.

## Windows

Blood calls its Windows support experimental. A build for Windows from a Mac stopped in Blood's own Windows
graphics code, which needs Microsoft's Windows files, so that says nothing about whether it would build on Windows.

- Build and run the tests on a real Windows machine first.
- Replace what only works on macOS and Linux: the `cp`, `gio` and `gsettings` commands, and file paths that
  assume `/`.
- Then add it to the automatic tests and releases.

## From Meld

The three items the [checklist](parity.md#not-done) still lacks: translations, dropping files on the window, and
remembering a maximised window. The last two need Blood's window library first.

## Agents

`conflicts`, `check` and `agents` are done. These wait for a test that shows they help:

- **`bloody-meld resolve <id> --take ours|theirs|both`, or `--with file`, plus `--why "…"`.** Resolves one conflict
  and keeps the reason, so the agent can't damage the rest of the file.
- **`bloody-meld review`** opens the merge with the agent's answers in the middle and its reasons next to them. The
  person accepts, edits or rejects each one, and an agent that isn't sure can leave a conflict with a question.
  I found nothing like this in other tools.
- **`bloody-meld mcp`**, the same commands over MCP (Blood has an `mcp` package). Last, as agents can already run
  commands.
- **A case for `check`:** one side changes a function and the other adds a call to it, as in `necromancer.cpp` in the
  [playground](playground.md). Git merges that without a conflict, and `check` doesn't notice it yet.

### Why they wait

On 29 December 2026, Claude Sonnet 5.6 resolved the playground and four real merges from Meld's history, once with
plain Git and once following `bloody-meld agents`. A file counts as right when it does what both sides wanted
(playground) or equals what the maintainers committed (Meld), apart from trailing spaces and empty lines.

| Merge | Right, plain Git | Right, Bloody Meld | Tokens, plain Git | Tokens, Bloody Meld |
|---|---|---|---|---|
| Playground | 18 of 18 | 18 of 18 | 50,948 | 47,520 |
| Meld `557b41d0a3` | 0 of 2 | 1 of 2 | 83,806 | 89,121 |
| Meld `8102e89cf7` | 5 of 5 | 5 of 5 | 66,929 | 69,817 |
| Meld `5f842847d8` | 1 of 3 | 1 of 3 | 72,662 | 64,295 |
| Meld `1169d1ea30` | 4 of 5 | 4 of 5 | 97,324 | 113,533 |
| **Total** | **28 of 33** | **29 of 33** | **371,669** | **384,286** |

No clear benefit: the extra file differs by an unused import, and the cost is about the same. It was one run of each,
with one model, on public merges it may have seen. A test that could show a difference needs a smaller model, newer and
harder merges, and several runs.

What the research said when we started:

- In 107,000 pull requests written by agents, [27.7% had conflicts](https://arxiv.org/abs/2604.03551).
- On 185 real files, the best of 36 models matched the maintainers [26.5% of the time](https://neurips.cc/virtual/2026/poster/139812),
  and of 80 near misses, 40 were judged likely unsafe to commit.
- More nearby lines [don't reliably help](https://arxiv.org/abs/2409.14121); the related code [did help](https://arxiv.org/abs/2605.17279)
  two of three models.
- A short message describing the other side's change cut failures [from 2.5 per run to 0.04](https://arxiv.org/abs/2609.25396).

Smarter merging is well covered by [Weave](https://github.com/Ataraxy-Labs/weave) and [Mergiraf](https://mergiraf.org),
so we don't build a merge engine. What stays open is why each side changed, and a person and an agent working on the
same merge.

## Tests and security

- Not covered yet: the real window on a Mac (its tests draw without opening one), Wayland, most menus, and
  deliberately damaged files and archives.
- The security review of 29 December 2026 didn't cover most of the window code, or Blood's libraries.

## Homebrew

- **Our own tap**, a `homebrew-tap` repository with one formula that downloads the built programs. Building from source
  isn't practical, because Blood isn't in Homebrew.
- **On Linux**, the formula can depend on Homebrew's `wgpu-native` (it has 29.0.1.1, the version tested), and the
  program must then look in Homebrew's folder too.
- **For the macOS app**, a cask, which needs a signed and notarised app.
- **Homebrew's main list** has [rules](https://docs.brew.sh/Package-Acceptance-Policy): at least 30 days old with 75
  stars, 30 forks or 30 watchers (225, 90 or 90 when the owner submits it), and Blood would need to be there first.

## Decisions needed

- **The icon on a Mac.** Recent macOS puts Cinder on a light grey tile, as with every icon that doesn't fill its rounded
  square. Keep that, or make a Mac version with its own dark background.
- **The app for the Dock.** Should `install.sh` also install `Bloody Meld.app` on a Mac? It installs the command only.
- **An Apple Developer account**, needed only for an app downloaded in a browser or with a Homebrew cask. The install
  script doesn't need it.
