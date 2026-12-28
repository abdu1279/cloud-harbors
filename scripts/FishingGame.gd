extends Control

# Genuine playable timing-based Treasure Fishing Minigame
enum State { IDLE, WAITING_BITE, REELING }

var _state: int = State.IDLE
var _spot_id: int = 1
var _wait_timer: float = 0.0
var _active_fish: Dictionary = {}

# Timing reel bar (0.0 .. 1.0)
var _zone_pos: float = 0.45
var _zone_vel: float = 0.0
var _fish_pos: float = 0.5
var _fish_target: float = 0.5
var _fish_move_t: float = 0.0
var _catch_progress: float = 0.30
var _holding_reel: bool = false

var _info_lbl: Label
var _status_lbl: Label
var _action_btn: Button
var _book_panel: PanelContainer
var _book_vb: VBoxContainer
var _bar_canvas: Control

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	_build_ui()
	_refresh_info()

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/art/fishing_dock.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Top Bar
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.15, 0.17, 0.90), 12))
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16; top.offset_right = -16; top.offset_top = 12; top.offset_bottom = 70
	add_child(top)
	var thb := HBoxContainer.new(); thb.add_theme_constant_override("separation", 12); top.add_child(thb)

	var title := Label.new(); title.text = "مرفأ الصيد — صيد الكنوز"
	title.add_theme_font_size_override("font_size", 22); title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	thb.add_child(title)

	_info_lbl = Label.new(); _info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_lbl.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	thb.add_child(_info_lbl)

	var book_btn := Button.new(); book_btn.text = "كتاب الصيد"
	UITheme.style_button(book_btn, UITheme.COL_TURQUOISE, UITheme.COL_GOLD)
	book_btn.pressed.connect(_open_book)
	thb.add_child(book_btn)

	var sell_btn := Button.new(); sell_btn.text = "بيع الكل"
	UITheme.style_button(sell_btn, UITheme.COL_CORAL, UITheme.COL_GOLD)
	sell_btn.pressed.connect(func():
		var g := GameData.sell_all_fish()
		if g > 0:
			AudioManager.play_sfx("chest")
			_status_lbl.text = "بعت صيدك مقابل +%d ذهب!" % g
		else:
			_status_lbl.text = "لا توجد أسماك للبيع حاليًا."
		_refresh_info()
	)
	thb.add_child(sell_btn)

	var back := Button.new(); back.text = "الجزيرة"
	UITheme.style_button(back, Color("#1D393B"), UITheme.COL_GOLD)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/CentralIsland.tscn"))
	thb.add_child(back)

	# Fishing Locations Row
	var spots_hb := HBoxContainer.new()
	spots_hb.set_anchors_preset(Control.PRESET_TOP_WIDE)
	spots_hb.offset_left = 24; spots_hb.offset_right = -24; spots_hb.offset_top = 80; spots_hb.offset_bottom = 126
	spots_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	spots_hb.add_theme_constant_override("separation", 8)
	add_child(spots_hb)

	for sp in GameData.fishing_spots:
		var sid: int = int(sp["id"])
		var sb := Button.new()
		var unlocked: bool = GameData.unlocked_fishing_spots.has(sid)
		sb.text = sp["name"] if unlocked else "%s (%d ذهب)" % [sp["name"], int(sp["cost"])]
		UITheme.style_button(sb, UITheme.COL_FOREST if sid == _spot_id else Color("#1D393B"), UITheme.COL_GOLD)
		sb.pressed.connect(func():
			if GameData.unlocked_fishing_spots.has(sid):
				_spot_id = sid
				_status_lbl.text = "انتقلت إلى: %s" % sp["name"]
			elif GameData.gold >= int(sp["cost"]):
				GameData.gold -= int(sp["cost"])
				GameData.unlocked_fishing_spots.append(sid)
				_spot_id = sid
				AudioManager.play_sfx("chest")
				GameData.save_game()
				get_tree().reload_current_scene()
		)
		spots_hb.add_child(sb)

	# Center Interactive Timing Minigame Panel
	var center_card := PanelContainer.new()
	center_card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.15, 0.17, 0.88), 20))
	center_card.set_anchors_preset(Control.PRESET_CENTER)
	center_card.offset_left = -310; center_card.offset_right = 310; center_card.offset_top = -110; center_card.offset_bottom = 180
	add_child(center_card)

	var cvb := VBoxContainer.new(); cvb.alignment = BoxContainer.ALIGNMENT_CENTER; cvb.add_theme_constant_override("separation", 12)
	center_card.add_child(cvb)

	_status_lbl = Label.new()
	_status_lbl.text = "اضغط «رمي الصنارة» لبدء الصيد!"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 20)
	_status_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	cvb.add_child(_status_lbl)

	# Custom-drawn Timing Reel Bar
	_bar_canvas = Control.new()
	_bar_canvas.custom_minimum_size = Vector2(540, 86)
	_bar_canvas.draw.connect(_draw_fishing_bar)
	cvb.add_child(_bar_canvas)

	_action_btn = Button.new()
	_action_btn.text = "رمي الصنارة"
	_action_btn.custom_minimum_size = Vector2(280, 56)
	UITheme.style_button(_action_btn, UITheme.COL_CORAL, UITheme.COL_GOLD)
	_action_btn.button_down.connect(_on_action_down)
	_action_btn.button_up.connect(func(): _holding_reel = false)
	cvb.add_child(_action_btn)

	# Fishing Collection Book Modal
	_book_panel = PanelContainer.new()
	_book_panel.visible = false
	_book_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.16, 0.96), 18))
	_book_panel.set_anchors_preset(Control.PRESET_CENTER)
	_book_panel.offset_left = -360; _book_panel.offset_right = 360; _book_panel.offset_top = -220; _book_panel.offset_bottom = 220
	add_child(_book_panel)
	var bvb := VBoxContainer.new(); _book_panel.add_child(bvb)
	var bh := HBoxContainer.new(); bvb.add_child(bh)
	var bl := Label.new(); bl.text = "كتاب الصيد والكنوز"; bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bl.add_theme_font_size_override("font_size", 22); bl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	bh.add_child(bl)
	var bx := Button.new(); bx.text = "إغلاق"; UITheme.style_button(bx, Color("#7A2E2E"), UITheme.COL_CORAL)
	bx.pressed.connect(func(): _book_panel.visible = false); bh.add_child(bx)
	var bsc := ScrollContainer.new(); bsc.size_flags_vertical = Control.SIZE_EXPAND_FILL; bvb.add_child(bsc)
	_book_vb = VBoxContainer.new(); _book_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bsc.add_child(_book_vb)

func _refresh_info() -> void:
	var total_caught := 0
	for k in GameData.fish_inventory.keys():
		total_caught += int(GameData.fish_inventory[k])
	_info_lbl.text = "الذهب: %d | الصنارة Lv.%d | الصيد بالحقيبة: %d | المكتشف: %d/%d" % [
		GameData.gold, GameData.rod_level, total_caught, GameData.discovered_fish.size(), GameData.fish_catalog.size()
	]

func _on_action_down() -> void:
	if _state == State.IDLE:
		_state = State.WAITING_BITE
		_wait_timer = 1.0 + randf() * 1.4
		_status_lbl.text = "تم رمي الصنارة… انتظر حركة العوّامة!"
		_action_btn.text = "بانتظار السمكة..."
		AudioManager.play_sfx("splash")
	elif _state == State.REELING:
		_holding_reel = true

func _process(delta: float) -> void:
	if _state == State.WAITING_BITE:
		_wait_timer -= delta
		if _wait_timer <= 0.0:
			_start_reeling()
	elif _state == State.REELING:
		var zone_half := 0.11 + GameData.rod_level * 0.018
		_zone_vel += (2.4 if _holding_reel else -2.1) * delta
		_zone_vel = clampf(_zone_vel, -1.1, 1.1)
		_zone_pos = clampf(_zone_pos + _zone_vel * delta, zone_half, 1.0 - zone_half)

		_fish_move_t -= delta
		if _fish_move_t <= 0.0:
			_fish_move_t = 0.55 + randf() * 0.65
			_fish_target = 0.12 + randf() * 0.76
		var f_spd := 0.55 * float(_active_fish.get("speed", 1.0))
		_fish_pos = move_toward(_fish_pos, _fish_target, f_spd * delta)

		if absf(_fish_pos - _zone_pos) <= zone_half:
			_catch_progress = minf(1.0, _catch_progress + 0.34 * delta)
		else:
			_catch_progress = maxf(0.0, _catch_progress - 0.18 * delta)

		if _catch_progress >= 1.0:
			GameData.add_fish_catch(_active_fish["id"])
			AudioManager.play_sfx("catch")
			_status_lbl.text = "أحسنت! اصطدت: %s (%s) — القيمة %d ذهب!" % [
				_active_fish["name"], _active_fish["rarity"], int(round(int(_active_fish["value"]) * GameData.get_fish_sell_multiplier()))
			]
			_state = State.IDLE
			_holding_reel = false
			_action_btn.text = "رمي الصنارة مجددًا"
			_refresh_info()
		elif _catch_progress <= 0.0:
			_status_lbl.text = "أفلتت السمكة! حاول إبقاءها داخل المنطقة الخضراء."
			_state = State.IDLE
			_holding_reel = false
			_action_btn.text = "رمي الصنارة مجددًا"
	_bar_canvas.queue_redraw()

func _start_reeling() -> void:
	_state = State.REELING
	var idx := mini(GameData.fish_catalog.size() - 1, randi() % GameData.fish_catalog.size())
	if _spot_id >= 3 and randf() < 0.45:
		idx = maxi(idx, 4)
	_active_fish = GameData.fish_catalog[idx]
	_catch_progress = 0.34
	_zone_pos = 0.5
	_zone_vel = 0.0
	_fish_pos = 0.5
	_status_lbl.text = "سمكة تشد الخيط! اضغط باستمرار لإبقائها داخل الشريط الأخضر!"
	_action_btn.text = "اضغط باستمرار لسحب الخيط!"
	AudioManager.play_sfx("splash")

func _draw_fishing_bar() -> void:
	var s := _bar_canvas.size
	var bar := Rect2(20, 12, s.x - 40, 30)
	_bar_canvas.draw_rect(bar, Color("#132A2E"))
	var zone_half := 0.11 + GameData.rod_level * 0.018
	var zx := bar.position.x + (_zone_pos - zone_half) * bar.size.x
	var zw := zone_half * 2.0 * bar.size.x
	_bar_canvas.draw_rect(Rect2(zx, bar.position.y, zw, bar.size.y), Color(0.2, 0.75, 0.48, 0.72))
	var fx := bar.position.x + _fish_pos * bar.size.x
	_bar_canvas.draw_circle(Vector2(fx, bar.position.y + 15), 11, Color("#E5B55C"))

	# Catch Progress Bar underneath
	var pbar := Rect2(20, 54, s.x - 40, 16)
	_bar_canvas.draw_rect(pbar, Color(0, 0, 0, 0.6))
	_bar_canvas.draw_rect(Rect2(pbar.position.x, pbar.position.y, pbar.size.x * _catch_progress, pbar.size.y), Color("#2CA6A4"))

func _open_book() -> void:
	for ch in _book_vb.get_children(): ch.queue_free()
	for f in GameData.fish_catalog:
		var fid: String = f["id"]
		var disc: bool = GameData.discovered_fish.has(fid)
		var cnt: int = int(GameData.fish_inventory.get(fid, 0))
		var lbl := Label.new()
		lbl.text = "%s (%s) — القيمة: %d ذهب | لديك: %d" % [f["name"], f["rarity"], int(f["value"]), cnt] if disc else "؟؟؟ (لم تُكتشف بعد)"
		lbl.add_theme_color_override("font_color", UITheme.COL_SANDSTONE if disc else Color(0.5, 0.5, 0.5))
		_book_vb.add_child(lbl)
	_book_panel.visible = true
