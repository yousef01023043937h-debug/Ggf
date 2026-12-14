class_name SplashScreen
## Cinematic first-launch intro: logo fades in, blue arrow paths draw
## themselves across the screen and converge on the logo, then the
## START button appears. Fully skippable via the skip button or a tap.

signal nav(target: String, params: Dictionary)

var _logo: Label
var _sub: Label
var _start_btn: Button
var _paths: Control
var _finished := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(AmbientArrows.new(18))

	_paths = _ArrowPaths.new()
	_paths.set_anchors_preset(Control.PRESET_FULL_RECT)
	_paths.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_paths)

	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_CENTER)
	center.custom_minimum_size = Vector2(600, 0)
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 8)
	center.position = Vector2(60, 480)
	add_child(center)

	_logo = UIKit.label(Loc.t("app_name"), 72)
	_logo.modulate.a = 0.0
	center.add_child(_logo)
	_sub = UIKit.label(Loc.t("app_subtitle"), 30, UIKit.SKY)
	_sub.modulate.a = 0.0
	center.add_child(_sub)

	_start_btn = UIKit.button(Loc.t("start_adventure"), _go, true, 30)
	_start_btn.modulate.a = 0.0
	_start_btn.visible = false
	var btn_wrap := CenterContainer.new()
	btn_wrap.add_child(_start_btn)
	center.add_child(btn_wrap)

	var skip_btn := UIKit.button(Loc.t("skip"), _go, false, 22)
	skip_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_btn.position = Vector2(720 - 160, 1480 - 110)
	add_child(skip_btn)

	# Cinematic sequence.
	var tw := create_tween()
	tw.tween_property(_paths, "progress", 1.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(_logo, "modulate:a", 1.0, 0.9).set_delay(0.5)
	tw.tween_property(_sub, "modulate:a", 1.0, 0.5)
	tw.tween_callback(func() -> void:
		_start_btn.visible = true
		var tw2 := create_tween()
		tw2.tween_property(_start_btn, "modulate:a", 1.0, 0.4))


func _go() -> void:
	if _finished:
		return
	_finished = true
	Save.set_value("intro_seen", true)
	nav.emit("tutorial", {})


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_go()


class _ArrowPaths extends Control:
	var progress := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if progress <= 0.0:
			return
		var w := size.x
		var h := size.y
		var col := UIKit.SKY
		col.a = 0.5
		# A few geometric arrow paths converging toward the center.
		var routes := [
			[Vector2(0.1, 0.15), Vector2(0.45, 0.15), Vector2(0.45, 0.4)],
			[Vector2(0.9, 0.2), Vector2(0.55, 0.2), Vector2(0.55, 0.4)],
			[Vector2(0.15, 0.85), Vector2(0.5, 0.85), Vector2(0.5, 0.6)],
			[Vector2(0.85, 0.8), Vector2(0.52, 0.8), Vector2(0.52, 0.6)],
		]
		for r in routes.size():
			var pts: Array = routes[r]
			var drawn := PackedVector2Array()
			var total := float(pts.size() - 1)
			var budget: float = clampf(progress * routes.size() - r, 0.0, 1.0) * total
			var whole := int(budget)
			for i in pts.size():
				var p: Vector2 = Vector2(pts[i].x * w, pts[i].y * h)
				if i <= whole:
					drawn.append(p)
				if i == whole and budget < total and i + 1 < pts.size():
					var frac := budget - float(whole)
					var nxt: Vector2 = Vector2(pts[i + 1].x * w, pts[i + 1].y * h)
					drawn.append(p.lerp(nxt, frac))
					break
			if drawn.size() >= 2:
				draw_polyline(drawn, col, 5.0, true)
				var a := drawn[drawn.size() - 2]
				var b := drawn[drawn.size() - 1]
				var dir := (b - a).normalized()
				if dir.length() > 0.01:
					var perp := Vector2(-dir.y, dir.x)
					draw_colored_polygon(PackedVector2Array([b, b - dir * 18 + perp * 10, b - dir * 18 - perp * 10]), col)
