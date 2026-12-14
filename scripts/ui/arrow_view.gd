class_name ArrowView
## One arrow piece: a rounded navy stroke with a solid head, drawn in a
## cell-sized Control. Handles its own exit, shake and hint animations.

const Gen := preload("res://scripts/core/level_generator.gd")

var index: int = -1
var direction: int = 0
var hint_glow := false
var _pulse := 0.0


func _init(idx: int, d: int) -> void:
	index = idx
	direction = d
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if hint_glow:
		_pulse += delta * 5.0
		queue_redraw()


func set_hint(on: bool) -> void:
	hint_glow = on
	_pulse = 0.0
	queue_redraw()


## Slide the arrow off along its direction, fading out, then free it.
func animate_exit(cell: Vector2, cell_px: float) -> void:
	set_meta("exiting", true)
	set_hint(false)
	var dir: Vector2 = Gen.DIRS[direction]
	var dist := maxf(size.x, size.y) * 2.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "position", cell + dir * dist, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "modulate:a", 0.0, 0.30).set_delay(0.04)
	tw.chain().tween_callback(queue_free)


## Quick horizontal shake when the exit path is blocked.
func shake() -> void:
	var base := position
	var amp := size.x * 0.06
	var tw := create_tween()
	for off in [-amp, amp, -amp * 0.6, amp * 0.6, 0.0]:
		tw.tween_property(self, "position:x", base.x + off, 0.045)


func _draw() -> void:
	var c := size * 0.5
	var s := size.x * 0.34
	var dir: Vector2 = Gen.DIRS[direction]
	var perp := Vector2(-dir.y, dir.x)
	var tip := c + dir * s
	var base := c - dir * s * 0.55
	var col := UIKit.SKY if hint_glow else UIKit.INK
	var width := size.x * 0.11
	if hint_glow:
		var glow := UIKit.SKY
		glow.a = 0.25 + 0.15 * sin(_pulse)
		draw_circle(c, s * 1.35, glow)
	# Shaft with rounded caps.
	draw_line(base - dir * s * 0.1, base + (tip - base) * 0.72, col, width, true)
	draw_circle(base - dir * s * 0.05, width * 0.5, col)
	# Solid triangular head.
	var head := tip - dir * s * 0.38
	draw_colored_polygon(PackedVector2Array([
		tip,
		head + perp * s * 0.34,
		head - perp * s * 0.34,
	]), col)
