extends Control

var _stats_lbl: Label
var _modal_root: PanelContainer
var _modal_title: Label
var _modal_content: VBoxContainer
var _buildings_bar: HBoxContainer

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	_build_ui()
	_refresh_header()
	GameData.data_changed.connect(_refresh_header)

func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/art/central_island.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.15, 0.88), 12))
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 72
	add_child(top_bar)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 16)
	top_bar.add_child(thb)

	var hub_title := Label.new()
	hub_title.text = "الجزيرة المركزية — مرافئ الغيم"
	hub_title.add_theme_font_size_override("font_size", 22)
	hub_title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	thb.add_child(hub_title)

	_stats_lbl = Label.new()
	_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_lbl.add_theme_font_size_override("font_size", 16)
	_stats_lbl.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	thb.add_child(_stats_lbl)

	var home_btn := Button.new()
	home_btn.text = "القائمة"
	UITheme.style_button(home_btn, Color("#1D393B"), UITheme.COL_TURQUOISE)
	home_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	thb.add_child(home_btn)

	# Visual Island Evolution Banner (shows unlocked buildings on the island!)
	_buildings_bar = HBoxContainer.new()
	_buildings_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_buildings_bar.offset_left = 24
	_buildings_bar.offset_right = -24
	_buildings_bar.offset_top = -148
	_buildings_bar.offset_bottom = -96
	_buildings_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_buildings_bar.add_theme_constant_override("separation", 8)
	add_child(_buildings_bar)

	# Bottom Hub Action Dock
	var dock := PanelContainer.new()
	dock.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.15, 0.92), 16))
	dock.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dock.offset_left = 18
	dock.offset_right = -18
	dock.offset_top = -86
	dock.offset_bottom = -14
	add_child(dock)

	var dhb := HBoxContainer.new()
	dhb.alignment = BoxContainer.ALIGNMENT_CENTER
	dhb.add_theme_constant_override("separation", 10)
	dock.add_child(dhb)

	_add_dock_btn(dhb, "خريطة العالم (مغامرة)", UITheme.COL_CORAL, _open_world_map)
	_add_dock_btn(dhb, "مرفأ الصيد (صيد الكنوز)", UITheme.COL_TURQUOISE, func():
		get_tree().change_scene_to_file("res://scenes/FishingGame.tscn")
	)
	_add_dock_btn(dhb, "الأبطال والرفاق", UITheme.COL_FOREST, _open_companions)
	_add_dock_btn(dhb, "مباني الجزيرة", Color("#3B5249"), _open_buildings)
	_add_dock_btn(dhb, "المتجر والحقيبة", Color("#5A4329"), _open_shop)
	_add_dock_btn(dhb, "المهام", Color("#4A3B5C"), _open_missions)

	# Reusable Modal Drawer
	_modal_root = PanelContainer.new()
	_modal_root.visible = false
	_modal_root.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.16, 0.96), 20))
	_modal_root.set_anchors_preset(Control.PRESET_CENTER)
	_modal_root.offset_left = -430
	_modal_root.offset_right = 430
	_modal_root.offset_top = -250
	_modal_root.offset_bottom = 250
	add_child(_modal_root)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 10)
	_modal_root.add_child(mvb)

	var mhdr := HBoxContainer.new()
	mvb.add_child(mhdr)
	_modal_title = Label.new()
	_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_title.add_theme_font_size_override("font_size", 24)
	_modal_title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	mhdr.add_child(_modal_title)

	var xbtn := Button.new()
	xbtn.text = "إغلاق"
	UITheme.style_button(xbtn, Color("#7A2E2E"), UITheme.COL_CORAL)
	xbtn.pressed.connect(func(): _modal_root.visible = false)
	mhdr.add_child(xbtn)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mvb.add_child(sc)

	_modal_content = VBoxContainer.new()
	_modal_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_content.add_theme_constant_override("separation", 8)
	sc.add_child(_modal_content)

func _add_dock_btn(parent: HBoxContainer, label: String, col: Color, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 50)
	UITheme.style_button(b, col, UITheme.COL_GOLD)
	b.pressed.connect(cb)
	parent.add_child(b)

func _refresh_header() -> void:
	var comp_name: String = GameData.companions[GameData.active_companion_id]["name"]
	_stats_lbl.text = "الذهب: %d  |  شظايا الغيم: %d  |  بلورات: %d  |  البطل Lv.%d  |  الرفيق: %s" % [
		GameData.gold, GameData.cloud_shards, GameData.rare_crystals, GameData.hero_level, comp_name
	]
	for ch in _buildings_bar.get_children():
		ch.queue_free()
	for bid in GameData.island_buildings.keys():
		var b: Dictionary = GameData.island_buildings[bid]
		var lvl: int = int(b["level"])
		var pill := PanelContainer.new()
		pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(
			UITheme.COL_GOLD if lvl > 0 else Color(0.4, 0.4, 0.4, 0.5),
			Color(0.11, 0.22, 0.20, 0.85) if lvl > 0 else Color(0.1, 0.1, 0.1, 0.6),
			10
		))
		var l := Label.new()
		l.text = "%s (Lv.%d)" % [b["name"], lvl] if lvl > 0 else "%s (مغلق)" % b["name"]
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", UITheme.COL_SANDSTONE if lvl > 0 else Color(0.6, 0.6, 0.6))
		pill.add_child(l)
		_buildings_bar.add_child(pill)

func _open_modal(title: String) -> void:
	_modal_title.text = title
	for ch in _modal_content.get_children():
		ch.queue_free()
	_modal_root.visible = true

func _open_world_map() -> void:
	_open_modal("خريطة العالم — 6 مناطق للاستكشاف")
	for r in GameData.regions:
		var rid: int = int(r["id"])
		var unlocked: bool = GameData.unlocked_regions.has(rid)
		var done: bool = GameData.completed_regions.has(rid)
		var row := _make_row("%d. %s — %s\nالزعيم: %s | المكافأة: %d ذهب" % [
			rid, r["name"], r["subtitle"], r["boss"], int(r["reward_gold"])
		])
		var btn := Button.new()
		btn.text = "انطلق الآن" if unlocked else "مغلقة (أكمل المنطقة السابقة)"
		btn.disabled = not unlocked
		UITheme.style_button(btn, UITheme.COL_FOREST if done else UITheme.COL_CORAL, UITheme.COL_GOLD)
		btn.pressed.connect(func():
			GameData.current_region_id = rid
			GameData.save_game()
			get_tree().change_scene_to_file("res://scenes/AdventureLevel.tscn")
		)
		row.add_child(btn)

func _open_companions() -> void:
	_open_modal("البطل والرفاق والتطوير")
	# Hero & Weapon upgrade row
	var h_cost: int = 120 * GameData.hero_level
	var h_row := _make_row("البطل ريّان (Lv.%d) — الصحة: %d | الهجوم: %d\nالسلاح (نصل الريح Lv.%d)" % [
		GameData.hero_level, GameData.get_hero_max_hp(), GameData.get_hero_attack(), GameData.weapon_level
	])
	var h_btn := Button.new()
	h_btn.text = "ترقية البطل (%d ذهب)" % h_cost
	h_btn.disabled = GameData.gold < h_cost
	UITheme.style_button(h_btn, UITheme.COL_CORAL, UITheme.COL_GOLD)
	h_btn.pressed.connect(func():
		if GameData.gold >= h_cost:
			GameData.gold -= h_cost
			GameData.hero_level += 1
			GameData.weapon_level += 1
			AudioManager.play_sfx("chest")
			GameData.save_game()
			GameData.data_changed.emit()
			_open_companions()
	)
	h_row.add_child(h_btn)

	# 4 Unlockable Companions
	for cid in GameData.companions.keys():
		var c: Dictionary = GameData.companions[cid]
		var unlocked: bool = bool(c["unlocked"])
		var active: bool = GameData.active_companion_id == cid
		var row := _make_row("%s (Lv.%d)\n%s | القدرة: %s (+%d هجوم، +%d دفاع)" % [
			c["name"], int(c["level"]), c["role"], c["ability"], int(c["atk_bonus"]), int(c["def_bonus"])
		])
		if unlocked:
			var eq := Button.new()
			eq.text = "مرافق نشط" if active else "اختيار"
			eq.disabled = active
			UITheme.style_button(eq, UITheme.COL_TURQUOISE, UITheme.COL_GOLD)
			eq.pressed.connect(func():
				GameData.active_companion_id = cid
				GameData.save_game()
				GameData.data_changed.emit()
				_open_companions()
			)
			row.add_child(eq)

			var up_cost: int = 150 * int(c["level"])
			var up := Button.new()
			up.text = "ترقية (%d)" % up_cost
			up.disabled = GameData.gold < up_cost
			UITheme.style_button(up, UITheme.COL_FOREST, UITheme.COL_GOLD)
			up.pressed.connect(func():
				if GameData.gold >= up_cost:
					GameData.gold -= up_cost
					c["level"] = int(c["level"]) + 1
					c["atk_bonus"] = int(c["atk_bonus"]) + 6
					c["def_bonus"] = int(c["def_bonus"]) + 5
					AudioManager.play_sfx("chest")
					GameData.save_game()
					GameData.data_changed.emit()
					_open_companions()
			)
			row.add_child(up)
		else:
			var cost: int = int(c["cost"])
			var unl := Button.new()
			unl.text = "فتح (%d ذهب)" % cost
			unl.disabled = GameData.gold < cost
			UITheme.style_button(unl, UITheme.COL_CORAL, UITheme.COL_GOLD)
			unl.pressed.connect(func():
				if GameData.gold >= cost:
					GameData.gold -= cost
					c["unlocked"] = true
					GameData.active_companion_id = cid
					AudioManager.play_sfx("chest")
					GameData.save_game()
					GameData.data_changed.emit()
					_open_companions()
			)
			row.add_child(unl)

func _open_buildings() -> void:
	_open_modal("تطوير مباني الجزيرة المركزية")
	for bid in GameData.island_buildings.keys():
		var b: Dictionary = GameData.island_buildings[bid]
		var lvl: int = int(b["level"])
		var mx: int = int(b["max"])
		var cost: int = int(b["cost"]) * (lvl + 1)
		var row := _make_row("%s (المستوى %d/%d)\n%s" % [b["name"], lvl, mx, b["desc"]])
		var btn := Button.new()
		btn.text = "الحد الأقصى" if lvl >= mx else ("بناء (%d)" % cost if lvl == 0 else "ترقية (%d)" % cost)
		btn.disabled = lvl >= mx or GameData.gold < cost
		UITheme.style_button(btn, UITheme.COL_FOREST, UITheme.COL_GOLD)
		btn.pressed.connect(func():
			if lvl < mx and GameData.gold >= cost:
				GameData.gold -= cost
				b["level"] = lvl + 1
				AudioManager.play_sfx("chest")
				GameData.save_game()
				GameData.data_changed.emit()
				_open_buildings()
		)
		row.add_child(btn)

func _open_shop() -> void:
	_open_modal("متجر الأدوات والحقيبة")
	var sell_row := _make_row("بيع جميع الأسماك والكنوز المصطادة (مضاعف المرفأ: ×%.1f)" % GameData.get_fish_sell_multiplier())
	var sell_btn := Button.new()
	sell_btn.text = "بيع الكل"
	UITheme.style_button(sell_btn, UITheme.COL_CORAL, UITheme.COL_GOLD)
	sell_btn.pressed.connect(func():
		var earned := GameData.sell_all_fish()
		if earned > 0:
			AudioManager.play_sfx("chest")
		_open_shop()
	)
	sell_row.add_child(sell_btn)

	var rod_cost: int = 160 * GameData.rod_level
	var rod_row := _make_row("صنارة الصيد (المستوى %d/5) — توسّع شريط التقاط الأسماك وتزيد الكنوز" % GameData.rod_level)
	var rod_btn := Button.new()
	rod_btn.text = "مكتمل" if GameData.rod_level >= 5 else "ترقية (%d ذهب)" % rod_cost
	rod_btn.disabled = GameData.rod_level >= 5 or GameData.gold < rod_cost
	UITheme.style_button(rod_btn, UITheme.COL_TURQUOISE, UITheme.COL_GOLD)
	rod_btn.pressed.connect(func():
		if GameData.rod_level < 5 and GameData.gold >= rod_cost:
			GameData.gold -= rod_cost
			GameData.rod_level += 1
			AudioManager.play_sfx("chest")
			GameData.save_game()
			GameData.data_changed.emit()
			_open_shop()
	)
	rod_row.add_child(rod_btn)

	for bait in [
		{"id": "worm", "name": "طعم الدود (×5)", "cost": 40},
		{"id": "shrimp", "name": "طعم الروبيان النادر (×5)", "cost": 95},
		{"id": "golden_lure", "name": "طعم الكنز الذهبي (×3)", "cost": 180}
	]:
		var bid: String = bait["id"]
		var row := _make_row("%s — المتوفر لديك: %d" % [bait["name"], int(GameData.bait_count.get(bid, 0))])
		var b := Button.new()
		b.text = "شراء (%d ذهب)" % int(bait["cost"])
		b.disabled = GameData.gold < int(bait["cost"])
		UITheme.style_button(b, UITheme.COL_FOREST, UITheme.COL_GOLD)
		b.pressed.connect(func():
			if GameData.gold >= int(bait["cost"]):
				GameData.gold -= int(bait["cost"])
				GameData.bait_count[bid] = int(GameData.bait_count.get(bid, 0)) + (3 if bid == "golden_lure" else 5)
				AudioManager.play_sfx("ui_click")
				GameData.save_game()
				GameData.data_changed.emit()
				_open_shop()
		)
		row.add_child(b)

func _open_missions() -> void:
	_open_modal("المهام والمكافآت")
	var list := [
		{"id": "m_r1", "title": "أكمل منطقة المرفأ المنسي", "done": GameData.completed_regions.has(1), "reward": 180},
		{"id": "m_fish", "title": "اكتشف 3 أنواع أسماك أو كنوز في مرفأ الصيد", "done": GameData.discovered_fish.size() >= 3, "reward": 200},
		{"id": "m_comp", "title": "افتح رفيقًا جديدًا لمساعدتك في القتال", "done": GameData.companions["lina"]["unlocked"] or GameData.companions["tariq"]["unlocked"] or GameData.companions["noor"]["unlocked"], "reward": 240},
		{"id": "m_r3", "title": "تغلّب على زعيم الأطلال الطافية", "done": GameData.completed_regions.has(3), "reward": 400}
	]
	for m in list:
		var mid: String = m["id"]
		var claimed: bool = GameData.completed_missions.has(mid)
		var row := _make_row("%s — المكافأة: %d ذهب" % [m["title"], int(m["reward"])])
		var btn := Button.new()
		btn.text = "تم الاستلام" if claimed else ("استلام المكافأة" if m["done"] else "قيد التنفيذ")
		btn.disabled = claimed or not m["done"]
		UITheme.style_button(btn, UITheme.COL_CORAL if (m["done"] and not claimed) else UITheme.COL_FOREST, UITheme.COL_GOLD)
		btn.pressed.connect(func():
			GameData.completed_missions.append(mid)
			GameData.gold += int(m["reward"])
			AudioManager.play_sfx("chest")
			GameData.save_game()
			GameData.data_changed.emit()
			_open_missions()
		)
		row.add_child(btn)

func _make_row(text: String) -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.85, 0.72, 0.45, 0.45), Color(0.12, 0.20, 0.21, 0.9), 12))
	_modal_content.add_child(p)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	p.add_child(hb)
	var l := Label.new()
	l.text = text
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	l.add_theme_font_size_override("font_size", 15)
	hb.add_child(l)
	return hb
