class_name HintEngine
## Chooses the best currently legal move for the hint system.
##
## Every free arrow is safe (deadlocks are impossible, see LevelGenerator),
## so the engine prefers the removal that unblocks the most other arrows.
## It never suggests an illegal move because it only returns arrows whose
## exit path is currently clear.


## Best free arrow index, or -1 if none (board already cleared).
static func best_move(state) -> int:
	var free: Array = state.free_indices()
	if free.is_empty():
		return -1
	var best := -1
	var best_score := -1
	for i in free:
		state.remove(i)
		var score: int = state.free_count()
		state.restore(i)
		if score > best_score:
			best_score = score
			best = i
	return best


## A blocked arrow index (for tutorial "find the blocker" steps), or -1.
static func any_blocked(state) -> int:
	var blocked: Array = state.blocked_indices()
	if blocked.is_empty():
		return -1
	return blocked[0]
