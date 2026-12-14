extends SceneTree
## Headless test runner:  godot --headless --script res://scripts/tests/run_tests.gd
##
## T1  Generator determinism (same seed -> same puzzle)
## T2  Solvability sweep across all 10 tiers (invariant holds)
## T3  Validator agreement + difficulty statistics sanity
## T4  Hint engine always suggests a legal move
## T5  Tutorial boards are solvable
## T6  Uniqueness: sampled puzzles are distinct
## Exit code 0 = all pass, 1 = failure.

const SAMPLES_PER_TIER := 20


func _init() -> void:
	var failures := 0
	failures += _t1_determinism()
	failures += _t2_solvability()
	failures += _t3_validator()
	failures += _t4_hints()
	failures += _t5_tutorial()
	failures += _t6_uniqueness()
	if failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % failures)
		quit(1)


func _t1_determinism() -> int:
	var ok := true
	for lv in [1, 55, 500, 7777, 123456, 3500000]:
		var a := LevelGenerator.generate_for_level(lv)
		var b := LevelGenerator.generate_for_level(lv)
		if a.hash() != b.hash():
			print("T1 FAIL: level %d not deterministic" % lv)
			ok = false
	if ok:
		print("T1 PASS: generator deterministic")
	return 0 if ok else 1


func _t2_solvability() -> int:
	var ok := true
	var total := 0
	for tier in DifficultyDirector.TIER_COUNT:
		var start := 1
		if tier > 0:
			start = int(DifficultyDirector.TIERS[tier - 1]["end"]) + 1
		var end: int = DifficultyDirector.TIERS[tier]["end"]
		for k in SAMPLES_PER_TIER:
			var lv: int = start + int((end - start) * k / SAMPLES_PER_TIER)
			var puzzle := LevelGenerator.generate_for_level(lv)
			var res: Dictionary = PuzzleValidator.analyze(puzzle)
			total += 1
			if not bool(res["solvable"]):
				print("T2 FAIL: level %d unsolvable" % lv)
				ok = false
	if ok:
		print("T2 PASS: %d sampled levels all solvable" % total)
	return 0 if ok else 1


func _t3_validator() -> int:
	var ok := true
	for tier in DifficultyDirector.TIER_COUNT:
		var start := 1
		if tier > 0:
			start = int(DifficultyDirector.TIERS[tier - 1]["end"]) + 1
		var end: int = DifficultyDirector.TIERS[tier]["end"]
		var lv: int = (start + end) / 2
		var res: Dictionary = PuzzleValidator.analyze(LevelGenerator.generate_for_level(lv))
		if int(res["count"]) <= 0 or int(res["free0"]) <= 0:
			print("T3 FAIL: level %d stats impossible: %s" % [lv, res])
			ok = false
	if ok:
		print("T3 PASS: validator statistics sane")
	return 0 if ok else 1


func _t4_hints() -> int:
	var ok := true
	for lv in [10, 300, 5000, 90000, 1000000, 3000000]:
		var state := PuzzleState.new(LevelGenerator.generate_for_level(lv))
		var guard := 0
		while state.remaining > 0 and guard < 10000:
			var best := HintEngine.best_move(state)
			if best < 0 or not state.is_free(best):
				print("T4 FAIL: hint suggested illegal move at level %d" % lv)
				ok = false
				break
			state.remove(best)
			guard += 1
		if state.remaining > 0:
			print("T4 FAIL: could not clear level %d with hints" % lv)
			ok = false
	if ok:
		print("T4 PASS: hint engine always legal and completes boards")
	return 0 if ok else 1


func _t5_tutorial() -> int:
	var ok := true
	var director := TutorialDirector.new()
	for step in range(1, 8):
		var puzzle: Dictionary = director.puzzle_for(step)
		var res: Dictionary = PuzzleValidator.analyze(puzzle)
		if not bool(res["solvable"]):
			print("T5 FAIL: tutorial step %d unsolvable" % step)
			ok = false
	if ok:
		print("T5 PASS: all 7 tutorial boards solvable")
	return 0 if ok else 1


func _t6_uniqueness() -> int:
	var ok := true
	var seen: Dictionary = {}
	var samples := 250
	var dup := 0
	for i in samples:
		var lv := 1 + (i * 137) % 3500000
		var puzzle := LevelGenerator.generate_for_level(lv)
		var key := str(puzzle["seed"])
		if seen.has(key):
			dup += 1
		seen[key] = true
	if dup > 0:
		print("T6 FAIL: %d duplicate puzzles in %d samples" % [dup, samples])
		ok = false
	if ok:
		print("T6 PASS: %d/%d sampled puzzles distinct" % [samples - dup, samples])
	return 0 if ok else 1
