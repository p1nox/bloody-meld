# Changes

## 0.0.1, the first release

An alpha: a rewrite of [Meld](https://meldmerge.org) in Blood, for macOS on Apple silicon and Linux.

- Compares two or three files, or folders, and shows what changed in Git, Mercurial, Bazaar, Subversion, CVS
  and Darcs. 62 of the 65 things on the [parity checklist](docs/parity.md) work.
- Merges, with `git mergetool`, and helps agents with conflicts: `bloody-meld conflicts`, `check`, and `agents`.
- `bloody-meld playground` makes a repository in the middle of a merge, to try it on.
- Asks before saving, copying or moving to the trash through a link that leads out of the folder, keeps the lists
  of recent comparisons and commit messages readable only by you, and takes terminal codes out of its errors.
- Installs with one command: `curl -fsSL https://raw.githubusercontent.com/p1nox/bloody-meld/main/install.sh | sh`.
