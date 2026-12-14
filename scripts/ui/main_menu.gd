class_name MainMenu
## Home screen: continue button, level map, daily challenge, and the
## settings / stats / achievements / about entries.

signal nav(target: String, params: Dictionary)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(AmbientArrows.new(12))

	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 90.0
	v.offset_bottom = -60.0
	v.offset_left = 60.0
	v.offset_right = -60.0
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	add_child(v)

	var logo := UIKit.label(Loc.t("app_name"), 56)
	v.add_child(logo)
	v.add_child(UIKit.label(Loc.t("app_subtitle"), 24, UIKit.SKY))

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	v.add_child(spacer)

	var next_level: int = mini(Game.unlocked_level(), DifficultyDirector.MAX_LEVEL)
	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 24)
	stats_row.add_child(_chip(VectorIcons.star(26, true), str(Game.total_stars())))
	stats_row.add_child(_chip(VectorIcons.coin(24), str(Game.coins())))
	stats_row.add_child(_chip(VectorIcons.heart(26, true), str(Game.hearts())))
	v.add_child(stats_row)

	var cont := UIKit.button(Loc.t("continue_level") % next_level, _on_continue.bind(next_level), true, 28)
	v.add_child(cont)

	var levels_btn := UIKit.button(Loc.t("levels"), _on_levels, false)
	v.add_child(levels_btn)

	var daily_available := Game.daily_available()
	var daily_btn := UIKit.button(Loc.t("daily_play") if daily_available else Loc.t("daily_done"), _on_daily, false)
	daily_btn.disabled = not daily_available
	daily_btn.modulate.a = 1.0 if daily_available else 0.55
	v.add_child(daily_btn)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.add_child(UIKit.icon_button(VectorIcons.gear(30), func() -> void: nav.emit("settings", {})))
	row.add_child(UIKit.icon_button(VectorIcons.star(30, false, UIKit.SKY), func() -> void: nav.emit("stats", {})))
	row.add_child(UIKit.icon_button(VectorIcons.plus(30, UIKit.SKY), func() -> void: nav.emit("achievements", {})))
	row.add_child(UIKit.icon_button(VectorIcons.bulb(30), func() -> void: nav.emit("about", {})))
	v.add_child(row)
	UIKit.animate_in(self)


func _on_levels() -> void:
	nav.emit("levels", {})


func _on_continue(lv: int) -> void:
	nav.emit("game", {"level": lv})


func _on_daily() -> void:
	if Game.daily_available():
		nav.emit("game", {"daily": true})
	else:
		UIKit.toast(self, Loc.t("daily_done"))


func _chip(icon: Control, text: String) -> Control:
	var p := UIKit.panel(UIKit.BG_SOFT, 20.0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.add_child(icon)
	h.add_child(UIKit.label(text, 24))
	p.add_child(h)
	return p
