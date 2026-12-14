class_name DifficultyDirector
## Maps a level index (1..3,500,000) to deterministic puzzle parameters.
##
## Levels are generated on demand from a stable seed, so the game ships no
## level data at all. Difficulty grows through tier interpolation (bigger
## boards, more arrows) and a rising "block bias" that produces deeper
## dependencies between arrows. See docs/ARCHITECTURE.md.

const MAX_LEVEL := 3500000

## Tier table: end level, board size, arrow-count range, block bias, mask.
const TIERS: Array = [
	{"end": 100, "w": 4, "h": 4, "c0": 3, "c1": 7, "bias": 0.15, "mask": "rect"},
	{"end": 1000, "w": 5, "h": 5, "c0": 6, "c1": 11, "bias": 0.25, "mask": "rect"},
	{"end": 10000, "w": 5, "h": 5, "c0": 9, "c1": 15, "bias": 0.35, "mask": "rect"},
	{"end": 50000, "w": 6, "h": 6, "c0": 12, "c1": 19, "bias": 0.45, "mask": "rect"},
	{"end": 150000, "w": 6, "h": 6, "c0": 16, "c1": 24, "bias": 0.55, "mask": "diamond"},
	{"end": 350000, "w": 7, "h": 7, "c0": 20, "c1": 29, "bias": 0.6, "mask": "rect"},
	{"end": 750000, "w": 7, "h": 7, "c0": 24, "c1": 34, "bias": 0.65, "mask": "diamond"},
	{"end": 1500000, "w": 8, "h": 8, "c0": 28, "c1": 39, "bias": 0.7, "mask": "rect"},
	{"end": 2500000, "w": 8, "h": 8, "c0": 32, "c1": 44, "bias": 0.75, "mask": "diamond"},
	{"end": 3500000, "w": 9, "h": 9, "c0": 36, "c1": 54, "bias": 0.8, "mask": "rect"},
]

const TIER_COUNT := 10


static func tier_index_for(level: int) -> int:
	for i in TIERS.size():
		if level <= int(TIERS[i]["end"]):
			return i
	return TIERS.size() - 1


static func world_for(level: int) -> int:
	return tier_index_for(level)


## Interpolated puzzle specification for a level index.
static func spec_for(level: int) -> Dictionary:
	level = clampi(level, 1, MAX_LEVEL)
	var ti := tier_index_for(level)
	var tier: Dictionary = TIERS[ti]
	var start := 1
	if ti > 0:
		start = int(TIERS[ti - 1]["end"]) + 1
	var span: float = maxf(1.0, float(int(tier["end"]) - start))
	var f := clampf(float(level - start) / span, 0.0, 1.0)
	var count := int(round(float(int(tier["c0"])) + (float(int(tier["c1"])) - float(int(tier["c0"]))) * f))
	return {
		"w": int(tier["w"]),
		"h": int(tier["h"]),
		"count": count,
		"bias": float(tier["bias"]),
		"mask": String(tier["mask"]),
		"tier": ti,
	}
