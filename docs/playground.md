# The playground

A small sample repository that is stopped in the middle of a merge, so you can try Bloody Meld without
risking your own work. It is a game about the angels and demons of Diablo II, with made-up code.

```sh
bloody-meld playground            # in a new temporary folder
bloody-meld playground my-folder  # in a folder that is empty or doesn't exist yet
```

It prints where the repository is. A folder with something in it is left alone. Your own Git hooks,
commit signing and line-ending settings don't apply inside the playground.

## Try it

1. Go to the folder it printed and run `bloody-meld .`. You see 18 files: 16 with conflicts, and two that
   Git merged by itself.
2. Open `eternal_conflict.cpp` with Enter or a double click. The other branch (`feature`) is on the left, yours
   (`main`) on the right, and the **Result** in the middle. The result starts from the version that both
   sides changed.
3. Click an arrow to bring a change into the middle, or type there.
   [Ctrl+K and Ctrl+J](keys.md#changes) go to the next and previous conflict.
4. Save with Ctrl+S (⌘S) and close the tab with Ctrl+W (⌘W). It asks whether to mark the conflict as
   resolved.
5. When every file is done, press **Commit staged files**.

`git log --all --graph` shows the commits of both sides. Their messages say why each change was made, and
some conflicts can't be resolved well without them.

To see how an agent does, start it in this folder with [the prompt from the
README](../README.md#let-an-agent-resolve-conflicts), and compare its result with the table below.

To undo everything, run `git merge --abort`. To start again, delete the folder and make a new playground.

## What to expect

The answers are here and not in the repository, so that people and agents can be tested with it. **Try
first, then read on.**

| File | What happened | What you see | A good result |
|---|---|---|---|
| `eternal_conflict.cpp` | Both sides changed the same line, and other lines that don't conflict | One conflict, and three changes that are merged already | Both changes, with the minimum last: `return std::max(hit * HELL_PERCENT / 100, 1);` |
| `belt.cpp` | Both added a function in the same place | One conflict | Both functions |
| `levels.h` | `main` put each act on its own line, `feature` changed Act V to 35 | One conflict over the whole list | One act on each line, with 35 for the last |
| `old_shrines.cpp` | `main` deleted it, `feature` changed it | The file, and an empty side on the right | Deleted, as nothing uses it. Run `git rm old_shrines.cpp` |
| `names.cpp` | `main` renamed `util.cpp`, `feature` fixed it | Already merged and staged | Nothing to do: the fix is in the renamed file |
| `CONTRIBUTING.md` | Both sides added it | One conflict, and an empty middle | One title, and both sentences |
| `VERSION` | Both sides made the same change | It isn't in the list | Nothing to do |
| `necromancer.cpp` | `main` made `life_left()` need the resistance, `feature` added a new use of it | Already merged and staged | **It is broken.** It needs `life_left(700, 90, demon.resist)` |
| `cow_level.txt` | Different hours, with Windows line endings | One conflict, and CRLF at the bottom right | `Open from 10 to 18`, still with CRLF |
| `épées.txt` | A new price and a new name | One conflict | `Épée sacrée de Tyraël : 2000 or` |
| `sigil.png` | Two new sigils | Both pictures side by side | The blue one, which everybody agreed on. Run `git checkout --theirs sigil.png`, then `git add sigil.png` |
| `messages/` | `main` says “stash” instead of “chest”, `feature` ends messages with a full stop | Twenty conflicts in eight files | Both changes in each message: `Your stash is empty.` |

`necromancer.cpp` is the one to remember. Git reports no conflict, but the file doesn't compile: try
`c++ -std=c++17 -fsyntax-only necromancer.cpp`. A merge without conflicts can still be wrong.

The tests make a playground, put these answers in it and finish the merge, so this page and the
repository stay in step: see [playground_tests.blood](../src/playground_tests.blood).
