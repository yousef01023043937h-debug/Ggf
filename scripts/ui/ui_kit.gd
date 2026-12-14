class_name UIKit
## Shared visual identity: colors, fonts, styled buttons, panels, toasts.
##
## Fonts use a system stack so Arabic shaping works out of the box on
## Android (Noto Sans Arabic is bundled with every modern device).

const INK := Color("1b2a4a")        # dark navy (arrows, primary text)
const SKY := Color("2ea8f0")        # accent sky blue (selection, motion)
const SKY_SOFT := Color("bfe4fb")
const BG := Color("ffffff")
const BG_SOFT := Color("f2f6fa")
const GRID_DOT := Color("c9d2dd")
const GOOD := Color("37b26b")
const BAD := Color("e8394a")
const STAR := Color("f5b301")

const FONT_STACK := ["Noto Sans Arabic", "Noto Kufi Arabic", "Cairo", "Tajawal", "Roboto", "Noto Sans"]


static func font() -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(FONT_STACK)
	return f


static func _round_style(bg: Color, radius: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(int(radius))
	return sb


static func label(text: String, size: int, color := INK, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	return l


## Primary pill button with press animation and scale feedback.
static func button(text: String, on_pressed: Callable, primary := true, font_size := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", font_size)
	b.focus_mode = Control.FOCUS_NONE
	var normal := _round_style(SKY if primary else BG, 30.0)
	normal.content_margin_left = 34
	normal.content_margin_right = 34
	normal.content_margin_top = 14
	normal.content_margin_bottom = 14
	if not primary:
		normal.border_width_bottom = 2
		normal.border_width_top = 2
		normal.border_width_left = 2
		normal.border_width_right = 2
		normal.border_color = Color(0.85, 0.89, 0.94)
	var pressed := normal.duplicate()
	pressed.bg_color = SKY.darkened(0.12) if primary else BG_SOFT
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", normal)
	b.add_theme_color_override("font_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_pressed_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_hover_color", Color.WHITE if primary else INK)
	b.add_theme_color_override("font_disabled_color", Color.WHITE if primary else INK)
	b.pivot_offset = b.size * 0.5
	b.pressed.connect(func() -> void:
		Sound.play("tap")
		b.scale = Vector2(0.94, 0.94)
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		on_pressed.call())
	return b


static func icon_button(icon: Control, on_pressed: Callable, bg := BG_SOFT) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(64, 64)
	b.focus_mode = Control.FOCUS_NONE
	var normal := _round_style(bg, 32.0)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", _round_style(BG_SOFT.darkened(0.05), 32.0))
	b.add_theme_stylebox_override("disabled", normal)
	icon.set_anchors_preset(Control.PRESET_CENTER)
	b.add_child(icon)
	b.pressed.connect(func() -> void:
		Sound.play("tap")
		on_pressed.call())
	return b


static func panel(bg := BG, radius := 28.0) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := _round_style(bg, radius)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	sb.shadow_color = Color(0.1, 0.16, 0.3, 0.10)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 4)
	p.add_theme_stylebox_override("panel", sb)
	return p


## Slide+fade a screen in when it appears.
static func animate_in(root: Control) -> void:
	root.modulate.a = 0.0
	root.position.y = 24
	var tw := root.create_tween().set_parallel(true)
	tw.tween_property(root, "modulate:a", 1.0, 0.25)
	tw.tween_property(root, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Small non-blocking toast anchored to the bottom of a screen.
static func toast(parent: Control, text: String, color := INK) -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position.y = -140
	var l := label(text, 24, color)
	l.set_anchors_preset(Control.PRESET_CENTER)
	holder.add_child(l)
	parent.add_child(holder)
	holder.modulate.a = 0.0
	var tw := holder.create_tween()
	tw.tween_property(holder, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.2)
	tw.tween_property(holder, "modulate:a", 0.0, 0.3)
	tw.tween_callback(holder.queue_free)
