class_name AmbientArrows
## Decorative background layer: slow drifting outline arrows, used behind
## menus and the intro. Purely visual, input-blind.

var _items: Array = []
var _time := 0.0


func _init(count: int = 14) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in count:
		_items.append({
			"x": fmod(i * 0.618, 1.0),
			"y": fmod(i * 0.381, 1.0),
			"d": i % 4,
			"speed": 0.02 + 0.015 * fmod(i * 0.73, 1.0),
			"scale": 0.5 + 0.5 * fmod(i * 0.47, 1.0),
		})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0 or h <= 0:
		return
	for it in _items:
		var p: Dictionary = it
		var px := fmod(float(p["x"]) + _time * float(p["speed"]) * 0.1, 1.0)
		var py := fmod(float(p["y"]) + _time * float(p["speed"]), 1.0)
		var pos := Vector2(px * w, py * h)
		var s := 14.0 * float(p["scale"])
		_draw_arrow(pos, int(p["d"]), s, Color(0.11, 0.16, 0.29, 0.05))


func _draw_arrow(pos: Vector2, d: int, s: float, color: Color) -> void:
	var dir: Vector2 = LevelGenerator.DIRS[d]
	var perp := Vector2(-dir.y, dir.x)
	var tip := pos + dir * s
	var base := pos - dir * s * 0.4
	var pts := PackedVector2Array([
		tip,
		base + perp * s * 0.6,
		base + perp * s * 0.25,
		base - perp * s * 0.25,
		base - perp * s * 0.6,
	])
	draw_polyline(pts + PackedVector2Array([tip]), color, 2.0, true)
