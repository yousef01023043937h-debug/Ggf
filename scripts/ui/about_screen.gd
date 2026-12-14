class_name AboutScreen
## About page with the game's premise and credits.

signal nav(target: String, params: Dictionary)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 40.0
	v.offset_bottom = -40.0
	v.offset_left = 50.0
	v.offset_right = -50.0
	v.add_theme_constant_override("separation", 16)
	add_child(v)

	var head := HBoxContainer.new()
	head.add_child(UIKit.icon_button(VectorIcons.back(28), func() -> void: nav.emit("menu", {})))
	var title := UIKit.label(Loc.t("about"), 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	v.add_child(head)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var card := UIKit.panel()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	box.custom_minimum_size = Vector2(560, 0)
	box.add_child(UIKit.label(Loc.t("app_name"), 44))
	box.add_child(UIKit.label(Loc.t("app_subtitle"), 24, UIKit.SKY))
	var body := UIKit.label(Loc.t("about_body"), 22)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)
	card.add_child(box)
	center.add_child(card)
	v.add_child(center)
	UIKit.animate_in(self)
