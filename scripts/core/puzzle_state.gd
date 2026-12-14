class_name PuzzleState
## Mutable runtime state of one puzzle instance.
##
## The board keeps its puzzle dictionary shape: "w", "h", "mask", "arrows"
## where each arrow is {"x", "y", "d"} plus a runtime "alive" flag.

const Gen := preload("res://scripts/core/level_generator.gd")

var width: int
var height: int
var mask_kind: String
var seed: int
var arrows: Array = []
var remaining: int = 0


func _init(puzzle: Dictionary) -> void:
	width = int(puzzle["w"])
	height = int(puzzle["h"])
	mask_kind = String(puzzle["mask"])
	seed = int(puzzle.get("seed", 0))
	arrows = []
	for a in puzzle["arrows"]:
		arrows.append({
			"x": int(a["x"]),
			"y": int(a["y"]),
			"d": int(a["d"]),
			"alive": true,
		})
	remaining = arrows.size()


func to_puzzle_dict() -> Dictionary:
	var out := {"w": width, "h": height, "mask": mask_kind, "seed": seed, "arrows": []}
	for a in arrows:
		out["arrows"].append({"x": a["x"], "y": a["y"], "d": a["d"]})
	return out


## Index of the alive arrow at a cell, or -1.
func index_at(x: int, y: int) -> int:
	for i in arrows.size():
		var a: Dictionary = arrows[i]
		if a["alive"] and a["x"] == x and a["y"] == y:
			return i
	return -1


## True when nothing stands between this arrow and the board edge.
func path_clear(idx: int) -> bool:
	var a: Dictionary = arrows[idx]
	var dv: Vector2i = Gen.DIRS[a["d"]]
	var cx: int = a["x"] + dv.x
	var cy: int = a["y"] + dv.y
	while cx >= 0 and cy >= 0 and cx < width and cy < height:
		if index_at(cx, cy) != -1:
			return false
		cx += dv.x
		cy += dv.y
	return true


func is_free(idx: int) -> bool:
	return arrows[idx]["alive"] and path_clear(idx)


func free_indices() -> Array:
	var out: Array = []
	for i in arrows.size():
		if is_free(i):
			out.append(i)
	return out


func free_count() -> int:
	var n := 0
	for i in arrows.size():
		if is_free(i):
			n += 1
	return n


func blocked_indices() -> Array:
	var out: Array = []
	for i in arrows.size():
		if arrows[i]["alive"] and not path_clear(i):
			out.append(i)
	return out


func remove(idx: int) -> void:
	if arrows[idx]["alive"]:
		arrows[idx]["alive"] = false
		remaining -= 1


func restore(idx: int) -> void:
	if not arrows[idx]["alive"]:
		arrows[idx]["alive"] = true
		remaining += 1
