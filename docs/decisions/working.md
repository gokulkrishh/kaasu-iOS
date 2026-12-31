# Decisions: How the owner works

How the owner likes to work. Read at the start of every session. Part of `docs/decisions.md`, the index. Oldest first, add new ones at the end.

## Decisions and documents follow the Uplink iPhone app (owner, 29 Dec 2026)

"Remember to note down all the decisions. Follow get uplink iOS app repo for guidelines like how to store decisions, etc. documents." So: an index and one file per area, `AGENTS.md` for how the work goes, `progress.md` for where it stands, `design.md` for the look and the owner's corrections. The single table this file replaced is in git history, commit a245446.

Also taken from there: the project as text in `project.yml`, the folder layout, the style check, logic tests with no Simulator, and the Xcode Cloud set-up.

Not taken, because kaasu is smaller: Hugeicons (licensed per seat; SF Symbols are used), pull requests, worktrees and the Android port.

## Straight to main (owner, 29 Dec 2026)

"push to its default branch, with no pull request."

Changed the same day for work done in the Claude project: see "Pull requests from the Claude project" below.

## Development data (proposed, 29 Dec 2026)

Redacted samples and a test database. No AI tool touches live data.

## Pull requests from the Claude project (owner, 29 Dec 2026)

In the kaasu project on Claude, the owner asked for work that ends in a pull request they can merge. So a thread there works on its own branch and doesn't push to `main`.

## The app is not being built any further (owner, 31 Dec 2026)

"i am not building this app any further". The README says so.
