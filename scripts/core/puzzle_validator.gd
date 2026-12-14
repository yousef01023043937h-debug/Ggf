class_name PuzzleValidator
## Independent analysis of a generated puzzle.
##
## analyze() re-derives the dependency graph and re-checks the invariant
## proven in level_generator.gd: a greedy "remove any free arrow" policy
## must always clear the board. It also produces the difficulty statistics
## shown in the level intro and used by the difficulty tuning.

const Gen := preload("res://scripts/core/level_generator.gd")


## Returns {"solvable", "count", "blocked0", "free0", "chain_depth"}.
static func analyze(puzzle: Dictionary) -> Dictionary:
	var w: int = puzzle["w"]
	var h: int = puzzle["h"]
	var arrows: Array = puzzle["arrows"]
	var n := arrows.size()

	# blockers[i]: placement indices of arrows standing on i's exit path.
	# By construction these are always > i (see LevelGenerator).
	var blockers: Array = []
	blockers.resize(n)
	for i in n:
		blockers[i] = []
	for i in n:
		var a: Dictionary = arrows[i]
		var dv: Vector2i = Gen.DIRS[int(a["d"])]
		var cx: int = int(a["x"]) + dv.x
		var cy: int = int(a["y"]) + dv.y
		while cx >= 0 and cy >= 0 and cx < w and cy < h:
			for j in n:
				if j == i:
					continue
				var b: Dictionary = arrows[j]
				if int(b["x"]) == cx and int(b["y"]) == cy:
					blockers[i].append(j)
			cx += dv.x
			cy += dv.y

	# Greedy simulation: always remove the first free arrow.
	var alive: Array = []
	alive.resize(n)
	alive.fill(true)
	var left := n
	var solvable := true
	while left > 0:
		var freed := false
		for i in n:
			if not alive[i]:
				continue
			var clear := true
			for j in blockers[i]:
				if alive[j]:
					clear = false
					break
			if clear:
				alive[i] = false
				left -= 1
				freed = true
				break
		if not freed:
			solvable = false
			break

	# Statistics.
	var blocked0 := 0
	for i in n:
		if not blockers[i].is_empty():
			blocked0 += 1
	var chain: Array = []
	chain.resize(n)
	chain.fill(1)
	var depth := 0
	for i in range(n - 1, -1, -1):
		for j in blockers[i]:
			chain[i] = maxi(chain[i], chain[j] + 1)
		depth = maxi(depth, chain[i])
	return {
		"solvable": solvable,
		"count": n,
		"blocked0": blocked0,
		"free0": n - blocked0,
		"chain_depth": depth,
	}
