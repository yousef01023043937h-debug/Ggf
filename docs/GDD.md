# Game Design Document — Arrow Puzzle: The Infinite Path

## 1. Identity

- **Genre:** Logic puzzle / arrow escape / path clearing
- **Platform:** Android phones & tablets (portrait)
- **Engine:** Godot 4.x, GDScript, Mobile renderer
- **Art direction:** Minimal premium puzzle. Clean white surfaces, deep
  navy arrows (`#1b2a4a`), sky-blue accent (`#2ea8f0`), soft shadows,
  rounded cards, gray grid dots. Arabic-first RTL UI with optional English.

## 2. Core Loop

The board shows arrows on a grid. Each arrow points in one of four
directions. Tapping an arrow sends it flying off the board **only if its
exit path to the edge contains no other arrow**. Otherwise it shakes and
stays. The level is won when every arrow has been cleared.

The mental skill is dependency ordering: arrow A blocks arrow B which
blocks arrow C — find the order that untangles the board.

### Rules (fixed, teachable, cheat-proof)

1. Every arrow has one fixed direction.
2. An arrow can leave iff every cell from it to the board edge (in its
   direction) is free of other arrows.
3. Arrows never pass through each other; nothing moves "randomly".
4. The board must be fully cleared to win.
5. Tapping a blocked arrow is a mistake: every third mistake costs a heart.

## 3. Progression & Scale

3,500,000 levels across 10 difficulty worlds (see `difficulty_director.gd`):

| World | Levels | Board | Arrows | Block bias | Mask |
|-------|--------|-------|--------|------------|------|
| 1 Foundation | 1–100 | 4x4 | 3–7 | 0.15 | rect |
| 2 Beginner | 101–1,000 | 5x5 | 6–11 | 0.25 | rect |
| 3 Easy+ | 1,001–10k | 5x5 | 9–15 | 0.35 | rect |
| 4 Medium | 10k–50k | 6x6 | 12–19 | 0.45 | rect |
| 5 Medium+ | 50k–150k | 6x6 | 16–24 | 0.55 | diamond |
| 6 Hard | 150k–350k | 7x7 | 20–29 | 0.60 | rect |
| 7 Expert | 350k–750k | 7x7 | 24–34 | 0.65 | diamond |
| 8 Very Hard | 750k–1.5M | 8x8 | 28–39 | 0.70 | rect |
| 9 Pro | 1.5M–2.5M | 8x8 | 32–44 | 0.75 | diamond |
| 10 Master | 2.5M–3.5M | 9x9 | 36–54 | 0.80 | rect |

Difficulty is **not** just arrow count. It is driven by:
- the initial blocked fraction (share of arrows whose exit is blocked),
- dependency chain depth (longest "A waits for B waits for C" chain),
- path density and board shape (diamond masks cut corners),
- planning depth required (fewer free openings at start).

Measured block-fraction climbs monotonically from ~0.20 to ~0.80 across
the ten tiers (see docs/TESTING.md).

## 4. Systems

- **Hearts:** 3 max; regen 1 per 20 min; every 3rd blocked tap costs one;
  refill with 50 coins. Defeat never erases progress, only the streak.
- **Coins:** earned per win (stars x5 + streak bonus), daily reward 40;
  spent on hints (25), undo (5), heart refill (50).
- **Stars:** 3 = no hints, few mistakes; 2 = moderate; 1 = completed.
- **Hints:** real solver output (HintEngine): highlights a legal arrow
  whose removal unblocks the most other arrows. Never suggests an illegal
  move because it only considers currently-free arrows.
- **Daily challenge:** deterministic seed from the date; 40-coin bonus;
  once per calendar day.
- **Achievements:** 11 tracked (wins, stars, streaks, no-hint wins,
  dailies, level milestones).
- **Tutorial:** 7 interactive steps with gating (see tutorial_director.gd):
  meet arrows, free a clear one, discover a blocked one, remove the
  blocker first, plan on a harder board, use a hint, then solo clear.

## 5. Onboarding Flow

Splash/cinematic intro (skippable) → 7-step tutorial → menu. Returning
players jump straight to the menu; the tutorial can be replayed from
Settings.

## 6. Monetization/Accessibility Stance

No ads, no IAP in this build. Rewards never gate core levels: any level
can be reached by winning; coins only buy convenience.
