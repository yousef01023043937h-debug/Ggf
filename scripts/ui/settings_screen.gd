class_name SettingsScreen
## Settings: audio/vibration toggles, language switch, replay tutorial,
## reset progress (with confirmation).

signal nav(target: String, params: Dictionary)

var _rows: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 40.0
	v.offset_bottom = -40.0
	v.offset_left = 50.0
	v.offset_right = -50.0
	v.add_theme_constant_override("separation", 14)
	add_child(v)

	var head := HBoxContainer.new()
	head.add_child(UIKit.icon_button(VectorIcons.back(28), func() -> void: nav.emit("menu", {})))
	var title := UIKit.label(Loc.t("settings"), 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)

	_rows = VBoxContainer.new()
	_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	_rows.add_theme_constant_override("separation", 12)
	v.add_child(_rows)
	_refresh()
	UIKit.animate_in(self)


func _refresh() -> void:
	for c in _rows.get_children():
		c.queue_free()
	_rows.add_child(_toggle(Loc.t("music"), Save.settings()["music"], _set_music))
	_rows.add_child(_toggle(Loc.t("sfx"), Save.settings()["sfx"], _set_sfx))
	_rows.add_child(_toggle(Loc.t("vibration"), Save.settings()["vibration"], _set_vibration))

	var lang_row := HBoxContainer.new()
	lang_row.add_child(UIKit.label(Loc.t("language"), 26))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_row.add_child(spacer)
	var lang_btn := UIKit.button(Loc.lang().to_upper(), _cycle_lang, false, 22)
	lang_row.add_child(lang_btn)
	_rows.add_child(lang_row)

	var spacer2 := Control.new()
	spacer2.custom_minimum_size = Vector2(0, 16)
	_rows.add_child(spacer2)
	_rows.add_child(UIKit.button(Loc.t("replay_tutorial"), _replay_tutorial, false))
	_rows.add_child(UIKit.button(Loc.t("reset_progress"), func() -> void: _confirm_reset(), false))


func _replay_tutorial() -> void:
	Save.set_value("tutorial_done", false)
	Save.set_value("intro_seen", true)
	nav.emit("tutorial", {})


func _toggle(text: String, value: bool, setter: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_child(UIKit.label(text, 26))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var btn := UIKit.button(Loc.t("on") if value else Loc.t("off"), _toggle_value.bind(setter, value), false, 22)
	btn.modulate.a = 1.0 if value else 0.6
	row.add_child(btn)
	return row


func _toggle_value(setter: Callable, current: bool) -> void:
	setter.call(not current)


func _set_music(v: bool) -> void:
	Save.settings()["music"] = v
	Save.queue_save()
	Sound.refresh()
	_refresh()


func _set_sfx(v: bool) -> void:
	Save.settings()["sfx"] = v
	Save.queue_save()
	Sound.play("tap")
	_refresh()


func _set_vibration(v: bool) -> void:
	Save.settings()["vibration"] = v
	Save.queue_save()
	Sound.vibrate(30)
	_refresh()


func _cycle_lang() -> void:
	Loc.set_lang("en" if Loc.lang() == "ar" else "ar")
	_refresh()


func _confirm_reset() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.06, 0.1, 0.2, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	add_child(shade)
	var card := UIKit.panel()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.add_child(UIKit.label(Loc.t("reset_confirm"), 26))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.add_child(UIKit.button(Loc.t("yes"), _do_reset.bind(shade), true))
	row.add_child(UIKit.button(Loc.t("no"), func() -> void: shade.queue_free(), false))
	v.add_child(row)
	card.add_child(v)
	center.add_child(card)


func _do_reset(shade: ColorRect) -> void:
	Game.reset_all_progress()
	shade.queue_free()
	_refresh()
