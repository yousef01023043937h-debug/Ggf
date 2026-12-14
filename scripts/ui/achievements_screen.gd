class_name AchievementsScreen
## Achievement gallery: every achievement with its goal and progress.

signal nav(target: String, params: Dictionary)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 40.0
	v.offset_bottom = -40.0
	v.offset_left = 50.0
	v.offset_right = -50.0
	v.add_theme_constant_override("separation", 12)
	add_child(v)

	var head := HBoxContainer.new()
	head.add_child(UIKit.icon_button(VectorIcons.back(28), func() -> void: nav.emit("menu", {})))
	var title := UIKit.label(Loc.t("achievements"), 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)

	var unlocked := Game.achievement_unlocked_ids()
	for a in Game.ACHIEVEMENTS:
		var done: bool = unlocked.get(String(a["id"]), false)
		var row := UIKit.panel(UIKit.BG_SOFT if not done else UIKit.BG, 20.0)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		h.add_child(VectorIcons.star(30, done))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := UIKit.label(_name(String(a["id"])), 24)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		col.add_child(name_label)
		var goal_label := UIKit.label("%d / %d" % [mini(Game._stat_value(String(a["stat"])), int(a["goal"])), int(a["goal"])], 20, UIKit.GRID_DOT.darkened(0.2))
		goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		col.add_child(goal_label)
		h.add_child(col)
		row.add_child(h)
		box.add_child(row)
	UIKit.animate_in(self)


func _name(id: String) -> String:
	var entry: Dictionary = Loc.TR.get("ach_" + id, {})
	if not entry.is_empty():
		return String(entry.get(Loc.lang(), id))
	return id
