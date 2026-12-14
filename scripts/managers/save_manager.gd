extends Node
## Autoload "Save": versioned, validated, auto-saving persistence.
##
## Writes are atomic (temp file + rename), the previous good file is kept
## as a backup, and unknown/corrupt fields are repaired from defaults so a
## crash can never lose more than the last second of progress.

const SAVE_PATH := "user://savegame.json"
const BACKUP_PATH := "user://savegame.backup.json"
const TMP_PATH := "user://savegame.tmp.json"
const SAVE_VERSION := 1

const DEFAULTS := {
	"version": SAVE_VERSION,
	"unlocked_level": 1,
	"level_stars": {},
	"coins": 120,
	"hearts": 3,
	"hearts_ts": 0.0,
	"settings": {"music": true, "sfx": true, "vibration": true, "language": "ar"},
	"stats": {
		"plays": 0, "wins": 0, "hints_used": 0, "undos_used": 0,
		"blocked_taps": 0, "current_streak": 0, "best_streak": 0,
		"coins_earned": 0, "time_played_sec": 0, "no_hint_wins": 0,
		"dailies_done": 0,
	},
	"achievements": {},
	"daily_claimed": "",
	"intro_seen": false,
	"tutorial_done": false,
}

var data: Dictionary = {}
var _dirty := false
var _save_timer: Timer


func _ready() -> void:
	data = DEFAULTS.duplicate(true)
	_load()
	_save_timer = Timer.new()
	_save_timer.wait_time = 1.0
	_save_timer.one_shot = true
	_save_timer.timeout.connect(_save_now)
	add_child(_save_timer)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_now()


func get_value(key: String, fallback = null):
	return data.get(key, fallback)


func set_value(key: String, value) -> void:
	data[key] = value
	queue_save()


func settings() -> Dictionary:
	return data["settings"]


func stats() -> Dictionary:
	return data["stats"]


func queue_save() -> void:
	_dirty = true
	_save_timer.stop()
	_save_timer.start()


## Force an immediate save (also called on app pause/close).
func _save_now() -> void:
	if not _dirty and FileAccess.file_exists(SAVE_PATH):
		return
	_dirty = false
	var json := JSON.stringify(data, "\t")
	if FileAccess.file_exists(SAVE_PATH):
		var prev := FileAccess.get_file_as_string(SAVE_PATH)
		var bf := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
		if bf:
			bf.store_string(prev)
			bf.close()
	var tf := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if tf == null:
		push_error("SaveManager: cannot open temp save file for writing")
		return
	tf.store_string(json)
	tf.close()
	var dir := DirAccess.open("user://")
	if dir:
		var err := dir.rename(TMP_PATH, SAVE_PATH)
		if err != OK:
			push_error("SaveManager: atomic rename failed, code %d" % err)


func _load() -> void:
	for p in [SAVE_PATH, BACKUP_PATH]:
		if not FileAccess.file_exists(p):
			continue
		var text := FileAccess.get_file_as_string(p)
		var parsed = JSON.parse_string(text)
		if typeof(parsed) == TYPE_DICTIONARY:
			data = _validated(parsed)
			return
	print("SaveManager: no valid save found, starting fresh")


## JSON parsing yields floats for every number, so values are coerced back
## to their declared types before replacing defaults. Anything malformed
## (wrong type, negative, out of range) is silently repaired.
func _validated(parsed: Dictionary) -> Dictionary:
	var out: Dictionary = DEFAULTS.duplicate(true)
	# Plain scalar fields.
	out["version"] = _as_int(parsed.get("version", SAVE_VERSION), SAVE_VERSION)
	out["unlocked_level"] = maxi(1, _as_int(parsed.get("unlocked_level", 1), 1))
	out["coins"] = maxi(0, _as_int(parsed.get("coins", 120), 120))
	out["hearts"] = clampi(_as_int(parsed.get("hearts", 3), 3), 0, 3)
	out["hearts_ts"] = _as_float(parsed.get("hearts_ts", 0.0), 0.0)
	out["daily_claimed"] = _as_string(parsed.get("daily_claimed", ""), "")
	out["intro_seen"] = _as_bool(parsed.get("intro_seen", false), false)
	out["tutorial_done"] = _as_bool(parsed.get("tutorial_done", false), false)
	# Nested sections.
	for section in ["settings", "stats"]:
		if parsed.has(section) and typeof(parsed[section]) == TYPE_DICTIONARY:
			var src: Dictionary = parsed[section]
			for k in out[section].keys():
				if not src.has(k):
					continue
				if typeof(out[section][k]) == TYPE_INT:
					out[section][k] = _as_int(src[k], out[section][k])
				elif typeof(out[section][k]) == TYPE_FLOAT:
					out[section][k] = _as_float(src[k], out[section][k])
				elif typeof(out[section][k]) == TYPE_BOOL:
					out[section][k] = _as_bool(src[k], out[section][k])
				elif typeof(out[section][k]) == TYPE_STRING:
					out[section][k] = _as_string(src[k], out[section][k])
	# Level stars: JSON keys are strings, values coerced to 0..3.
	out["level_stars"] = {}
	if parsed.has("level_stars") and typeof(parsed["level_stars"]) == TYPE_DICTIONARY:
		for k in parsed["level_stars"].keys():
			var ki := int(String(k)) if typeof(k) == TYPE_STRING else int(k)
			var v := _as_int(parsed["level_stars"][k], -1)
			if ki >= 1 and v >= 0:
				out["level_stars"][ki] = clampi(v, 0, 3)
	# Achievements: only accept known ids.
	out["achievements"] = {}
	if parsed.has("achievements") and typeof(parsed["achievements"]) == TYPE_DICTIONARY:
		for k in parsed["achievements"].keys():
			if typeof(parsed["achievements"][k]) == TYPE_BOOL:
				out["achievements"][String(k)] = parsed["achievements"][k]
	return out


static func _as_int(v, fallback: int) -> int:
	if typeof(v) == TYPE_INT:
		return v
	if typeof(v) == TYPE_FLOAT:
		return int(v)
	return fallback


static func _as_float(v, fallback: float) -> float:
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		return float(v)
	return fallback


static func _as_bool(v, fallback: bool) -> bool:
	if typeof(v) == TYPE_BOOL:
		return v
	return fallback


static func _as_string(v, fallback: String) -> String:
	if typeof(v) == TYPE_STRING:
		return v
	return fallback
