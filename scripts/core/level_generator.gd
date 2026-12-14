class_name LevelGenerator
## Procedural puzzle generator.
##
## Strategy: REVERSE PLACEMENT. Starting from an empty board, arrows are
## placed one at a time; a new arrow is only placed where its exit path to
## the board edge is clear of every previously placed arrow.
##
## Solvability proof (why every generated puzzle can always be cleared):
##   1. Arrow i is placed with a path clear of arrows 1..i-1, so any arrow
##      standing on i's exit path must have been placed AFTER i.
##   2. The "waits for" relation therefore always points forward in
##      placement order: it is acyclic.
##   3. In any remaining subset S, the arrow with the highest placement
##      index cannot be blocked by anything still on the board, so it is
##      always free. Removing it keeps the invariant. Hence no reachable
##      state is ever a dead end and "remove any free arrow" always wins.
##
## Difficulty comes from how many arrows are initially blocked and how
## deep the dependency chains run (measured by PuzzleValidator).

const DIRS: Array = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]


## Stable, deterministic seed for a level index (and optional salt).
static func level_seed(level: int, salt: int = 0x5EED) -> int:
	var h: int = (level * 2654435761 + salt * 40503) % 2147483647
	h = (h ^ (h >> 13)) * 1274126177 % 2147483647
	if h <= 0:
		h += 2147483646
	return h


static func mask_grid(w: int, h: int, kind: String) -> Array:
	var grid: Array = []
	var cx := float(w - 1) * 0.5
	var cy := float(h - 1) * 0.5
	for y in h:
		var row: Array = []
		row.resize(w)
		for x in w:
			var ok := true
			if kind == "diamond":
				ok = absf(float(x) - cx) + absf(float(y) - cy) <= maxf(cx, cy) + 0.01
			row[x] = ok
		grid.append(row)
	return grid


static func path_len(x: int, y: int, d: int, w: int, h: int) -> int:
	var dx: int = DIRS[d].x
	var dy: int = DIRS[d].y
	var n := 0
	var cx := x + dx
	var cy := y + dy
	while cx >= 0 and cy >= 0 and cx < w and cy < h:
		n += 1
		cx += dx
		cy += dy
	return n


static func blockers_on_path(x: int, y: int, d: int, grid: Array, w: int, h: int) -> int:
	var dx: int = DIRS[d].x
	var dy: int = DIRS[d].y
	var n := 0
	var cx := x + dx
	var cy := y + dy
	while cx >= 0 and cy >= 0 and cx < w and cy < h:
		if grid[cy][cx]:
			n += 1
		cx += dx
		cy += dy
	return n


## Returns a puzzle dictionary:
## {"w", "h", "mask", "seed", "arrows": [{"x","y","d"}, ...]}
static func generate(spec: Dictionary, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var w: int = spec["w"]
	var h: int = spec["h"]
	var count: int = spec["count"]
	var bias: float = spec["bias"]
	var mask: Array = mask_grid(w, h, String(spec["mask"]))
	var grid: Array = []
	for y in h:
		var row: Array = []
		row.resize(w)
		row.fill(false)
		grid.append(row)
	var arrows: Array = []
	for i in count:
		var candidates: Array = []
		for y in h:
			for x in w:
				if grid[y][x] or not mask[y][x]:
					continue
				for d in 4:
					if blockers_on_path(x, y, d, grid, w, h) == 0:
						candidates.append({"x": x, "y": y, "d": d})
		if candidates.is_empty():
			break  # board saturated; remaining arrows cannot fit legally
		var pick: Dictionary
		if rng.randf() < bias:
			# Prefer the longest exit path: future arrows will more likely
			# land on it, producing deeper dependency chains.
			var best_len := -1
			var lens: Array = []
			lens.resize(candidates.size())
			for k in candidates.size():
				var c: Dictionary = candidates[k]
				var pl := path_len(int(c["x"]), int(c["y"]), int(c["d"]), w, h)
				lens[k] = pl
				if pl > best_len:
					best_len = pl
			var longest: Array = []
			for k in candidates.size():
				if int(lens[k]) == best_len:
					longest.append(candidates[k])
			pick = longest[rng.randi_range(0, longest.size() - 1)]
		else:
			pick = candidates[rng.randi_range(0, candidates.size() - 1)]
		arrows.append(pick)
		grid[int(pick["y"])][int(pick["x"])] = true
	return {"w": w, "h": h, "mask": String(spec["mask"]), "seed": seed, "arrows": arrows}


## Convenience: build the puzzle for a level index.
static func generate_for_level(level: int) -> Dictionary:
	var spec: Dictionary = DifficultyDirector.spec_for(level)
	return generate(spec, level_seed(level))
