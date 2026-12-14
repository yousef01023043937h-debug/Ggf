class_name LevelSelect
## Paged level map: 24 levels per page across the 10 difficulty worlds,
## with a world switcher, star counts and locks for unearned levels.

signal nav(target: String, params: Dictionary)

const PAGE := 24

var page := 0
var world := 0
var _grid: GridContainer
var _page_label: Label
var _world_label: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 40.0
	v.offset_bottom = -40.0
	v.offset_left = 40.0
	v.offset_right = -40.0
	v.add_theme_constant_override("separation", 16)
	add_child(v)

	# Head row: back + title.
	var head := HBoxContainer.new()
	head.add_child(UIKit.icon_button(VectorIcons.back(28), func() -> void: nav.emit("menu", {})))
	var title := UIKit.label(Loc.t("levels"), 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)

	# World switcher.
	var worlds := HBoxContainer.new()
	worlds.alignment = BoxContainer.ALIGNMENT_CENTER
	worlds.add_theme_constant_override("separation", 14)
	var prev := UIKit.icon_button(VectorIcons.back(24), _change_world.bind(-1))
	var next := UIKit.icon_button(VectorIcons.back(24), _change_world.bind(1))
	# Mirror the "next" arrow to point forward.
	next.rotation = PI
	_world_label = UIKit.label("", 26)
	_world_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	worlds.add_child(prev)
	worlds.add_child(_world_label)
	worlds.add_child(next)
	v.add_child(worlds)

	_page_label = UIKit.label("", 20, UIKit.GRID_DOT)
	v.add_child(_page_label)

	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_grid)
	_refresh()
	UIKit.animate_in(self)


func _change_world(delta: int) -> void:
	world = clampi(world + delta, 0, DifficultyDirector.TIER_COUNT - 1)
	page = 0
	_refresh()


func _tier_start(tier: int) -> int:
	if tier <= 0:
		return 1
	return int(DifficultyDirector.TIERS[tier - 1]["end"]) + 1


func _tier_end(tier: int) -> int:
	return int(DifficultyDirector.TIERS[tier]["end"])


func _refresh() -> void:
	var names := Loc.t_list("tier_names")
	_world_label.text = Loc.t("world") % (world + 1) + " - " + (names[world] if world < names.size() else "")
	var start := _tier_start(world) + page * PAGE
	var end := _tier_end(world)
	_page_label.text = "%d - %d" % [start, mini(start + PAGE - 1, end)]
	for c in _grid.get_children():
		c.queue_free()
	for i in PAGE:
		var lv := start + i
		if lv > end:
			break
		_grid.add_child(_level_cell(lv))


func _level_cell(lv: int) -> Control:
	var unlocked := lv <= Game.unlocked_level()
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(130, 110)
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = UIKit.BG if unlocked else UIKit.BG_SOFT
	sb.set_corner_radius_all(20)
	sb.border_width_bottom = 2
	sb.border_width_top = 2
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_color = UIKit.SKY_SOFT if unlocked else UIKit.BG_SOFT
	btn.add_theme_stylebox_override("normal", sb)
	var pressed := sb.duplicate()
	pressed.bg_color = UIKit.SKY_SOFT
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("hover", sb)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.label(str(lv), 26, UIKit.INK if unlocked else UIKit.GRID_DOT))
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 2)
	var got := Game.stars_for_level(lv)
	for i in 3:
		stars_row.add_child(VectorIcons.star(16, i < got, UIKit.STAR if unlocked else UIKit.GRID_DOT))
	v.add_child(stars_row)
	btn.add_child(v)
	if unlocked:
		btn.pressed.connect(func() -> void:
			Sound.play("tap")
			nav.emit("game", {"level": lv}))
	return btn
