extends Node
## Autoload "Game": progression, economy, hearts, streaks, achievements.
##
## All state lives in Save; this node holds the rules. Hearts regenerate
## over time, blocked taps cost a heart every third mistake, and rewards
## never gate access to core levels.

signal coins_changed(coins: int)
signal hearts_changed(hearts: int)
signal achievement_unlocked(ach_id: String)

const MAX_HEARTS := 3
const HEART_REGEN_SEC := 1200.0  # one heart per 20 minutes
const HINT_COST := 25
const REFILL_COST := 50
const UNDO_COST := 5
const DAILY_REWARD := 40

const ACHIEVEMENTS: Array = [
	{"id": "first_win", "stat": "wins", "goal": 1},
	{"id": "wins_10", "stat": "wins", "goal": 10},
	{"id": "wins_100", "stat": "wins", "goal": 100},
	{"id": "wins_1000", "stat": "wins", "goal": 1000},
	{"id": "stars_50", "stat": "stars_total", "goal": 50},
	{"id": "stars_500", "stat": "stars_total", "goal": 500},
	{"id": "streak_7", "stat": "best_streak", "goal": 7},
	{"id": "no_hint_10", "stat": "no_hint_wins", "goal": 10},
	{"id": "daily_1", "stat": "dailies_done", "goal": 1},
	{"id": "level_1000", "stat": "max_level", "goal": 1000},
	{"id": "level_100000", "stat": "max_level", "goal": 100000},
]


# ---------- Economy ----------

func coins() -> int:
	return int(Save.get_value("coins", 0))


func add_coins(amount: int) -> void:
	Save.set_value("coins", coins() + amount)
	var s: Dictionary = Save.stats()
	s["coins_earned"] = int(s["coins_earned"]) + maxi(0, amount)
	Save.queue_save()
	coins_changed.emit(coins())


func spend_coins(amount: int) -> bool:
	if coins() < amount:
		return false
	Save.set_value("coins", coins() - amount)
	coins_changed.emit(coins())
	return true


# ---------- Hearts ----------

## Hearts with passive regeneration applied.
func hearts() -> int:
	var h := int(Save.get_value("hearts", 3))
	if h >= MAX_HEARTS:
		return h
	var ts := float(Save.get_value("hearts_ts", 0.0))
	var now := Time.get_unix_time_from_system()
	if ts <= 0.0:
		ts = now
		Save.set_value("hearts_ts", now)
	var elapsed := now - ts
	var regen := int(elapsed / HEART_REGEN_SEC)
	if regen > 0:
		h = mini(MAX_HEARTS, h + regen)
		Save.set_value("hearts", h)
		Save.set_value("hearts_ts", ts + regen * HEART_REGEN_SEC)
	return h


## Seconds until the next heart regenerates (0 when full).
func seconds_to_next_heart() -> float:
	if hearts() >= MAX_HEARTS:
		return 0.0
	var ts := float(Save.get_value("hearts_ts", 0.0))
	var now := Time.get_unix_time_from_system()
	return maxf(0.0, HEART_REGEN_SEC - (now - ts))


func spend_heart() -> bool:
	if hearts() <= 0:
		return false
	Save.set_value("hearts", hearts() - 1)
	if hearts() == MAX_HEARTS - 1:
		Save.set_value("hearts_ts", Time.get_unix_time_from_system())
	hearts_changed.emit(hearts())
	return true


func refill_hearts_with_coins() -> bool:
	if not spend_coins(REFILL_COST):
		return false
	Save.set_value("hearts", MAX_HEARTS)
	hearts_changed.emit(hearts())
	return true


# ---------- Progression ----------

func unlocked_level() -> int:
	return int(Save.get_value("unlocked_level", 1))


func stars_for_level(level: int) -> int:
	var stars: Dictionary = Save.get_value("level_stars", {})
	return int(stars.get(level, 0))


func total_stars() -> int:
	var total := 0
	var stars: Dictionary = Save.get_value("level_stars", {})
	for k in stars:
		total += int(stars[k])
	return total


## Register the start of a level attempt.
func register_play() -> void:
	var s: Dictionary = Save.stats()
	s["plays"] = int(s["plays"]) + 1
	Save.queue_save()


func register_blocked_tap() -> void:
	var s: Dictionary = Save.stats()
	s["blocked_taps"] = int(s["blocked_taps"]) + 1
	Save.queue_save()


func register_hint() -> void:
	var s: Dictionary = Save.stats()
	s["hints_used"] = int(s["hints_used"]) + 1
	Save.queue_save()


func register_undo() -> void:
	var s: Dictionary = Save.stats()
	s["undos_used"] = int(s["undos_used"]) + 1
	Save.queue_save()


func add_play_time(delta: float) -> void:
	var s: Dictionary = Save.stats()
	s["time_played_sec"] = float(s["time_played_sec"]) + delta


## Called on victory. Returns reward info for the victory screen.
func complete_level(level: int, stars: int, hints_used: int, daily := false) -> Dictionary:
	var s: Dictionary = Save.stats()
	s["wins"] = int(s["wins"]) + 1
	s["current_streak"] = int(s["current_streak"]) + 1
	s["best_streak"] = maxi(int(s["best_streak"]), int(s["current_streak"]))
	if hints_used == 0:
		s["no_hint_wins"] = int(s["no_hint_wins"]) + 1
	var old_stars := stars_for_level(level)
	if stars > old_stars:
		var all_stars: Dictionary = Save.get_value("level_stars", {})
		all_stars[level] = stars
		Save.set_value("level_stars", all_stars)
	if not daily:
		Save.set_value("unlocked_level", maxi(unlocked_level(), level + 1))
	var reward := 5 * stars
	var streak: int = s["current_streak"]
	var streak_bonus := mini(streak, 10) * 2
	if daily:
		reward += DAILY_REWARD
		s["dailies_done"] = int(s["dailies_done"]) + 1
	add_coins(reward + streak_bonus)
	check_achievements()
	return {
		"stars": stars,
		"coins": reward + streak_bonus,
		"streak_bonus": streak_bonus,
		"new_best": stars > old_stars,
	}


## Called on defeat (out of hearts). Breaks the win streak.
func register_defeat() -> void:
	var s: Dictionary = Save.stats()
	s["current_streak"] = 0
	Save.queue_save()


# ---------- Daily challenge ----------

func today_code() -> String:
	var d := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


func daily_seed() -> int:
	var d := Time.get_datetime_dict_from_system()
	var code := int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])
	var h := (code * 2654435761) % 2147483647
	if h <= 0:
		h += 2147483646
	return h


func daily_available() -> bool:
	return String(Save.get_value("daily_claimed", "")) != today_code()


func claim_daily() -> void:
	Save.set_value("daily_claimed", today_code())


# ---------- Achievements ----------

func achievement_unlocked_ids() -> Dictionary:
	return Save.get_value("achievements", {})


func _stat_value(stat: String) -> int:
	match stat:
		"wins":
			return int(Save.stats()["wins"])
		"best_streak":
			return int(Save.stats()["best_streak"])
		"no_hint_wins":
			return int(Save.stats()["no_hint_wins"])
		"dailies_done":
			return int(Save.stats()["dailies_done"])
		"stars_total":
			return total_stars()
		"max_level":
			return unlocked_level()
	return 0


func check_achievements() -> void:
	var unlocked: Dictionary = Save.get_value("achievements", {})
	for a in ACHIEVEMENTS:
		var id := String(a["id"])
		if unlocked.has(id) and unlocked[id]:
			continue
		if _stat_value(String(a["stat"])) >= int(a["goal"]):
			unlocked[id] = true
			Save.set_value("achievements", unlocked)
			achievement_unlocked.emit(id)


func reset_all_progress() -> void:
	Save.data = Save.DEFAULTS.duplicate(true)
	Save.queue_save()
	coins_changed.emit(coins())
	hearts_changed.emit(hearts())
