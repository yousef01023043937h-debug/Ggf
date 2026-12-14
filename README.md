# Arrow Puzzle: The Infinite Path

A minimal-premium arrow-escape puzzle game for Android, built with
Godot 4 + GDScript. 3,500,000 procedurally generated levels, every one
provably solvable. Arabic-first RTL UI with English option.

## Highlights

- **Always-solvable puzzles by construction** — reverse-placement
  generation with a proven acyclic dependency invariant
  (see `docs/ARCHITECTURE.md`).
- **Zero shipped level data or audio files** — levels generate on demand
  from seeds; sound is synthesized at startup.
- 10 difficulty worlds, hearts, coins, stars, hints (real solver output),
  undo, daily challenge, achievements, 7-step interactive tutorial,
  cinematic intro, autosave with atomic writes and backups.
- Headless test suite: `godot --headless --script res://scripts/tests/run_tests.gd`

## Build the APK

See `docs/EXPORT_APK.md`. Short version: open `project.godot` in Godot
4.3+, install Android export templates, export the included Android
preset.

## Documentation

- `docs/GDD.md` — game design
- `docs/ARCHITECTURE.md` — systems and algorithms
- `docs/TESTING.md` — test plan and evidence
- `docs/EXPORT_APK.md` — Android build
