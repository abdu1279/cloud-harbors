extends Node2D

const WORLD_W := 3200.0
const GROUND_Y := 580.0

var _region: Dictionary
var _hero_pos := Vector2(140, 500)
var _hero_vel := Vector2.ZERO
var _facing: int = 1
var _on_ground: bool = false
var _air_jumps: int = 1
var _hp: int = 120
var _max_hp: int = 120
var _invuln: float = 0.0
var _attack_timer: float = 0.0
var _heavy_cd: float = 0.0
var _dodge_timer: float = 0.0
var _dodge_cd: float = 0.0
var _combo_step: int = 0
var _anim_t: float = 0.0
var _cam_x: float = 0.0

var _move_left := false
var _move_right := false
var _move_up := false
var _paused := false
var _finished := false

var _bg_tex: Texture2D
var _hero_tex: Texture2D
var _platforms: Array = []
var _ladders: Array = []
var _enemies: Array = []
var _chests: Array = []
var _npc_pos := Vector2(360, 520)
var _npc_talked := false
var _particles: Array = []
var _slashes: Array = []

var _hud_layer: CanvasLayer
var _hp_bar: ProgressBar
var _boss_box: PanelContainer
var _boss_bar: ProgressBar
var _boss_lbl: Label
var _banner_lbl: Label
var _banner_t: float = 0.0
var _dialog_panel: PanelContainer
var _dialog_lbl: Label
var _end_panel: PanelContainer
var _end_title: Label
var _end_body: Label
var _pause_panel: PanelContainer

func _ready() -> void:
	var idx: int = clampi(GameData.current_region_id - 1, 0, GameData.regions.size() - 1)
	_region = GameData.regions[idx]
	_bg_tex = load(_region["art"])
	_hero_tex = load("res://assets/art/hero.png")
	_max_hp = GameData.get_hero_max_hp()
	_hp = _max_hp
	_build_level_layout(GameData.current_region_id)
	_build_hud_and_controls()
	_show_banner("المنطقة %d: %s — اهزم %s!" % [GameData.current_region_id, _region["name"], _region["boss"]])

func _build_level_layout(rid: int) -> void:
	# Varied multi-tier platforms, secret upper chest ledges, and climbable vines per region
	_platforms = [
		Rect2(0, GROUND_Y, 920, 160),
		Rect2(1040, GROUND_Y, 980, 160),
		Rect2(2140, GROUND_Y, 1060, 160),
		Rect2(620, 460, 210, 28),
		Rect2(900, 390, 200, 28),
		Rect2(1260, 440, 240, 28),
		Rect2(1580, 340, 260, 28),
		Rect2(1980, 480, 180, 28),
		Rect2(2460, 430, 220, 28)
	]
	_ladders = [
		Rect2(1540, 340, 42, 240)
	]
	_chests = [
		{"pos": Vector2(990, 355), "opened": false, "gold": 65 + rid * 20},
		{"pos": Vector2(1700, 305), "opened": false, "gold": 95 + rid * 25}
	]
	var scale := 1.0 + (rid - 1) * 0.28
	_enemies = [
		{"pos": Vector2(780, 520), "min_x": 620.0, "max_x": 880.0, "hp": int(55 * scale), "max_hp": int(55 * scale), "dmg": int(10 * scale), "spd": 95.0, "boss": false, "dir": -1, "cd": 0.0, "flash": 0.0},
		{"pos": Vector2(1380, 520), "min_x": 1120.0, "max_x": 1680.0, "hp": int(75 * scale), "max_hp": int(75 * scale), "dmg": int(13 * scale), "spd": 120.0, "boss": false, "dir": -1, "cd": 0.0, "flash": 0.0},
		{"pos": Vector2(1820, 520), "min_x": 1520.0, "max_x": 1960.0, "hp": int(90 * scale), "max_hp": int(90 * scale), "dmg": int(15 * scale), "spd": 105.0, "boss": false, "dir": -1, "cd": 0.0, "flash": 0.0},
		{"pos": Vector2(2820, 488), "min_x": 2240.0, "max_x": 3040.0, "hp": int(240 * scale), "max_hp": int(240 * scale), "dmg": int(22 * scale), "spd": 115.0, "boss": true, "dir": -1, "cd": 0.0, "flash": 0.0}
	]
	for i in range(24):
		_particles.append({
			"pos": Vector2(randf() * WORLD_W, 80.0 + randf() * 440.0),
			"vel": Vector2(-12.0 + randf() * 24.0, -8.0 - randf() * 14.0),
			"size": 2.0 + randf() * 3.0
		})

func _show_banner(txt: String) -> void:
	_banner_lbl.text = txt
	_banner_lbl.visible = true
	_banner_t = 3.2

func _trigger_jump() -> void:
	if _paused or _finished:
		return
	if _on_ground:
		_hero_vel.y = -585.0
		_on_ground = false
		AudioManager.play_sfx("jump")
	elif _air_jumps > 0:
		_air_jumps -= 1
		_hero_vel.y = -530.0
		AudioManager.play_sfx("jump")

func _trigger_attack(heavy: bool) -> void:
	if _paused or _finished:
		return
	if heavy and _heavy_cd > 0.0:
		return
	if not heavy and _attack_timer > 0.05:
		return
	_attack_timer = 0.28 if heavy else 0.20
	if heavy:
		_heavy_cd = 2.6
		AudioManager.play_sfx("heavy")
	else:
		_combo_step = (_combo_step + 1) % 3
		AudioManager.play_sfx("slash")

	var dmg := GameData.get_hero_attack() * (2 if heavy else 1)
	var reach := 125.0 if heavy else 88.0
	_slashes.append({"pos": _hero_pos + Vector2(_facing * 42.0, -24.0), "r": reach * 0.65, "life": 0.22, "heavy": heavy})

	for e in _enemies:
		if int(e["hp"]) <= 0:
			continue
		var d: Vector2 = e["pos"] - _hero_pos
		if d.length() <= reach and (d.x * _facing >= -24.0 or heavy):
			e["hp"] = int(e["hp"]) - dmg
			e["flash"] = 0.16
			AudioManager.play_sfx("hit")
			if int(e["hp"]) <= 0 and bool(e["boss"]):
				_on_victory()

func _trigger_dodge() -> void:
	if _paused or _finished or _dodge_cd > 0.0:
		return
	_dodge_timer = 0.22
	_dodge_cd = 1.0
	_invuln = maxf(_invuln, 0.32)
	_hero_vel.x = _facing * 520.0
	AudioManager.play_sfx("dodge")

func _trigger_interact() -> void:
	if _paused or _finished:
		return
	if _hero_pos.distance_to(_npc_pos) < 95.0:
		_npc_talked = true
		_dialog_lbl.text = "حارس المرفأ: «مرحبًا يا ريّان! استكشف المنصات العليا للعثور على الصناديق المخفية، واستعد لمواجهة %s في نهاية الطريق!»" % _region["boss"]
		_dialog_panel.visible = true
		AudioManager.play_sfx("ui_click")
		return
	for ch in _chests:
		if not bool(ch["opened"]) and _hero_pos.distance_to(ch["pos"]) < 85.0:
			ch["opened"] = true
			var g: int = int(ch["gold"])
			GameData.gold += g
			GameData.cloud_shards += 3
			GameData.save_game()
			AudioManager.play_sfx("chest")
			_show_banner("صندوق كنز! +%d ذهب و +3 شظايا غيم" % g)

func _physics_process(delta: float) -> void:
	if _paused or _finished:
		return
	_anim_t += delta
	if _invuln > 0.0: _invuln -= delta
	if _attack_timer > 0.0: _attack_timer -= delta
	if _heavy_cd > 0.0: _heavy_cd -= delta
	if _dodge_timer > 0.0: _dodge_timer -= delta
	if _dodge_cd > 0.0: _dodge_cd -= delta
	if _banner_t > 0.0:
		_banner_t -= delta
		if _banner_t <= 0.0:
			_banner_lbl.visible = false

	# Keyboard support alongside mobile touch
	var dir := 0.0
	if _move_left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): dir -= 1.0
	if _move_right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir += 1.0
	if Input.is_key_pressed(KEY_SPACE): _trigger_jump()

	if _dodge_timer <= 0.0:
		_hero_vel.x = move_toward(_hero_vel.x, dir * 300.0, 2100.0 * delta)
	if absf(dir) > 0.1:
		_facing = 1 if dir > 0 else -1

	# Climb ladders
	var on_ladder := false
	for lad: Rect2 in _ladders:
		if lad.has_point(_hero_pos + Vector2(0, -20)):
			if _move_up or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				on_ladder = true
				_hero_vel.y = -220.0
				_air_jumps = 1

	if not on_ladder:
		_hero_vel.y = minf(840.0, _hero_vel.y + 1380.0 * delta)

	_hero_pos.x = clampf(_hero_pos.x + _hero_vel.x * delta, 32.0, WORLD_W - 32.0)
	var prev_y := _hero_pos.y
	_hero_pos.y += _hero_vel.y * delta
	_on_ground = false

	for p: Rect2 in _platforms:
		if _hero_pos.x + 18.0 > p.position.x and _hero_pos.x - 18.0 < p.end.x:
			if _hero_vel.y >= 0.0 and prev_y <= p.position.y + 10.0 and _hero_pos.y >= p.position.y:
				_hero_pos.y = p.position.y
				_hero_vel.y = 0.0
				_on_ground = true
				_air_jumps = 1

	# Fall pit recovery
	if _hero_pos.y > 760.0:
		_damage_hero(20)
		_hero_pos = Vector2(maxf(120.0, _hero_pos.x - 180.0), 420.0)
		_hero_vel = Vector2.ZERO

	# Update enemies & boss HUD
	var boss_visible := false
	for e in _enemies:
		if int(e["hp"]) <= 0:
			continue
		if float(e["flash"]) > 0.0: e["flash"] = float(e["flash"]) - delta
		if float(e["cd"]) > 0.0: e["cd"] = float(e["cd"]) - delta
		var ep: Vector2 = e["pos"]
		var dist := ep.distance_to(_hero_pos)
		if bool(e["boss"]) and dist < 640.0:
			boss_visible = true
			_boss_bar.max_value = int(e["max_hp"])
			_boss_bar.value = int(e["hp"])
			_boss_lbl.text = "الزعيم: %s" % _region["boss"]
		if dist < 440.0:
			var step_dir := 1.0 if _hero_pos.x > ep.x else -1.0
			e["dir"] = int(step_dir)
			if dist > (72.0 if bool(e["boss"]) else 48.0):
				ep.x = clampf(ep.x + step_dir * float(e["spd"]) * delta, float(e["min_x"]), float(e["max_x"]))
			elif float(e["cd"]) <= 0.0:
				e["cd"] = 1.25 if bool(e["boss"]) else 1.4
				_damage_hero(int(e["dmg"]))
		else:
			ep.x += float(e["dir"]) * (float(e["spd"]) * 0.55) * delta
			if ep.x <= float(e["min_x"]): e["dir"] = 1
			elif ep.x >= float(e["max_x"]): e["dir"] = -1
		e["pos"] = ep

	_boss_box.visible = boss_visible

	# Ambient particles & slash effects
	for pt in _particles:
		pt["pos"] += pt["vel"] * delta
		if pt["pos"].y < 40.0:
			pt["pos"].y = 540.0
	for i in range(_slashes.size() - 1, -1, -1):
		_slashes[i]["life"] -= delta
		if _slashes[i]["life"] <= 0.0:
			_slashes.remove_at(i)

	var vp_w := get_viewport_rect().size.x
	var target_cam := clampf(_hero_pos.x - vp_w * 0.42, 0.0, maxf(0.0, WORLD_W - vp_w))
	_cam_x = lerpf(_cam_x, target_cam, clampf(delta * 7.5, 0.0, 1.0))
	_hp_bar.value = _hp
	queue_redraw()

func _damage_hero(dmg: int) -> void:
	if _invuln > 0.0 or _finished:
		return
	_invuln = 0.85
	_hp = maxi(0, _hp - dmg)
	AudioManager.play_sfx("hit")
	if _hp <= 0:
		_on_defeat()

func _on_victory() -> void:
	_finished = true
	var g: int = int(_region["reward_gold"])
	GameData.complete_region(GameData.current_region_id, g, 8)
	AudioManager.play_sfx("chest")
	_end_title.text = "انتصار عظيم!"
	_end_body.text = "طهّرت %s وهزمت %s!\nالمكافأة: +%d ذهب • +8 شظايا غيم • +1 بلورة نادرة" % [_region["name"], _region["boss"], g]
	_end_panel.visible = true

func _on_defeat() -> void:
	_finished = true
	_end_title.text = "سقط البطل في المعركة"
	_end_body.text = "عد إلى الجزيرة المركزية لترقية سلاحك ورفاقك أو حاول مجددًا!"
	_end_panel.visible = true

func _draw() -> void:
	var vp := get_viewport_rect().size
	var accent := Color(_region["accent"])

	# 1. Layered Parallax Hand-Painted Region Backdrop
	if _bg_tex:
		var bw := vp.y * (_bg_tex.get_width() / float(_bg_tex.get_height()))
		var px := -fmod(_cam_x * 0.25, bw)
		var x := px - bw
		while x < vp.x + bw:
			draw_texture_rect(_bg_tex, Rect2(x, 0, bw + 2, vp.y), false)
			x += bw

	# Subtle warm shadow gradient at bottom for platform readability
	draw_rect(Rect2(0, vp.y * 0.72, vp.x, vp.y * 0.28), Color(0.05, 0.09, 0.09, 0.42))

	# 2. World-space entities
	draw_set_transform(Vector2(-_cam_x, 0), 0.0, Vector2.ONE)

	# Climbable vines/ladders
	for lad: Rect2 in _ladders:
		draw_rect(lad, Color(0.18, 0.42, 0.26, 0.75))
		var y := lad.position.y + 16.0
		while y < lad.end.y:
			draw_line(Vector2(lad.position.x + 6, y), Vector2(lad.end.x - 6, y), Color("#E5B55C"), 3.0)
			y += 24.0

	# Stone & moss platforms
	for p: Rect2 in _platforms:
		draw_rect(p, Color("#3A352C"))
		draw_rect(Rect2(p.position.x, p.position.y, p.size.x, 8), accent.lerp(Color("#4E8B57"), 0.5))

	# NPC Guide
	draw_circle(_npc_pos + Vector2(0, -26), 16, Color("#E5B55C"))
	draw_rect(Rect2(_npc_pos.x - 14, _npc_pos.y - 12, 28, 36), Color("#2CA6A4"))

	# Treasure Chests
	for ch in _chests:
		var cp: Vector2 = ch["pos"]
		var col := Color("#55605E") if bool(ch["opened"]) else Color("#D4A359")
		draw_rect(Rect2(cp.x - 20, cp.y - 12, 40, 26), col)
		draw_rect(Rect2(cp.x - 20, cp.y - 12, 40, 7), Color("#FFF1C2") if not bool(ch["opened"]) else Color("#3A4040"))

	# Enemies & Boss
	for e in _enemies:
		if int(e["hp"]) <= 0: continue
		var ep: Vector2 = e["pos"]
		var is_b: bool = bool(e["boss"])
		var r := 44.0 if is_b else 24.0
		var body_c := Color.WHITE if float(e["flash"]) > 0.0 else (Color("#7B2C3B") if is_b else Color("#3B4D5E"))
		draw_circle(ep + Vector2(0, -r), r, body_c)
		draw_arc(ep + Vector2(0, -r), r, 0, TAU, 24, Color("#E5B55C") if is_b else Color("#D96B4F"), 3.0)
		if not is_b:
			var pct := float(e["hp"]) / maxf(1.0, float(e["max_hp"]))
			draw_rect(Rect2(ep.x - 24, ep.y - r * 2 - 12, 48, 5), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(ep.x - 24, ep.y - r * 2 - 12, 48 * pct, 5), Color("#E85D4A"))

	# Companion Follower Aura
	var comp_col := Color(GameData.companions[GameData.active_companion_id]["color"])
	var comp_pos := _hero_pos + Vector2(-_facing * 46.0, -56.0 + sin(_anim_t * 4.0) * 7.0)
	draw_circle(comp_pos, 14.0, comp_col.lerp(Color.WHITE, 0.25))
	draw_circle(comp_pos, 22.0, Color(comp_col.r, comp_col.g, comp_col.b, 0.22))

	# Hand-Painted Main Hero Sprite with dynamic bob/flip
	if _hero_tex and (_invuln <= 0.0 or int(_anim_t * 16) % 2 == 0):
		var bob := absf(sin(_anim_t * 11.0)) * 4.0 if absf(_hero_vel.x) > 25.0 and _on_ground else sin(_anim_t * 3.0) * 1.8
		var h_h := 92.0
		var h_w := h_h * (_hero_tex.get_width() / float(_hero_tex.get_height()))
		var sx := float(_facing)
		draw_set_transform(Vector2(-_cam_x + _hero_pos.x, _hero_pos.y - bob), 0.0, Vector2(sx, 1.0))
		draw_texture_rect(_hero_tex, Rect2(-h_w * 0.5, -h_h + 4, h_w, h_h), false)
		draw_set_transform(Vector2(-_cam_x, 0), 0.0, Vector2.ONE)

	# Sword Slashes
	for sl in _slashes:
		var col := Color("#FFE082") if bool(sl["heavy"]) else Color("#80DEEA")
		draw_arc(sl["pos"], float(sl["r"]), -1.2, 1.2, 16, col, 6.0)

	# Ambient Sunlight / Leaf Motes
	for pt in _particles:
		draw_circle(pt["pos"], float(pt["size"]), Color(1.0, 0.95, 0.78, 0.55))

func _build_hud_and_controls() -> void:
	_hud_layer = CanvasLayer.new()
	add_child(_hud_layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_layer.add_child(root)

	# Top HUD Bar
	var top := HBoxContainer.new()
	top.layout_direction = Control.LAYOUT_DIRECTION_RTL
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18; top.offset_right = -18; top.offset_top = 12; top.offset_bottom = 60
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)

	_hp_bar = ProgressBar.new()
	_hp_bar.max_value = _max_hp; _hp_bar.value = _hp
	_hp_bar.custom_minimum_size = Vector2(220, 26)
	top.add_child(_hp_bar)

	var r_lbl := Label.new()
	r_lbl.text = "%s — %s" % [_region["name"], _region["subtitle"]]
	r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	r_lbl.add_theme_font_size_override("font_size", 18)
	top.add_child(r_lbl)

	var pause_btn := Button.new()
	pause_btn.text = "إيقاف"
	UITheme.style_button(pause_btn, Color("#1D393B"), UITheme.COL_GOLD)
	pause_btn.pressed.connect(func():
		_paused = true
		_pause_panel.visible = true
	)
	top.add_child(pause_btn)

	# Boss Health Bar
	_boss_box = PanelContainer.new()
	_boss_box.visible = false
	_boss_box.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_CORAL, Color(0.14, 0.08, 0.1, 0.9), 12))
	_boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_box.offset_left = -220; _boss_box.offset_right = 220; _boss_box.offset_top = 66; _boss_box.offset_bottom = 122
	root.add_child(_boss_box)
	var bvb := VBoxContainer.new()
	_boss_box.add_child(bvb)
	_boss_lbl = Label.new()
	_boss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	bvb.add_child(_boss_lbl)
	_boss_bar = ProgressBar.new()
	_boss_bar.custom_minimum_size = Vector2(380, 18)
	bvb.add_child(_boss_bar)

	# Banner Notification
	_banner_lbl = Label.new()
	_banner_lbl.visible = false
	_banner_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner_lbl.offset_left = -320; _banner_lbl.offset_right = 320; _banner_lbl.offset_top = 128; _banner_lbl.offset_bottom = 166
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.add_theme_font_size_override("font_size", 20)
	_banner_lbl.add_theme_color_override("font_color", Color("#FFF3CD"))
	root.add_child(_banner_lbl)

	# Physical LTR Mobile Touch Controls (Left: Movement, Right: Combat & Jump)
	var sc := GameData.control_scale
	var left_pad := HBoxContainer.new()
	left_pad.layout_direction = Control.LAYOUT_DIRECTION_LTR
	left_pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_pad.offset_left = 24; left_pad.offset_bottom = -22; left_pad.offset_top = -22 - 76 * sc
	left_pad.add_theme_constant_override("separation", 10)
	root.add_child(left_pad)

	_make_hold_btn(left_pad, "◀", Vector2(76, 70) * sc, func(d): _move_left = d)
	_make_hold_btn(left_pad, "▲", Vector2(62, 62) * sc, func(d): _move_up = d)
	_make_hold_btn(left_pad, "▶", Vector2(76, 70) * sc, func(d): _move_right = d)

	var right_pad := HBoxContainer.new()
	right_pad.layout_direction = Control.LAYOUT_DIRECTION_LTR
	right_pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_pad.offset_right = -24; right_pad.offset_left = -24 - 360 * sc
	right_pad.offset_bottom = -22; right_pad.offset_top = -22 - 78 * sc
	right_pad.alignment = BoxContainer.ALIGNMENT_END
	right_pad.add_theme_constant_override("separation", 10)
	root.add_child(right_pad)

	_make_tap_btn(right_pad, "تفاعل", Vector2(64, 64) * sc, UITheme.COL_TURQUOISE, _trigger_interact)
	_make_tap_btn(right_pad, "تفادي", Vector2(64, 64) * sc, Color("#4A5D6E"), _trigger_dodge)
	_make_tap_btn(right_pad, "قوي", Vector2(68, 68) * sc, Color("#8B5CF6"), func(): _trigger_attack(true))
	_make_tap_btn(right_pad, "هجوم", Vector2(74, 74) * sc, UITheme.COL_CORAL, func(): _trigger_attack(false))
	_make_tap_btn(right_pad, "قفز", Vector2(82, 82) * sc, UITheme.COL_FOREST, _trigger_jump)

	# NPC Dialog Panel
	_dialog_panel = _make_center_modal(root, Vector2(560, 180))
	var dvb := VBoxContainer.new(); _dialog_panel.add_child(dvb)
	_dialog_lbl = Label.new(); _dialog_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialog_lbl.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	dvb.add_child(_dialog_lbl)
	var dok := Button.new(); dok.text = "متابعة"; UITheme.style_button(dok, UITheme.COL_FOREST, UITheme.COL_GOLD)
	dok.pressed.connect(func(): _dialog_panel.visible = false)
	dvb.add_child(dok)

	# Pause Panel
	_pause_panel = _make_center_modal(root, Vector2(360, 240))
	var pvb := VBoxContainer.new(); pvb.add_theme_constant_override("separation", 10); _pause_panel.add_child(pvb)
	var pt := Label.new(); pt.text = "إيقاف مؤقت"; pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pt.add_theme_font_size_override("font_size", 24); pt.add_theme_color_override("font_color", UITheme.COL_GOLD)
	pvb.add_child(pt)
	var res := Button.new(); res.text = "استئناف"; UITheme.style_button(res, UITheme.COL_FOREST, UITheme.COL_GOLD)
	res.pressed.connect(func(): _paused = false; _pause_panel.visible = false)
	pvb.add_child(res)
	var ret := Button.new(); ret.text = "العودة للجزيرة المركزية"; UITheme.style_button(ret, UITheme.COL_CORAL, UITheme.COL_GOLD)
	ret.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/CentralIsland.tscn"))
	pvb.add_child(ret)

	# Victory / Defeat Panel
	_end_panel = _make_center_modal(root, Vector2(460, 250))
	var evb := VBoxContainer.new(); evb.add_theme_constant_override("separation", 12); _end_panel.add_child(evb)
	_end_title = Label.new(); _end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title.add_theme_font_size_override("font_size", 28); _end_title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	evb.add_child(_end_title)
	_end_body = Label.new(); _end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _end_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_body.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	evb.add_child(_end_body)
	var ebtn := Button.new(); ebtn.text = "العودة إلى الجزيرة المركزية"; UITheme.style_button(ebtn, UITheme.COL_FOREST, UITheme.COL_GOLD)
	ebtn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/CentralIsland.tscn"))
	evb.add_child(ebtn)

func _make_center_modal(parent: Control, sz: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.visible = false
	p.layout_direction = Control.LAYOUT_DIRECTION_RTL
	p.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.15, 0.95), 18))
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -sz.x * 0.5; p.offset_right = sz.x * 0.5; p.offset_top = -sz.y * 0.5; p.offset_bottom = sz.y * 0.5
	parent.add_child(p)
	return p

func _make_hold_btn(parent: HBoxContainer, txt: String, sz: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt; b.custom_minimum_size = sz
	UITheme.style_button(b, Color(0.11, 0.21, 0.22, 0.85), UITheme.COL_GOLD)
	b.button_down.connect(func(): cb.call(true))
	b.button_up.connect(func(): cb.call(false))
	parent.add_child(b)

func _make_tap_btn(parent: HBoxContainer, txt: String, sz: Vector2, col: Color, cb: Callable) -> void:
	var b := Button.new()
	b.text = txt; b.custom_minimum_size = sz
	UITheme.style_button(b, col, UITheme.COL_GOLD)
	b.button_down.connect(cb)
	parent.add_child(b)
