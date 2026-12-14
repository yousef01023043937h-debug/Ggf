extends Control
## Root node and screen router. Owns the background, instantiates one
## screen at a time, and wires every screen's `nav` signal. The save file
## decides whether a fresh player sees intro + tutorial or the menu.

const SCREENS := {
	"splash": preload("res://scripts/ui/splash_screen.gd"),
	"menu": preload("res://scripts/ui/main_menu.gd"),
	"levels": preload("res://scripts/ui/level_select.gd"),
	"game": preload("res://scripts/ui/gameplay.gd"),
	"tutorial": preload("res://scripts/ui/gameplay.gd"),
	"settings": preload("res://scripts/ui/settings_screen.gd"),
	"stats": preload("res://scripts/ui/stats_screen.gd"),
	"achievements": preload("res://scripts/ui/achievements_screen.gd"),
	"about": preload("res://scripts/ui/about_screen.gd"),
}

var _current: Control = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UIKit.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	Game.achievement_unlocked.connect(_on_achievement)
	if bool(Save.get_value("intro_seen", false)):
		if not bool(Save.get_value("tutorial_done", false)):
			nav_to("tutorial", {})
		else:
			nav_to("menu", {})
	else:
		nav_to("splash", {})


func nav_to(target: String, params: Dictionary = {}) -> void:
	if _current != null:
		_current.queue_free()
	var script: GDScript = SCREENS[target]
	var screen: Control = script.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Configure before add_child so _ready() sees the final params.
	if screen.has_method("setup"):
		if target == "tutorial":
			screen.setup({"tutorial": true})
		else:
			screen.setup(params)
	add_child(screen)
	if screen.has_signal("nav"):
		screen.nav.connect(nav_to)
	_current = screen


func _on_achievement(ach_id: String) -> void:
	Sound.play("coin")
	UIKit.toast(self, "%s %s" % [Loc.t("unlocked_ach"), ach_id], UIKit.STAR)
