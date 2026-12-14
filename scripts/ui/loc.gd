class_name Loc
## Tiny localization layer: Arabic-first with optional English.
##
## All UI text goes through Loc.t(key). Arabic is the default language and
## the whole UI is laid out RTL when the active language is Arabic.

const LANGS: Array = ["ar", "en"]

const TR: Dictionary = {
	"app_name": {"ar": "لغز الأسهم", "en": "Arrow Puzzle"},
	"app_subtitle": {"ar": "المسار اللانهائي", "en": "The Infinite Path"},
	"start_adventure": {"ar": "ابدأ المغامرة", "en": "Start Adventure"},
	"skip": {"ar": "تخطي", "en": "Skip"},
	"play": {"ar": "العب", "en": "Play"},
	"levels": {"ar": "المراحل", "en": "Levels"},
	"daily": {"ar": "التحدي اليومي", "en": "Daily Challenge"},
	"settings": {"ar": "الإعدادات", "en": "Settings"},
	"stats": {"ar": "الإحصائيات", "en": "Statistics"},
	"achievements": {"ar": "الإنجازات", "en": "Achievements"},
	"about": {"ar": "عن اللعبة", "en": "About"},
	"continue_level": {"ar": "متابعة المرحلة %d", "en": "Continue Level %d"},
	"level": {"ar": "مرحلة %d", "en": "Level %d"},
	"difficulty": {"ar": "الصعوبة", "en": "Difficulty"},
	"music": {"ar": "الموسيقى", "en": "Music"},
	"sfx": {"ar": "المؤثرات الصوتية", "en": "Sound Effects"},
	"vibration": {"ar": "الاهتزاز", "en": "Vibration"},
	"language": {"ar": "اللغة", "en": "Language"},
	"replay_tutorial": {"ar": "التدريب", "en": "Tutorial"},
	"reset_progress": {"ar": "حذف التقدم", "en": "Reset Progress"},
	"reset_confirm": {"ar": "هل أنت متأكد؟ سيُحذف كل تقدمك.", "en": "Are you sure? All progress will be lost."},
	"yes": {"ar": "نعم", "en": "Yes"},
	"no": {"ar": "لا", "en": "No"},
	"on": {"ar": "مُفعّل", "en": "On"},
	"off": {"ar": "مُعطّل", "en": "Off"},
	"pause": {"ar": "إيقاف مؤقت", "en": "Pause"},
	"resume": {"ar": "استئناف", "en": "Resume"},
	"restart": {"ar": "إعادة", "en": "Restart"},
	"undo": {"ar": "تراجع", "en": "Undo"},
	"hint": {"ar": "تلميح", "en": "Hint"},
	"next_level": {"ar": "المرحلة التالية", "en": "Next Level"},
	"level_completed": {"ar": "اكتملت المرحلة!", "en": "Level Completed!"},
	"try_again": {"ar": "حاول مجددًا", "en": "Try Again"},
	"out_of_hearts": {"ar": "نفدت القلوب!", "en": "Out of Hearts!"},
	"refill_hearts": {"ar": "أعد ملء القلوب (%d)", "en": "Refill Hearts (%d)"},
	"not_enough_coins": {"ar": "العملات غير كافية", "en": "Not enough coins"},
	"no_hints_left": {"ar": "لا توجد عملات كافية للتلميح", "en": "Not enough coins for a hint"},
	"tap_arrow_hint": {"ar": "اضغط على السهم المضيء لإخراجه", "en": "Tap the glowing arrow to free it"},
	"moves": {"ar": "حركات", "en": "Moves"},
	"world": {"ar": "عالم %d", "en": "World %d"},
	"locked": {"ar": "مقفل", "en": "Locked"},
	"daily_done": {"ar": "أنجزت اليوم! ارجع غدًا", "en": "Done today! Come back tomorrow"},
	"daily_play": {"ar": "العب التحدي", "en": "Play Challenge"},
	"streak": {"ar": "سلسلة الفوز", "en": "Win Streak"},
	"best": {"ar": "الأفضل", "en": "Best"},
	"plays": {"ar": "مرات اللعب", "en": "Games Played"},
	"wins": {"ar": "انتصارات", "en": "Wins"},
	"hints_used": {"ar": "تلميحات مستخدمة", "en": "Hints Used"},
	"time_played": {"ar": "وقت اللعب", "en": "Time Played"},
	"coins_earned": {"ar": "عملات مكتسبة", "en": "Coins Earned"},
	"unlocked_ach": {"ar": "إنجاز جديد!", "en": "Achievement Unlocked!"},
	"tutorial_1": {"ar": "هذه الأسهم. لكل سهم اتجاه حركة.", "en": "These are arrows. Each one moves in its own direction."},
	"tutorial_2": {"ar": "اضغط على السهم عندما يكون طريقه خاليًا لإخراجه.", "en": "Tap an arrow when its path is clear to send it away."},
	"tutorial_3": {"ar": "هذا السهم محجوب! لا يمكن إخراجه الآن.", "en": "This arrow is blocked! It cannot leave yet."},
	"tutorial_4": {"ar": "أخرج السهم الذي يعترض طريقه أولًا.", "en": "Remove the arrow standing in its way first."},
	"tutorial_5": {"ar": "لوحة أصعب: رتّب حركاتك بعناية.", "en": "A harder board: plan your moves carefully."},
	"tutorial_6": {"ar": "اللمبة تعطيك تلميحًا لأفضل حركة.", "en": "The bulb gives you a hint for the best move."},
	"tutorial_7": {"ar": "الآن أنت: نظّف اللوحة كاملة بنفسك!", "en": "Now you: clear the whole board yourself!"},
	"tutorial_done": {"ar": "أحسنت! أنت جاهز للمغامرة.", "en": "Well done! You are ready for the adventure."},
	"free_path": {"ar": "الطريق خالي", "en": "Path is clear"},
	"blocked_path": {"ar": "الطريق محجوب", "en": "Path is blocked"},
	"tier_names": {"ar": ["تأسيس", "مبتدئ", "سهل متقدم", "متوسط", "متوسط متقدم", "صعب", "خبير", "متقدم جدًا", "محترف", "أسطوري"], "en": ["Foundation", "Beginner", "Easy+", "Medium", "Medium+", "Hard", "Expert", "Very Hard", "Pro", "Master"]},
	"about_body": {"ar": "لعبة ألغاز أسهم بملايين المراحل المولّدة إجرائيًا، كلها قابلة للحل مضمونًا. نظّف اللوحة بإخراج كل سهم في الاتجاه الصحيح.\n\nمع تحيات استوديو yousef01023043937h.", "en": "An arrow puzzle game with millions of procedurally generated levels, all guaranteed solvable. Clear the board by sending every arrow on its way.\n\nBrought to you by the yousef01023043937h studio."},
	"board_cleared": {"ar": "لوحة نظيفة!", "en": "Board cleared!"},
}


static func lang() -> String:
	return String(Save.settings().get("language", "ar"))


static func set_lang(code: String) -> void:
	if code in LANGS:
		Save.settings()["language"] = code
		Save.queue_save()


static func is_rtl() -> bool:
	return lang() == "ar"


static func t(key: String) -> String:
	var entry: Dictionary = TR.get(key, {})
	if entry.is_empty():
		return key
	return String(entry.get(lang(), entry.get("ar", key)))


static func t_list(key: String) -> Array:
	var entry: Dictionary = TR.get(key, {})
	var v = entry.get(lang(), entry.get("ar", []))
	return v if v is Array else []
