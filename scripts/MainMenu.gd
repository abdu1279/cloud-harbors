extends Control

var _settings_panel: PanelContainer

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	_build_ui()
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.75)

func _build_ui() -> void:
	# Hand-painted Forgotten Harbor backdrop
	var bg := TextureRect.new()
	bg.texture = load("res://assets/art/region_1.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Warm atmospheric scrim on right side for RTL menu readability
	var scrim := ColorRect.new()
	scrim.color = Color(0.06, 0.11, 0.12, 0.56)
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scrim)

	# Center-right fantasy parchment/wood menu card
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.09, 0.16, 0.17, 0.88), 22))
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.custom_minimum_size = Vector2(460, 420)
	card.offset_left = -230
	card.offset_right = 230
	card.offset_top = -210
	card.offset_bottom = 210
	add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var title := Label.new()
	title.text = "مرافئ الغيم"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "CLOUD HARBORS — مغامرة الخيال والسماء"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	vb.add_child(sub)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 10)
	vb.add_child(sp)

	if GameData.has_save():
		var cont := Button.new()
		cont.text = "متابعة المغامرة"
		cont.custom_minimum_size = Vector2(320, 52)
		UITheme.style_button(cont, UITheme.COL_CORAL, UITheme.COL_GOLD)
		cont.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/CentralIsland.tscn"))
		vb.add_child(cont)

	var new_btn := Button.new()
	new_btn.text = "لعبة جديدة"
	new_btn.custom_minimum_size = Vector2(320, 52)
	UITheme.style_button(new_btn, UITheme.COL_FOREST, UITheme.COL_GOLD)
	new_btn.pressed.connect(func():
		GameData.reset_new_game()
		get_tree().change_scene_to_file("res://scenes/CentralIsland.tscn")
	)
	vb.add_child(new_btn)

	var set_btn := Button.new()
	set_btn.text = "الإعدادات"
	set_btn.custom_minimum_size = Vector2(320, 48)
	UITheme.style_button(set_btn, Color("#1D393B"), UITheme.COL_TURQUOISE)
	set_btn.pressed.connect(func(): _settings_panel.visible = true)
	vb.add_child(set_btn)

	var ver := Label.new()
	ver.text = "تعمل بالكامل دون إنترنت • Godot 4.3 • 6 مناطق • صيد الكنوز"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.add_theme_font_size_override("font_size", 12)
	ver.add_theme_color_override("font_color", Color(0.85, 0.85, 0.8, 0.7))
	vb.add_child(ver)

	_build_settings_modal()

func _build_settings_modal() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.visible = false
	_settings_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_GOLD, Color(0.08, 0.14, 0.15, 0.96), 18))
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.offset_left = -240
	_settings_panel.offset_right = 240
	_settings_panel.offset_top = -170
	_settings_panel.offset_bottom = 170
	add_child(_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_settings_panel.add_child(vb)

	var h := Label.new()
	h.text = "الإعدادات"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(h)

	vb.add_child(_make_slider("صوت الموسيقى", GameData.music_volume, func(v):
		GameData.music_volume = v
		AudioManager.sync_volumes()
		GameData.save_game()
	))
	vb.add_child(_make_slider("صوت المؤثرات", GameData.sfx_volume, func(v):
		GameData.sfx_volume = v
		GameData.save_game()
	))
	vb.add_child(_make_slider("حجم أزرار اللمس", GameData.control_scale, func(v):
		GameData.control_scale = v
		GameData.save_game()
	, 0.75, 1.35))

	var close := Button.new()
	close.text = "حفظ وإغلاق"
	UITheme.style_button(close, UITheme.COL_FOREST, UITheme.COL_GOLD)
	close.pressed.connect(func(): _settings_panel.visible = false)
	vb.add_child(close)

func _make_slider(label_text: String, val: float, on_change: Callable, min_v: float = 0.0, max_v: float = 1.0) -> HBoxContainer:
	var hb := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(150, 0)
	lbl.add_theme_color_override("font_color", UITheme.COL_SANDSTONE)
	hb.add_child(lbl)
	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = 0.05
	sl.value = val
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.value_changed.connect(on_change)
	hb.add_child(sl)
	return hb
