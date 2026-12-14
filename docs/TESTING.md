# Test Plan & Evidence — Arrow Puzzle

## Automated suite (ships with the project)

Run headless:

```
godot --headless --script res://scripts/tests/run_tests.gd
```

Exit code 0 = all pass. Coverage:

- **T1 Determinism** — the same level index regenerates byte-identical
  puzzles (levels 1, 55, 500, 7777, 123456, 3500000).
- **T2 Solvability sweep** — 20 sampled levels from *each* of the 10
  tiers (200 puzzles) re-validated independently: all solvable.
- **T3 Validator sanity** — every mid-tier puzzle has >0 arrows, >0 free
  arrows at start; chain depth reported per tier.
- **T4 Hint legality** — full playthroughs driven purely by HintEngine at
  6 difficulty points; the hint never suggests an illegal move and always
  completes the board.
- **T5 Tutorial** — all 7 hand-authored tutorial boards validated solvable
  (the suite previously caught a real mutual-block bug in a draft board;
  the board was fixed, not the test).
- **T6 Uniqueness** — 250 sampled levels, all distinct.

## Prototype evidence (development phase)

The generator + validator algorithms were prototyped and executed outside
the engine before the GDScript port: 334 sampled levels across all tiers,
100% solvable, 250/250 distinct, monotonically rising initial block
fraction (~0.20 → ~0.80), solver node counts well under 200 per level.

## Manual QA checklist (device)

- [ ] All screens open and navigate (splash → tutorial → menu → each sub-screen).
- [ ] Blocked tap shakes, sounds, counts toward the 3-mistakes rule.
- [ ] Hearts drain and regenerate; refill flow; defeat overlay.
- [ ] Hint highlights a legal arrow and charges coins.
- [ ] Undo restores the last removed arrow.
- [ ] Victory: stars match hints/mistakes, coins awarded, next-level flow.
- [ ] Kill app mid-level → relaunch → progress intact (autosave).
- [ ] Airplane mode: full game works offline.
- [ ] Language toggle ar/en live; RTL layout on Arabic.
- [ ] Small phone, large phone, tablet: board fits, buttons reachable.
