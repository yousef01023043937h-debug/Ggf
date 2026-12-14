class_name StatsScreen
## Player statistics read from the save file.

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
	var title := UIKit.label(Loc.t("stats"), 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)

	var s := Save.stats()
	var hours := float(s["time_played_sec"]) / 3600.0
	var rows := [
		[Loc.t("plays"), str(int(s["plays"]))],
		[Loc.t("wins"), str(int(s["wins"]))],
		[Loc.t("streak"), str(int(s["current_streak"]))],
		[Loc.t("best"), str(int(s["best_streak"]))],
		[Loc.t("hints_used"), str(int(s["hints_used"]))],
		[Loc.t("coins_earned"), str(int(s["coins_earned"]))],
		[Loc.t("time_played"), "%.1f h" % hours],
	]
	var panel := UIKit.panel()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	for r in rows:
		var row := HBoxContainer.new()
		var l := UIKit.label(String(r[0]), 26, UIKit.GRID_DOT.darkened(0.3))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(l)
		row.add_child(UIKit.label(String(r[1]), 26))
		box.add_child(row)
	panel.add_child(box)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_child(panel)
	v.add_child(center)
	UIKit.animate_in(self)
