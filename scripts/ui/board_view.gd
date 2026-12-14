class_name BoardView
## The puzzle board: grid dots + arrow views, tap handling, and all board
## animations (entrance stagger, exit slide, blocked shake, hint glow).
##
## Logic lives in Gameplay via PuzzleState; this class only renders and
## reports taps, keeping input, rules and visuals separated.

signal arrow_tapped(idx: int)

const Gen := preload("res://scripts/core/level_generator.gd")

var state  # PuzzleState
var _views: Array = []
var _dots: Control
var _board: Control
var _locked := false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_board = Control.new()
	_board.set_anchors_preset(Control.PRESET_CENTER)
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_board)
	_dots = Control.new()
	_dots.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	_board.add_child(_dots)


func _gui_input(event: InputEvent) -> void:
	if _locked or state == null:
		return
	if event is InputEventScreenTouch and event.pressed:
		var idx := _index_at_position(event.position)
		if idx >= 0:
			arrow_tapped.emit(idx)


func _index_at_position(global_pos: Vector2) -> int:
	var local := global_pos - _board.global_position
	var cs := cell_size()
	var gx := int(floor(local.x / cs))
	var gy := int(floor(local.y / cs))
	return state.index_at(gx, gy)


func cell_size() -> float:
	return _board.size.x / maxf(1.0, float(state.width))


func cell_pos(x: int, y: int) -> Vector2:
	return Vector2(x, y) * cell_size()


## Rebuild all views from a fresh PuzzleState.
func load_state(new_state) -> void:
	state = new_state
	for v in _views:
		if is_instance_valid(v):
			v.queue_free()
	_views.clear()
	_board.size = Vector2.ZERO
	_views.resize(state.arrows.size())
	for i in state.arrows.size():
		if not state.arrows[i]["alive"]:
			_views[i] = null
			continue
		var a: Dictionary = state.arrows[i]
		var v := ArrowView.new(i, int(a["d"]))
		_views[i] = v
		_board.add_child(v)
	_layout()
	_entrance()


func _layout() -> void:
	# Square board fitted into the available area, centered.
	var avail := size - Vector2(48, 48)
	var side := minf(avail.x, avail.y)
	_board.size = Vector2(side, side)
	_board.position = (size - _board.size) * 0.5
	var cs := cell_size()
	for i in _views.size():
		var v = _views[i]
		if v == null or not is_instance_valid(v):
			continue
		if v.has_meta("exiting"):
			continue
		var a: Dictionary = state.arrows[i]
		v.size = Vector2(cs, cs)
		v.position = cell_pos(int(a["x"]), int(a["y"]))
		v.scale = Vector2.ONE
	_dots.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


## Stagger arrows in with a small pop.
func _entrance() -> void:
	_locked = true
	var delay := 0.0
	for i in _views.size():
		var v = _views[i]
		if v == null:
			continue
		v.scale = Vector2(0.2, 0.2)
		v.modulate.a = 0.0
		var tw := v.create_tween().set_parallel(true)
		tw.tween_interval(delay)
		tw.tween_property(v, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(v, "modulate:a", 1.0, 0.16).set_delay(delay)
		delay += 0.03
	var done := get_tree().create_timer(delay + 0.3)
	done.timeout.connect(func() -> void: _locked = false)


func _draw_dots() -> void:
	if state == null:
		return
	var cs := cell_size()
	var r := maxf(2.0, cs * 0.055)
	for y in state.height:
		for x in state.width:
			if not LevelGenerator.mask_grid(state.width, state.height, state.mask_kind)[y][x]:
				continue
			var p := Vector2(x + 0.5, y + 0.5) * cs
			_dots.draw_circle(p, r, UIKit.GRID_DOT)


## Re-create the view for an arrow brought back by Undo.
func restore_view(idx: int) -> void:
	if idx < 0 or idx >= state.arrows.size():
		return
	var a: Dictionary = state.arrows[idx]
	var v := ArrowView.new(idx, int(a["d"]))
	_views[idx] = v
	_board.add_child(v)
	_layout()


## Animate the removal of arrow idx (call after state.remove()).
func animate_exit(idx: int) -> void:
	if idx < 0 or idx >= _views.size():
		return
	var v = _views[idx]
	if v == null or not is_instance_valid(v):
		return
	var a: Dictionary = state.arrows[idx]
	v.animate_exit(cell_pos(int(a["x"]), int(a["y"])), cell_size())
	_views[idx] = null


## Blocked feedback: shake + brief red tint pulse.
func feedback_blocked(idx: int) -> void:
	var v = _views[idx]
	if v == null or not is_instance_valid(v):
		return
	v.shake()
	v.modulate = Color(1.0, 0.6, 0.6)
	var tw := v.create_tween()
	tw.tween_property(v, "modulate", Color.WHITE, 0.3)


## Highlight the suggested arrow.
func show_hint(idx: int) -> void:
	for i in _views.size():
		var v = _views[i]
		if v != null and is_instance_valid(v):
			v.set_hint(i == idx)


func clear_hint() -> void:
	show_hint(-1)


func set_locked(locked: bool) -> void:
	_locked = locked


## Win flourish: a gentle board pulse.
func celebrate() -> void:
	var tw := create_tween()
	tw.tween_property(_board, "scale", Vector2(1.03, 1.03), 0.15)
	tw.tween_property(_board, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
