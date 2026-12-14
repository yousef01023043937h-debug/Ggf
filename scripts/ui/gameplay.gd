class_name Gameplay
## The play screen: board + top/bottom bars + overlays (victory, defeat)
## + tutorial plumbing. Rules live in PuzzleState/Game; this node wires
## input, economy, animations and screens together.

signal nav(target: String, params: Dictionary)

const Gen := preload("res://scripts/core/level_generator.gd")

var level := 1
var is_tutorial := false
var is_daily := false

var state  # PuzzleState
var director: TutorialDirector
var _moves := 0
var _hints_used := 0
var _mistakes := 0
var _undo_stack: Array = []
var _play_time := 0.0
var _finished := false

var _hearts_box: HBoxContainer
var _coins_label: Label
var _title_label: Label
var _sub_label: Label
var _board: BoardView
var _tut_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_top()
	_board = BoardView.new()
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.offset_top = 150.0
	_board.offset_bottom = -130.0
	_board.arrow_tapped.connect(_on_arrow_tapped)
	add_child(_board)
	_build_bottom()
	Game.coins_changed.connect(_on_coins_changed)
	Game.hearts_changed.connect(func(_h: int) -> void: _refresh_hearts())
	_load_level()
	UIKit.animate_in(self)


func _process(delta: float) -> void:
	_play_time += delta


func _exit_tree() -> void:
	Game.add_play_time(_play_time)


# ---------- Setup ----------

func setup(params: Dictionary) -> void:
	level = int(params.get("level", Game.unlocked_level()))
	is_tutorial = bool(params.get("tutorial", false))
	is_daily = bool(params.get("daily", false))


func _load_level() -> void:
	_finished = false
	_moves = 0
	_hints_used = 0
	_mistakes = 0
	_undo_stack.clear()
	var puzzle: Dictionary
	var title := ""
	if is_tutorial:
		if director == null:
			director = TutorialDirector.new()
			director.step_started.connect(_on_tut_step)
			director.tutorial_finished.connect(_on_tut_finished)
		if not director.has_meta("started"):
			director.set_meta("started", true)
			director.start()
		director.consume_advance()
		puzzle = director.puzzle_for(director.step)
		title = "%s %d/7" % [Loc.t("replay_tutorial"), director.step]
	elif is_daily:
		puzzle = LevelGenerator.generate({"w": 6, "h": 6, "count": 14, "bias": 0.5, "mask": "diamond"}, Game.daily_seed())
		title = Loc.t("daily")
	else:
		puzzle = LevelGenerator.generate_for_level(level)
		title = Loc.t("level") % level
	state = PuzzleState.new(puzzle)
	var tier := DifficultyDirector.tier_index_for(level)
	var tier_names := Loc.t_list("tier_names")
	_sub_label.text = tier_names[tier] if tier < tier_names.size() else ""
	_title_label.text = title
	_board.load_state(state)
	_refresh_hearts()
	_on_coins_changed(Game.coins())
	_tut_label.visible = is_tutorial
	Game.register_play()


func _build_top() -> void:
	var top := Control.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.custom_minimum_size = Vector2(0, 150)
	add_child(top)

	var back := UIKit.icon_button(VectorIcons.back(30), _go_back)
	back.position = Vector2(20, 24)
	if Loc.is_rtl():
		back.position.x = 720.0 - 84.0
	top.add_child(back)

	var mid := VBoxContainer.new()
	mid.set_anchors_preset(Control.PRESET_CENTER_TOP)
	mid.position = Vector2(180, 18)
	mid.custom_minimum_size = Vector2(360, 0)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(mid)
	_title_label = UIKit.label("", 34)
	_sub_label = UIKit.label("", 20, UIKit.SKY)
	mid.add_child(_title_label)
	mid.add_child(_sub_label)

	_hearts_box = HBoxContainer.new()
	_hearts_box.add_theme_constant_override("separation", 4)
	_hearts_box.position = Vector2(470, 30)
	top.add_child(_hearts_box)

	var coins_row := HBoxContainer.new()
	coins_row.add_theme_constant_override("separation", 6)
	coins_row.position = Vector2(470, 80)
	coins_row.add_child(VectorIcons.coin(24))
	_coins_label = UIKit.label("0", 24, Color("b8860b"), HORIZONTAL_ALIGNMENT_LEFT)
	coins_row.add_child(_coins_label)
	top.add_child(coins_row)

	_tut_label = UIKit.label("", 24, UIKit.SKY)
	_tut_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_tut_label.position = Vector2(60, 96)
	_tut_label.custom_minimum_size = Vector2(600, 0)
	_tut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tut_label.visible = false
	top.add_child(_tut_label)


func _build_bottom() -> void:
	var bottom := HBoxContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -120.0
	bottom.offset_bottom = -24.0
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 40)
	add_child(bottom)

	bottom.add_child(UIKit.icon_button(VectorIcons.undo(30), _on_undo))
	# Hint button with a coin-cost badge.
	var hint_btn := UIKit.icon_button(VectorIcons.bulb(34), _on_hint, UIKit.SKY_SOFT)
	var badge := PanelContainer.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = UIKit.SKY
	bsb.set_corner_radius_all(12)
	badge.add_theme_stylebox_override("panel", bsb)
	badge.add_child(UIKit.label(str(Game.HINT_COST), 18, Color.WHITE))
	badge.position = Vector2(40, -8)
	hint_btn.add_child(badge)
	bottom.add_child(hint_btn)
	bottom.add_child(UIKit.icon_button(VectorIcons.restart(30), _on_restart))


func _refresh_hearts() -> void:
	for c in _hearts_box.get_children():
		c.queue_free()
	for i in Game.MAX_HEARTS:
		_hearts_box.add_child(VectorIcons.heart(30, i < Game.hearts()))


func _on_coins_changed(c: int) -> void:
	if _coins_label != null:
		_coins_label.text = str(c)


# ---------- Navigation helpers ----------

func _go_back() -> void:
	if is_tutorial:
		nav.emit("menu", {})
	else:
		nav.emit("levels", {})


func _go_levels() -> void:
	_close_and_nav("levels", {})


func _go_next_level() -> void:
	_close_and_nav("game", {"level": level + 1})


func _on_refill(center: CenterContainer) -> void:
	if Game.refill_hearts_with_coins():
		var ov := center.get_parent()
		if is_instance_valid(ov):
			ov.queue_free()
		_finished = false
	else:
		UIKit.toast(self, Loc.t("not_enough_coins"), UIKit.BAD)


# ---------- Input & rules ----------

func _on_arrow_tapped(idx: int) -> void:
	if _finished or state == null:
		return
	_board.clear_hint()
	if is_tutorial:
		var verdict := director.on_tap(idx, state)
		if verdict == "wrong":
			Sound.play("blocked")
			_board.feedback_blocked(idx)
			return
	if not state.is_free(idx):
		Sound.play("blocked")
		Sound.vibrate(30)
		_board.feedback_blocked(idx)
		_mistakes += 1
		Game.register_blocked_tap()
		if not is_tutorial and _mistakes % 3 == 0:
			Game.spend_heart()
			if Game.hearts() <= 0:
				_show_defeat()
		return
	_remove_arrow(idx)


func _remove_arrow(idx: int) -> void:
	state.remove(idx)
	_undo_stack.append(idx)
	_moves += 1
	Sound.play("pop")
	Sound.vibrate(12)
	_board.animate_exit(idx)
	if is_tutorial:
		director.on_removed()
	if state.remaining <= 0:
		if is_tutorial:
			director.on_board_cleared()
		else:
			_finished = true
			var t := get_tree().create_timer(0.4)
			t.timeout.connect(func() -> void:
				if not is_inside_tree():
					return
				_show_victory())


# ---------- Bottom actions ----------

func _on_hint() -> void:
	if _finished or state == null:
		return
	var best := HintEngine.best_move(state)
	if best < 0:
		return
	if not is_tutorial:
		if not Game.spend_coins(Game.HINT_COST):
			UIKit.toast(self, Loc.t("no_hints_left"), UIKit.BAD)
			return
		_hints_used += 1
		Game.register_hint()
	_board.show_hint(best)
	Sound.play("tap")
	UIKit.toast(self, Loc.t("tap_arrow_hint"))
	if is_tutorial:
		director.on_hint_used()


func _on_undo() -> void:
	if _undo_stack.is_empty() or _finished:
		return
	if not is_tutorial and not Game.spend_coins(Game.UNDO_COST):
		UIKit.toast(self, Loc.t("not_enough_coins"), UIKit.BAD)
		return
	var idx: int = _undo_stack.pop_back()
	state.restore(idx)
	_board.restore_view(idx)
	Sound.play("tap")
	if not is_tutorial:
		Game.register_undo()


func _on_restart() -> void:
	if _finished:
		return
	Sound.play("tap")
	_load_level()


# ---------- Tutorial plumbing ----------

func _on_tut_step(_step: int, text: String) -> void:
	_tut_label.text = text
	_load_tutorial_board()


func _load_tutorial_board() -> void:
	# Reload the board for the new step without resetting the director.
	var puzzle := director.puzzle_for(director.step)
	state = PuzzleState.new(puzzle)
	_undo_stack.clear()
	_board.load_state(state)


func _on_tut_finished() -> void:
	Save.set_value("tutorial_done", true)
	Sound.play("win")
	var center := _make_overlay()
	var card := UIKit.panel()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.add_child(UIKit.label(Loc.t("tutorial_done"), 34))
	v.add_child(UIKit.label(Loc.t("board_cleared"), 26, UIKit.GOOD))
	v.add_child(UIKit.button(Loc.t("start_adventure"), func() -> void: nav.emit("menu", {})))
	card.add_child(v)
	center.add_child(card)


# ---------- Overlays ----------

func _make_overlay() -> CenterContainer:
	var shade := ColorRect.new()
	shade.color = Color(0.06, 0.1, 0.2, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	add_child(shade)
	return center


func _add_confetti(parent: Control) -> void:
	var conf := _Confetti.new()
	conf.set_anchors_preset(Control.PRESET_FULL_RECT)
	conf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(conf)


func _show_victory() -> void:
	Sound.play("win")
	_board.celebrate()
	var reward := {"stars": 1, "coins": 0, "new_best": false}
	if is_daily:
		if Game.daily_available():
			Game.claim_daily()
			reward = Game.complete_level(0, 3, _hints_used, true)
	else:
		var stars := 3
		if _hints_used >= 2 or _mistakes >= 4:
			stars = 1
		elif _hints_used >= 1 or _mistakes >= 2:
			stars = 2
		reward = Game.complete_level(level, stars, _hints_used)

	var center := _make_overlay()
	var card := UIKit.panel()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UIKit.label(Loc.t("level_completed"), 36))

	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 10)
	var star_views: Array = []
	for i in 3:
		var earned := i < int(reward["stars"])
		var s := VectorIcons.star(44, earned)
		s.modulate.a = 0.2 if not earned else 1.0
		star_views.append(s)
		stars_row.add_child(s)
	v.add_child(stars_row)

	var reward_row := HBoxContainer.new()
	reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_row.add_theme_constant_override("separation", 8)
	reward_row.add_child(VectorIcons.coin(28))
	reward_row.add_child(UIKit.label("+%d" % int(reward["coins"]), 28, Color("b8860b")))
	v.add_child(reward_row)

	if is_daily:
		v.add_child(UIKit.button(Loc.t("levels"), _go_levels, true))
	else:
		v.add_child(UIKit.button(Loc.t("next_level"), _go_next_level, true))
		v.add_child(UIKit.button(Loc.t("levels"), _go_levels, false))
	card.add_child(v)
	center.add_child(card)
	_add_confetti(center.get_parent())

	# Star pop-in animation.
	for i in star_views.size():
		var s: Control = star_views[i]
		if i < int(reward["stars"]):
			s.pivot_offset = Vector2(22, 22)
			s.scale = Vector2(0.2, 0.2)
			var tw := s.create_tween()
			tw.tween_interval(0.25 + 0.2 * i)
			tw.tween_callback(func() -> void: Sound.play("star"))
			tw.tween_property(s, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_defeat() -> void:
	_finished = true
	Game.register_defeat()
	Sound.play("lose")
	var center := _make_overlay()
	var card := UIKit.panel()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.add_child(UIKit.label(Loc.t("out_of_hearts"), 34))
	v.add_child(UIKit.button(Loc.t("refill_hearts") % Game.REFILL_COST, _on_refill.bind(center), true))
	v.add_child(UIKit.button(Loc.t("levels"), _go_levels, false))
	card.add_child(v)
	center.add_child(card)


func _close_and_nav(target: String, params: Dictionary) -> void:
	var ov: Control = null
	for c in get_children():
		if c is ColorRect:
			ov = c
			break
	if ov != null:
		ov.queue_free()
	nav.emit(target, params)


# ---------- Confetti ----------

class _Confetti extends Control:
	var _parts: Array = []
	var _life := 0.0

	func _ready() -> void:
		var colors := [Color("f5b301"), Color("2ea8f0"), Color("e8394a"), Color("37b26b"), Color("9b59b6")]
		for i in 60:
			_parts.append({
				"x": randf() * 720.0,
				"y": -randf() * 600.0,
				"vy": 220.0 + randf() * 260.0,
				"vx": (randf() - 0.5) * 90.0,
				"rot": randf() * TAU,
				"vr": (randf() - 0.5) * 8.0,
				"s": 7.0 + randf() * 8.0,
				"c": colors[i % colors.size()],
			})

	func _process(delta: float) -> void:
		_life += delta
		if _life > 3.5:
			queue_free()
			return
		for p in _parts:
			p["y"] += float(p["vy"]) * delta
			p["x"] += float(p["vx"]) * delta
			p["rot"] += float(p["vr"]) * delta
		queue_redraw()

	func _draw() -> void:
		for p in _parts:
			var y: float = p["y"]
			if y > size.y + 20:
				continue
			var s: float = p["s"]
			var t: Transform2D = Transform2D(float(p["rot"]), Vector2(p["x"], y))
			draw_set_transform_matrix(t)
			draw_rect(Rect2(-s * 0.5, -s * 0.3, s, s * 0.6), p["c"])
		draw_set_transform_matrix(Transform2D())
