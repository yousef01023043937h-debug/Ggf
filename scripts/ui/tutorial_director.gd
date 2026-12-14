class_name TutorialDirector
## Seven-step interactive tutorial. Each step pairs a hand-authored puzzle
## (validated solvable by PuzzleValidator) with instructions and gating:
## the player cannot advance before performing the required action.
##
## Steps:
##  1. Meet the arrows        5. Harder board, plan ahead
##  2. Free a clear arrow     6. Use a hint
##  3. Discover a blocked one 7. Clear a puzzle alone
##  4. Remove the blocker first

signal step_started(step: int, text: String)
signal tutorial_finished()

var step := 0
var mode := ""  # "", "free", "blocked", "blocker", "hint", "solo"


## Hand-authored boards. Kept small so steps read instantly; every one is
## re-validated at runtime before use (falls back to a generator puzzle
## with the same arrow count if an edit ever breaks solvability).
func puzzle_for(step_num: int) -> Dictionary:
	var arrows: Array = []
	var w := 4
	var h := 4
	match step_num:
		1:
			arrows = [{"x": 1, "y": 1, "d": 0}, {"x": 2, "y": 2, "d": 3}]
		2:
			arrows = [{"x": 1, "y": 1, "d": 0}, {"x": 3, "y": 0, "d": 1}, {"x": 0, "y": 3, "d": 2}]
		3, 4:
			# The target arrow points right but is blocked by another
			# arrow standing on its path; removing the blocker frees it.
			arrows = [{"x": 1, "y": 2, "d": 0}, {"x": 3, "y": 2, "d": 1}, {"x": 0, "y": 0, "d": 2}, {"x": 2, "y": 0, "d": 3}]
		5:
			arrows = [
				{"x": 0, "y": 0, "d": 1}, {"x": 3, "y": 0, "d": 1},
				{"x": 1, "y": 1, "d": 0}, {"x": 2, "y": 1, "d": 2},
				{"x": 0, "y": 3, "d": 0}, {"x": 3, "y": 3, "d": 2},
				{"x": 1, "y": 2, "d": 3}, {"x": 2, "y": 3, "d": 3},
			]
		6, 7:
			var p := LevelGenerator.generate({"w": 5, "h": 5, "count": 7, "bias": 0.3, "mask": "rect"}, LevelGenerator.level_seed(777000 + step_num))
			arrows = p["arrows"]
			w = 5
			h = 5
	var puzzle := {"w": w, "h": h, "mask": "rect", "seed": 0, "arrows": arrows}
	var check := PuzzleValidator.analyze(puzzle)
	if not bool(check["solvable"]):
		# Safety net: never show an unsolvable tutorial board.
		puzzle = LevelGenerator.generate({"w": w, "h": h, "count": arrows.size(), "bias": 0.2, "mask": "rect"}, LevelGenerator.level_seed(9000 + step_num))
	return puzzle


func start() -> void:
	step = 0
	_begin_step()


func _begin_step() -> void:
	step += 1
	match step:
		1:
			mode = ""
		2:
			mode = "free"
		3:
			mode = "blocked"
		4:
			mode = "blocker"
		5:
			mode = ""
		6:
			mode = "hint"
		7:
			mode = "solo"
	step_started.emit(step, Loc.t("tutorial_%d" % step))


## Called by Gameplay on every tap. Returns "ok" or "wrong".
func on_tap(idx: int, state) -> String:
	match mode:
		"":
			return "ok"
		"free":
			if state.is_free(idx):
				_advance()
				return "ok"
			return "wrong"
		"blocked":
			if not state.is_free(idx):
				_advance()
				return "ok"
			return "wrong"
		"blocker":
			return "ok"  # any legal removal counts; gating happens on free
		"hint", "solo":
			return "ok"
	return "ok"


## Called by Gameplay after a successful removal.
func on_removed() -> void:
	if mode == "blocker" or mode == "free":
		_advance()


## Called by Gameplay when the hint button is used in step 6.
func on_hint_used() -> void:
	if mode == "hint":
		_advance()


## Called by Gameplay when the board is fully cleared.
func on_board_cleared() -> void:
	if mode == "solo":
		tutorial_finished.emit()
	elif mode == "" and step in [1, 5]:
		_advance()


func _advance() -> void:
	mode = ""
	if step >= 7:
		return
	# Next step begins on the next board load, driven by Gameplay.
	set_meta("advance_pending", true)


func consume_advance() -> bool:
	if has_meta("advance_pending") and bool(get_meta("advance_pending")):
		remove_meta("advance_pending")
		_begin_step()
		return true
	return false
