class_name VectorIcons
## Hand-drawn vector icons (no emoji, no font dependencies on Android).
##
## Each icon is a lightweight Control that paints itself in _draw(), so
## icons scale crisply at any DPI. Colors come from UIKit.

class IconDot extends Control:
	var kind: String
	var size_px: float
	var color: Color
	var filled: bool

	func _init(k: String, s: float, c: Color, f: bool) -> void:
		kind = k
		size_px = s
		color = c
		filled = f
		custom_minimum_size = Vector2(s, s)
		size = Vector2(s, s)

	func _draw() -> void:
		var c := size_px * 0.5
		match kind:
			"heart":
				_draw_heart(c)
			"star":
				_draw_star(c)
			"coin":
				_draw_coin(c)
			"bulb":
				_draw_bulb(c)
			"gear":
				_draw_gear(c)
			"undo":
				_draw_undo(c)
			"restart":
				_draw_restart(c)
			"back":
				_draw_back(c)
			"plus":
				_draw_plus(c)
			_:
				draw_circle(Vector2(c, c), c * 0.6, color)

	func _draw_heart(c: float) -> void:
		var pts := PackedVector2Array()
		for i in 33:
			var t := TAU * i / 32.0
			var x := 16.0 * pow(sin(t), 3)
			var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
			pts.append(Vector2(c + x * size_px / 40.0, c + y * size_px / 40.0))
		if filled:
			var cols := PackedColorArray()
			cols.resize(pts.size())
			cols.fill(color)
			draw_colored_polygon(pts, color)
		else:
			draw_polyline(pts + PackedVector2Array([pts[0]]), color, maxf(1.5, size_px * 0.07), true)

	func _draw_star(c: float) -> void:
		var pts := PackedVector2Array()
		var outer := c * 0.92
		var inner := c * 0.38
		for i in 11:
			var ang := -PI / 2.0 + PI * i / 5.0
			var r := outer if i % 2 == 0 else inner
			pts.append(Vector2(c, c) + Vector2(cos(ang), sin(ang)) * r)
		if filled:
			var cols := PackedColorArray()
			cols.resize(pts.size())
			cols.fill(color)
			draw_colored_polygon(pts, color)
		else:
			draw_polyline(pts + PackedVector2Array([pts[0]]), color, maxf(1.5, size_px * 0.07), true)

	func _draw_coin(c: float) -> void:
		draw_circle(Vector2(c, c), c * 0.85, Color(0.95, 0.78, 0.25))
		draw_arc(Vector2(c, c), c * 0.85, 0, TAU, 40, Color(0.8, 0.6, 0.12), maxf(1.5, size_px * 0.06), true)
		draw_arc(Vector2(c, c), c * 0.5, 0, TAU, 32, Color(0.8, 0.6, 0.12), maxf(1.0, size_px * 0.05), true)

	func _draw_bulb(c: float) -> void:
		draw_arc(Vector2(c, c * 0.82), c * 0.55, -PI * 0.85, -PI * 0.15, 24, color, maxf(2.0, size_px * 0.08), true)
		draw_arc(Vector2(c, c * 0.82), c * 0.55, PI * 0.15, PI * 0.85, 24, color, maxf(2.0, size_px * 0.08), true)
		draw_line(Vector2(c - c * 0.35, c * 1.28), Vector2(c + c * 0.35, c * 1.28), color, maxf(2.0, size_px * 0.08))
		draw_line(Vector2(c - c * 0.22, c * 1.48), Vector2(c + c * 0.22, c * 1.48), color, maxf(2.0, size_px * 0.08))

	func _draw_gear(c: float) -> void:
		var teeth := 8
		for i in teeth:
			var ang := TAU * i / teeth
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(Vector2(c, c) + dir * c * 0.5, Vector2(c, c) + dir * c * 0.85, color, maxf(2.5, size_px * 0.12))
		draw_arc(Vector2(c, c), c * 0.55, 0, TAU, 32, color, maxf(2.5, size_px * 0.12), true)
		draw_circle(Vector2(c, c), c * 0.2, color)

	func _draw_undo(c: float) -> void:
		draw_arc(Vector2(c, c), c * 0.6, -PI * 0.4, PI * 0.9, 24, color, maxf(2.5, size_px * 0.1), true)
		var tip := Vector2(c, c) + Vector2(cos(-PI * 0.4), sin(-PI * 0.4)) * c * 0.6
		draw_polygon(PackedVector2Array([tip, tip + Vector2(c * 0.28, -c * 0.05), tip + Vector2(c * 0.1, -c * 0.3)]), PackedColorArray([color, color, color]))

	func _draw_restart(c: float) -> void:
		draw_arc(Vector2(c, c), c * 0.6, PI * 0.6, PI * 1.9, 24, color, maxf(2.5, size_px * 0.1), true)
		var ang := PI * 1.9
		var tip := Vector2(c, c) + Vector2(cos(ang), sin(ang)) * c * 0.6
		draw_polygon(PackedVector2Array([tip, tip + Vector2(-c * 0.28, c * 0.05), tip + Vector2(-c * 0.02, c * 0.32)]), PackedColorArray([color, color, color]))

	func _draw_back(c: float) -> void:
		var m := size_px * 0.28
		draw_polyline(PackedVector2Array([Vector2(c + m * 0.5, m), Vector2(c - m * 0.5, c), Vector2(c + m * 0.5, size_px - m)]), color, maxf(2.5, size_px * 0.11), true)

	func _draw_plus(c: float) -> void:
		draw_line(Vector2(c, c * 0.25), Vector2(c, c * 1.75), color, maxf(2.5, size_px * 0.12))
		draw_line(Vector2(c * 0.25, c), Vector2(c * 1.75, c), color, maxf(2.5, size_px * 0.12))


static func heart(size: float, filled: bool, color := Color("e8394a")) -> Control:
	return IconDot.new("heart", size, color, filled)


static func star(size: float, filled: bool, color := Color("f5b301")) -> Control:
	return IconDot.new("star", size, color, filled)


static func coin(size: float) -> Control:
	return IconDot.new("coin", size, Color.WHITE, true)


static func bulb(size: float, color := Color("2ea8f0")) -> Control:
	return IconDot.new("bulb", size, color, true)


static func gear(size: float, color := Color("2ea8f0")) -> Control:
	return IconDot.new("gear", size, color, true)


static func undo(size: float, color := Color("2ea8f0")) -> Control:
	return IconDot.new("undo", size, color, true)


static func restart(size: float, color := Color("2ea8f0")) -> Control:
	return IconDot.new("restart", size, color, true)


static func back(size: float, color := Color("1b2a4a")) -> Control:
	return IconDot.new("back", size, color, true)


static func plus(size: float, color := Color("1b2a4a")) -> Control:
	return IconDot.new("plus", size, color, true)
