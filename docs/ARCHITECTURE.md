# Architecture — Arrow Puzzle: The Infinite Path

## Layering

```
Autoloads (singletons)          Screens (Control, UI only)
----------------------          --------------------------
Save (save_manager.gd)    <---  main.gd (router)
Game (game_manager.gd)          splash / main_menu / level_select
Sound (audio_manager.gd)        gameplay / settings / stats / ...

Core logic (pure, testable)     Rendering
---------------------------     --------------------------
level_generator.gd              board_view.gd (BoardView)
puzzle_validator.gd             arrow_view.gd (ArrowView)
puzzle_state.gd                 ui_kit.gd, icons.gd, ambient_arrows.gd
hint_engine.gd
difficulty_director.gd
tutorial_director.gd
```

- **Core logic never touches UI.** Every algorithm class is static or
  pure-state, which is what makes the headless test suite possible.
- **Screens talk to managers, never to each other.** Navigation flows
  through one `nav(target, params)` signal per screen, routed by `main.gd`.
- **BoardView renders and reports taps**; rules are enforced in
  Gameplay against `PuzzleState`, so visuals can never cheat the logic.

## Procedural Generation (the core algorithm)

**Reverse placement.** Arrows are placed onto an empty board one at a
time; a candidate placement is legal only if its exit path to the edge is
clear of every already-placed arrow. With block bias `b`, the generator
picks the longest-exit candidate with probability `b` (creating deeper
future dependencies) and a random legal candidate otherwise.

**Solvability proof.** For arrow placed at index i, any arrow standing on
its exit path must have index > i (it was placed later, on top of a path
that was clear). So the "waits-for" relation always points forward in
placement order and is acyclic. In any remaining subset S, take the arrow
of S with the highest placement index: nothing still on the board can
block it, so it is free. Removing it preserves the invariant. Therefore
every generated board is solvable and no reachable state is a dead end.
This replaces costly backtracking search with a constructive guarantee.

**Scale.** Levels are generated on demand from a stable seed
(`level_seed(level)`); no level data ships in the APK. 3.5M levels are
addressable by index; per-level generation cost is milliseconds.

**Validation.** `PuzzleValidator.analyze()` re-derives the dependency
graph from scratch, simulates a greedy clear, and reports
solvable / blocked0 / chain_depth. The tutorial director also re-validates
its hand-authored boards at runtime and falls back to a generated board
if an edit ever breaks solvability.

## Persistence

`save_manager.gd`: versioned JSON, atomic write (temp + rename), rolling
backup, type-coercing validation on load (JSON numbers arrive as floats;
every field is repaired from defaults if malformed). Autosave debounced
1s; forced save on app pause/close (Android lifecycle).

## Audio

Fully synthesized at startup (`audio_manager.gd`): 16-bit PCM
AudioStreamWav tones for tap/pop/blocked/coin/whoosh/win/lose/star plus a
seamless 16-second ambient pad loop. No binary assets, no licensing risk.

## Rendering & Performance

- Mobile renderer, 720x1480 design resolution, `canvas_items` stretch.
- Arrows and icons are `_draw()` vector controls: no textures, crisp at
  any DPI, trivial memory footprint.
- Only the active screen exists in the tree; boards are rebuilt per level.
- Object churn minimized: arrow views are freed only after their exit
  tween completes (`exiting` meta).

## Extension Points

- New arrow mechanics: extend `PuzzleState` rules + `ArrowView` drawing;
  add to `TutorialDirector` as a new gated step (no new mechanic ships
  without its tutorial step).
- New board shapes: add a mask kind in `LevelGenerator.mask_grid`.
- New worlds: append a tier row in `DifficultyDirector.TIERS`.
