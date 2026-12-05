extends RefCounted
## Persist progression, cosmetics, options. Never store in project directory.
const SAVE_PATH = "user://princess_tooth_puller_save.json"
# Instance override is used only by isolated automated save tests.
var save_path: String = SAVE_PATH
const COSTS = [0, 35, 75, 120]
const COSTUME_NAMES = ["کلاسیک", "بهاری", "طلایی", "ستاره‌ای"]
const TRAIL_COSTS = [0, 55, 90, 130]
const TRAIL_NAMES = ["معمولی", "رنگین‌کمان", "ستاره‌ای", "یخی"]

var coins: int = 0
var unlocked_level: int = 0
var selected_costume: int = 0
var owned_costumes: Array[bool] = [true, false, false, false]
var best_stars: Array[int] = [0, 0, 0, 0, 0]
var best_rating: Array[int] = [0, 0, 0, 0, 0]
var mission_done: Array[bool] = [false, false, false, false, false]
var selected_trail: int = 0
var owned_trails: Array[bool] = [true,false,false,false]
var touch_left_handed: bool = false
var victories: int = 0
var music_enabled: bool = true
var effects_enabled: bool = true
var low_fx: bool = false
var difficulty: int = 1

func _valid_save_document(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var data: Variant = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		var document: Dictionary = data
		# Empty or unrelated documents should not overwrite valid progression.
		if document.has("coins") and document.has("unlocked_level"):
			return document
	return {}


func load_data() -> void:
	# Prefer the current save; fall back to last known good snapshot if corrupted.
	var data: Dictionary = _valid_save_document(save_path)
	if data.is_empty():
		data = _valid_save_document(save_path + ".bak")
	if data.is_empty():
		return
	coins = clampi(int(data.get("coins", 0)), 0, 10000000)
	unlocked_level = clampi(int(data.get("unlocked_level", 0)), 0, 4)
	selected_costume = clampi(int(data.get("selected_costume", 0)), 0, 3)
	victories = clampi(int(data.get("victories", 0)), 0, 1000000)
	music_enabled = bool(data.get("music", true))
	effects_enabled = bool(data.get("effects", true))
	low_fx = bool(data.get("low_fx", false))
	difficulty = clampi(int(data.get("difficulty", 1)), 0, 2)
	touch_left_handed = bool(data.get("touch_left_handed", false))
	selected_trail = clampi(int(data.get("selected_trail", 0)), 0, 3)
	var saved_trails: Variant = data.get("owned_trails", [])
	if saved_trails is Array:
		for i in range(1, mini(4, saved_trails.size())):
			owned_trails[i] = bool(saved_trails[i])
	if not owned_trails[selected_trail]:
		selected_trail = 0
	var saved_rating: Variant = data.get("best_rating", [])
	if saved_rating is Array:
		for i in range(mini(5, saved_rating.size())):
			best_rating[i] = clampi(int(saved_rating[i]), 0, 3)
	var saved_missions: Variant = data.get("mission_done", [])
	if saved_missions is Array:
		for i in range(mini(5, saved_missions.size())):
			mission_done[i] = bool(saved_missions[i])
	var saved_owned: Variant = data.get("owned_costumes", [])
	if saved_owned is Array:
		for i in range(1, mini(4, saved_owned.size())):
			owned_costumes[i] = bool(saved_owned[i])
	if not owned_costumes[selected_costume]:
		selected_costume = 0
	var saved_best: Variant = data.get("best_stars", [])
	if saved_best is Array:
		for i in range(mini(5, saved_best.size())):
			best_stars[i] = clampi(int(saved_best[i]), 0, 5)

func save_data() -> void:
	var data := {
		"version": 2,
		"coins": coins,
		"unlocked_level": unlocked_level,
		"selected_costume": selected_costume,
		"owned_costumes": owned_costumes,
		"best_stars": best_stars,
		"best_rating": best_rating,
		"mission_done": mission_done,
		"owned_trails": owned_trails,
		"selected_trail": selected_trail,
		"touch_left_handed": touch_left_handed,
		"victories": victories,
		"music": music_enabled,
		"effects": effects_enabled,
		"low_fx": low_fx,
		"difficulty": difficulty
	}
	# Preserve a *valid* previous save before overwriting. Invalid current data
	# must never replace an older valid .bak recovery snapshot.
	if not _valid_save_document(save_path).is_empty():
		var previous: FileAccess = FileAccess.open(save_path, FileAccess.READ)
		if previous != null:
			var old_text: String = previous.get_as_text()
			previous.close()
			var backup: FileAccess = FileAccess.open(save_path + ".bak", FileAccess.WRITE)
			if backup != null:
				backup.store_string(old_text)
				backup.flush()
				backup.close()
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data, "\t"))
		file.flush()
		file.close()


func earn(amount: int) -> void:
	coins += maxi(0, amount)
	save_data()

func buy_or_equip(costume_id: int) -> String:
	if costume_id < 0 or costume_id >= 4:
		return "لباس نامعتبر است."
	if owned_costumes[costume_id]:
		selected_costume = costume_id
		save_data()
		return "لباس %s انتخاب شد!" % COSTUME_NAMES[costume_id]
	if coins < COSTS[costume_id]:
		return "سکه کافی نداری! %d سکه لازم است." % COSTS[costume_id]
	coins -= COSTS[costume_id]
	owned_costumes[costume_id] = true
	selected_costume = costume_id
	save_data()
	return "لباس %s خریداری و انتخاب شد!" % COSTUME_NAMES[costume_id]

func buy_or_equip_trail(trail_id: int) -> String:
	if trail_id < 0 or trail_id >= TRAIL_COSTS.size():
		return "ردپا نامعتبر است."
	if owned_trails[trail_id]:
		selected_trail = trail_id
		save_data()
		return "ردپای %s انتخاب شد!" % TRAIL_NAMES[trail_id]
	if coins < TRAIL_COSTS[trail_id]:
		return "سکه کافی نداری! %d سکه لازم است." % TRAIL_COSTS[trail_id]
	coins -= TRAIL_COSTS[trail_id]
	owned_trails[trail_id] = true
	selected_trail = trail_id
	save_data()
	return "ردپای %s خریداری شد!" % TRAIL_NAMES[trail_id]


func complete_stage(level_index: int, stars: int, coins_collected: int, rating: int = 1, mission_met: bool = false) -> int:
	best_stars[level_index] = maxi(best_stars[level_index], stars)
	best_rating[level_index] = maxi(best_rating[level_index], clampi(rating, 1, 3))
	# Missions pay once, so replaying a chapter cannot farm the mission bonus.
	var reward: int = 25 + level_index * 10 + coins_collected + (rating - 1) * 8
	if mission_met and not mission_done[level_index]:
		mission_done[level_index] = true
		reward += 40
	coins += reward
	unlocked_level = maxi(unlocked_level, mini(4, level_index + 1))
	if level_index == 4:
		victories += 1
	save_data()
	return reward
