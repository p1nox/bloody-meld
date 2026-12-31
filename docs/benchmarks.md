# Benchmarks

How to measure Bloody Meld against Meld for Mac, so that the numbers we publish are fair and anyone can repeat
them. This is step 5a of the [plan](plan.md#5-release-it).

`make bench` does all of this: it packs the download for this Mac (`make dist`), builds the timer, makes the
test files, and writes the table to `build/bench/results.md`. Meld is expected in `/Applications/Meld.app`; another
place goes in `MELD=...`.

## What we measure

| What | How |
|---|---|
| **Opening time** | From starting the program until the finished comparison is on the screen |
| **Memory** | What the program and every process it started use, once the comparison is finished |
| **Size** | All the files in each app |
| **Correct merges** | In 2,000 random merges, whether our automatic merge gives the same result as `git merge-file`. Meld isn't part of this one |

## What we open

| Test | Size | What changed |
|---|---|---|
| Small | 1,000 lines | 5% of the lines |
| Rewrite | 20,000 lines | 40% of the lines |
| Large | 100,000 lines | 1% of the lines |
| Folders | 5,000 files on each side | 7% of the files: changed, removed or new |

A script makes the files, which look like Python source. It uses a fixed seed, so they are the same every time. A
third of the changed lines are edited, a third are removed, and a third get a new line after them.

## Rules

- **The programs people get.** Use the build that we publish, and the current version of Meld for Mac.
- **The same start.** Run the program inside each app directly, with the same files. Both use their default settings
  and a home folder of their own, empty when the benchmark starts, so your own settings and recent files don't count
  and don't change. The untimed first run fills its caches, such as the list of fonts, as it would for anyone.
- **Take turns.** Open each test once in both programs without timing it. Then do 5 timed rounds, and change which
  program goes first in each round.
- **Report the median**, with the fastest and the slowest run next to it.
- **Change nothing between runs**: the same Mac, screen and window size. If the windows open at different sizes,
  say so with the results.

## Before running it

1. Plug in the Mac and turn off Low Power Mode.
2. Close the other programs, and any window of Meld or Bloody Meld.
3. Allow screen recording for the program that you run it from, in System Settings → Privacy & Security.
4. Don't use the Mac until it is done. The windows open and close by themselves.

## How the timer works

It is one small program that treats both apps the same way:

1. It starts recording the screen, without the windows that are already open.
2. It notes the time and starts the app.
3. It waits until the picture has stopped changing for 3 seconds. A blinking cursor, which only goes back and forth,
   doesn't count. While something keeps moving, such as a progress spinner, it goes on waiting.
4. It also waits until the processes have used less than a tenth of one core over those 3 seconds. A program that
   computes without drawing, with a spinner that has stopped turning, isn't finished: Meld does that with large files.
5. The time of the last real change of the picture is the end.
6. It saves the last picture in `build/bench`. **Look at these pictures**: each one has to show a finished
   comparison, or its time means nothing.

Write the timer for this project. Code from a project under another licence may not fit ours, GPL 2 or later.

## Mistakes to avoid

- **Taking a quiet processor as the end.** It is easy to measure, but it doesn't say that anything is on the screen.
  The timer only uses it to know when to stop waiting.
- **Taking a still picture as the end.** A program that is busy can stop drawing for many seconds.
- **Counting only the first process.** Meld starts helper processes that do part of the work and use memory.
- **Counting shared memory twice.** Add up the physical footprint of the processes, not the `RSS` that `ps` shows.
- **Leaving processes behind.** Meld's helpers can go on running after Meld is stopped. Stop those that this run
  started, and no others.
- **Keeping a disturbed run.** If another program's window comes to the front, repeat that run. The timer notices,
  and the benchmark repeats it up to twice.
- **Accepting a run without a picture or a time.** Stop with an error, so a wrong number is never published.

## Publishing the results

- Say which Mac, how much memory, the versions of macOS and of both programs, the date, and the commit.
- Include every test, also where Meld is as good or better.
- Put the full table here and a short one in the README, with a link to this page.
- Measure again before each release that changes how files are read, compared or drawn.
- Don't compare these times with those from another computer.

## Results

Measured on 31 December 2026 on an Apple M2 Pro with 16 GB, macOS 27.3: bloody-meld 0.0.1 (commit cc4a7ad) and Meld for Mac 3.22.3+105. The median of 5 runs, with the fastest and the slowest in brackets.

| Test | Opening, Bloody Meld | Opening, Meld | Memory, Bloody Meld | Memory, Meld |
|---|---|---|---|---|
| Small | 0.49 s (0.18 s to 0.56 s) | 5.03 s (4.26 s to 5.29 s) | 65 MB | 105 MB |
| Rewrite | 0.48 s (0.41 s to 0.53 s) | 5.99 s (5.98 s to 6.12 s) | 73 MB | 136 MB |
| Large | 0.25 s (0.21 s to 0.50 s) | 24.80 s (21.09 s to 25.61 s) | 76 MB | 188 MB |
| Folders | 0.70 s (0.69 s to 0.80 s) | 4.60 s (4.52 s to 4.61 s) | 86 MB | 82 MB |

Size: Bloody Meld 5.1 MB, Meld 141 MB.

Merges: in 2,000 random merges, Git merged 1,325 cleanly, and Bloody Meld gave the same text in 1,325 of them. Git left a conflict in 675, and Bloody Meld left something to decide in 185 of them.

Every picture shows a finished comparison. Within each test, every run ended on the same picture. One warm-up run was
repeated because another window came to the front; no timed run was disturbed.

- **Where Meld does as well:** in the folder test it uses about as much memory, 82 MB against 86 MB.
- **The windows open at different sizes:** Bloody Meld at about 1,280 × 820 points, Meld at about 1,100 × 375,
  as measured in the pictures. Bloody Meld draws about three times as many lines.
- **Below about half a second,** the times of Bloody Meld vary more than they differ between tests. That's why the
  large file can look faster than the small one.
- **The merges that differ:** where Git leaves a conflict and Bloody Meld doesn't, the two sides changed neighbouring
  lines. Git calls that a conflict; Meld, and so Bloody Meld, takes both changes. Five of these were checked by hand.
