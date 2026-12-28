extends Node

signal data_changed

const SAVE_PATH := "user://cloud_harbors_save.json"

var gold: int = 240
var cloud_shards: int = 12
var rare_crystals: int = 4
var current_region_id: int = 1
var unlocked_regions: Array = [1]
var completed_regions: Array = []
var active_companion_id: String = "sifan"

var hero_level: int = 1
var weapon_level: int = 1
var rod_level: int = 1
var bait_count: Dictionary = {"worm": 8, "shrimp": 3, "golden_lure": 1}
var selected_bait: String = "worm"
var unlocked_fishing_spots: Array = [1]

var sfx_volume: float = 0.85
var music_volume: float = 0.65
var control_scale: float = 1.0

var companions: Dictionary = {
	"sifan": {
		"name": "سيفان — سيّاف الريح",
		"role": "سيّاف سريع بهجمات متتابعة",
		"ability": "إعصار النصل السريع",
		"unlocked": true,
		"level": 1,
		"cost": 0,
		"atk_bonus": 14,
		"def_bonus": 6,
		"color": "#38BDF8"
	},
	"lina": {
		"name": "لينا — رامية الأفق",
		"role": "رامية بعيدة المدى بسهام نافذة",
		"ability": "وابل سهام السماء",
		"unlocked": false,
		"level": 1,
		"cost": 300,
		"atk_bonus": 22,
		"def_bonus": 8,
		"color": "#22C55E"
	},
	"tariq": {
		"name": "طارق — حارس الصخر",
		"role": "حارس مدرّع بقدرات دفاعية وموجة صدمة",
		"ability": "درع الجبل المنيع",
		"unlocked": false,
		"level": 1,
		"cost": 480,
		"atk_bonus": 12,
		"def_bonus": 28,
		"color": "#F59E0B"
	},
	"noor": {
		"name": "نور — مستكشفة السحر",
		"role": "ساحرة بقدرات جماعية غامضة",
		"ability": "انفجار الغيم السحري",
		"unlocked": false,
		"level": 1,
		"cost": 720,
		"atk_bonus": 32,
		"def_bonus": 14,
		"color": "#A855F7"
	}
}

var island_buildings: Dictionary = {
	"hq": {"name": "مقر الأبطال", "desc": "يرفع صحة البطل +25 لكل مستوى", "level": 1, "max": 5, "cost": 160},
	"workshop": {"name": "ورشة الأسلحة", "desc": "ترفع ضرر السلاح +15% لكل مستوى", "level": 1, "max": 5, "cost": 180},
	"shop": {"name": "متجر الأدوات", "desc": "يفتح أدوات وطعوم الصيد النادرة", "level": 1, "max": 3, "cost": 200},
	"fishing_harbor": {"name": "مرفأ الصيد", "desc": "يرفع قيمة بيع الأسماك والكنوز +20%", "level": 1, "max": 5, "cost": 190},
	"training": {"name": "ساحة التدريب", "desc": "ترفع قوة الرفاق في القتال", "level": 0, "max": 5, "cost": 220},
	"gathering": {"name": "ساحة التجمع", "desc": "تمنح ذهبًا إضافيًا عند إتمام المهام", "level": 0, "max": 5, "cost": 250},
	"airship": {"name": "محطة السفن الهوائية", "desc": "تسهّل الرحلات للمناطق البعيدة وتفتح مكافآت", "level": 0, "max": 5, "cost": 320}
}

var regions: Array = [
	{"id": 1, "name": "المرفأ المنسي", "subtitle": "أرصفة السفن الهوائية الساحلية", "art": "res://assets/art/region_1.jpg", "boss": "قبطان القراصنة الحديدي", "reward_gold": 180, "accent": "#E87A5D"},
	{"id": 2, "name": "غابة الزمرد", "subtitle": "أشجار عتيقة وشلالات فيروزية", "art": "res://assets/art/region_2.jpg", "boss": "حارس الجذور القديمة", "reward_gold": 260, "accent": "#2E7D5B"},
	{"id": 3, "name": "الأطلال الطافية", "subtitle": "جزر حجرية معلّقة فوق الغيوم", "art": "res://assets/art/region_3.jpg", "boss": "عملاق الحجر الطافي", "reward_gold": 360, "accent": "#D4A359"},
	{"id": 4, "name": "الكهوف الغارقة", "subtitle": "بحيرات جوفية فيروزية وآثار غارقة", "art": "res://assets/art/region_4.jpg", "boss": "وحش الأعماق المتلألئ", "reward_gold": 480, "accent": "#2AA6A6"},
	{"id": 5, "name": "مدينة السماء القديمة", "subtitle": "قباب ذهبية وطواحين ريح فوق السحاب", "art": "res://assets/art/region_5.jpg", "boss": "حارس القبة الملكية", "reward_gold": 620, "accent": "#E0B454"},
	{"id": 6, "name": "جزر العواصف", "subtitle": "منارة قديمة وسط غيوم بنفسجية عاصفة", "art": "res://assets/art/region_6.jpg", "boss": "تنين العاصفة العتيق", "reward_gold": 850, "accent": "#8B6BB8"}
]

var fishing_spots: Array = [
	{"id": 1, "name": "رصيف المرفأ الهادئ", "cost": 0, "rare_bonus": 1.0},
	{"id": 2, "name": "بحيرة غابة الزمرد", "cost": 220, "rare_bonus": 1.35},
	{"id": 3, "name": "شلال الأطلال الطافية", "cost": 450, "rare_bonus": 1.75},
	{"id": 4, "name": "خليج العواصف العميق", "cost": 800, "rare_bonus": 2.3}
]

var fish_catalog: Array = [
	{"id": "sun_carp", "name": "سمك الشمس الذهبي", "rarity": "شائع", "value": 35, "speed": 1.0},
	{"id": "teal_trout", "name": "تروتة الفيروز", "rarity": "شائع", "value": 45, "speed": 1.15},
	{"id": "coral_snapper", "name": "سمك المرجان البرتقالي", "rarity": "شائع", "value": 55, "speed": 1.25},
	{"id": "cloud_eel", "name": "ثعبان الغيم الفضي", "rarity": "نادر", "value": 95, "speed": 1.45},
	{"id": "emerald_koi", "name": "كوي الزمرد الملكي", "rarity": "نادر", "value": 120, "speed": 1.55},
	{"id": "sky_manta", "name": "شيطان السماء الصغير", "rarity": "ملحمي", "value": 185, "speed": 1.75},
	{"id": "sunken_crown", "name": "كنز: تاج المرفأ الغارق", "rarity": "كنز نادر", "value": 280, "speed": 1.9},
	{"id": "ancient_compass", "name": "كنز: بوصلة السحاب الذهبية", "rarity": "كنز أسطوري", "value": 420, "speed": 2.1}
]

var fish_inventory: Dictionary = {} # fish_id -> count
var discovered_fish: Array = []
var completed_missions: Array = []

func _ready() -> void:
	load_game()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func get_hero_max_hp() -> int:
	var hq_lvl: int = int(island_buildings["hq"]["level"])
	var comp_def: int = int(companions[active_companion_id]["def_bonus"])
	return 110 + (hero_level - 1) * 18 + hq_lvl * 25 + comp_def

func get_hero_attack() -> int:
	var ws_lvl: int = int(island_buildings["workshop"]["level"])
	var comp_atk: int = int(companions[active_companion_id]["atk_bonus"])
	return int((20 + (hero_level - 1) * 5 + (weapon_level - 1) * 7 + comp_atk) * (1.0 + ws_lvl * 0.12))

func get_fish_sell_multiplier() -> float:
	var harbor_lvl: int = int(island_buildings["fishing_harbor"]["level"])
	return 1.0 + harbor_lvl * 0.2

func add_fish_catch(fish_id: String) -> void:
	fish_inventory[fish_id] = int(fish_inventory.get(fish_id, 0)) + 1
	if not discovered_fish.has(fish_id):
		discovered_fish.append(fish_id)
	save_game()
	data_changed.emit()

func sell_all_fish() -> int:
	var total := 0
	var mult := get_fish_sell_multiplier()
	for f in fish_catalog:
		var fid: String = f["id"]
		var cnt: int = int(fish_inventory.get(fid, 0))
		if cnt > 0:
			total += int(round(cnt * int(f["value"]) * mult))
			fish_inventory[fid] = 0
	if total > 0:
		gold += total
		save_game()
		data_changed.emit()
	return total

func complete_region(region_id: int, earned_gold: int, earned_shards: int) -> void:
	gold += earned_gold
	cloud_shards += earned_shards
	rare_crystals += 1
	if not completed_regions.has(region_id):
		completed_regions.append(region_id)
	var next_id := region_id + 1
	if next_id <= regions.size() and not unlocked_regions.has(next_id):
		unlocked_regions.append(next_id)
	save_game()
	data_changed.emit()

func reset_new_game() -> void:
	gold = 240
	cloud_shards = 12
	rare_crystals = 4
	current_region_id = 1
	unlocked_regions = [1]
	completed_regions = []
	active_companion_id = "sifan"
	hero_level = 1
	weapon_level = 1
	rod_level = 1
	bait_count = {"worm": 8, "shrimp": 3, "golden_lure": 1}
	unlocked_fishing_spots = [1]
	fish_inventory = {}
	discovered_fish = []
	completed_missions = []
	for cid in companions.keys():
		companions[cid]["unlocked"] = (cid == "sifan")
		companions[cid]["level"] = 1
	for bid in island_buildings.keys():
		island_buildings[bid]["level"] = 1 if bid in ["hq", "workshop", "shop", "fishing_harbor"] else 0
	save_game()
	data_changed.emit()

func save_game() -> void:
	var payload := {
		"gold": gold,
		"cloud_shards": cloud_shards,
		"rare_crystals": rare_crystals,
		"current_region_id": current_region_id,
		"unlocked_regions": unlocked_regions,
		"completed_regions": completed_regions,
		"active_companion_id": active_companion_id,
		"hero_level": hero_level,
		"weapon_level": weapon_level,
		"rod_level": rod_level,
		"bait_count": bait_count,
		"selected_bait": selected_bait,
		"unlocked_fishing_spots": unlocked_fishing_spots,
		"fish_inventory": fish_inventory,
		"discovered_fish": discovered_fish,
		"completed_missions": completed_missions,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
		"control_scale": control_scale,
		"companions_state": {},
		"buildings_state": {}
	}
	for cid in companions.keys():
		payload["companions_state"][cid] = {
			"unlocked": companions[cid]["unlocked"],
			"level": companions[cid]["level"]
		}
	for bid in island_buildings.keys():
		payload["buildings_state"][bid] = island_buildings[bid]["level"]
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(payload))
		file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	gold = int(parsed.get("gold", 240))
	cloud_shards = int(parsed.get("cloud_shards", 12))
	rare_crystals = int(parsed.get("rare_crystals", 4))
	current_region_id = int(parsed.get("current_region_id", 1))
	unlocked_regions = parsed.get("unlocked_regions", [1])
	completed_regions = parsed.get("completed_regions", [])
	active_companion_id = str(parsed.get("active_companion_id", "sifan"))
	hero_level = int(parsed.get("hero_level", 1))
	weapon_level = int(parsed.get("weapon_level", 1))
	rod_level = int(parsed.get("rod_level", 1))
	bait_count = parsed.get("bait_count", {"worm": 8, "shrimp": 3, "golden_lure": 1})
	selected_bait = str(parsed.get("selected_bait", "worm"))
	unlocked_fishing_spots = parsed.get("unlocked_fishing_spots", [1])
	fish_inventory = parsed.get("fish_inventory", {})
	discovered_fish = parsed.get("discovered_fish", [])
	completed_missions = parsed.get("completed_missions", [])
	sfx_volume = float(parsed.get("sfx_volume", 0.85))
	music_volume = float(parsed.get("music_volume", 0.65))
	control_scale = float(parsed.get("control_scale", 1.0))
	var cs: Dictionary = parsed.get("companions_state", {})
	for cid in cs.keys():
		if companions.has(cid):
			companions[cid]["unlocked"] = bool(cs[cid].get("unlocked", false))
			companions[cid]["level"] = int(cs[cid].get("level", 1))
	var bs: Dictionary = parsed.get("buildings_state", {})
	for bid in bs.keys():
		if island_buildings.has(bid):
			island_buildings[bid]["level"] = int(bs[bid])
