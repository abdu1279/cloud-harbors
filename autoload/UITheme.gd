extends Node

# Warm natural fantasy palette: deep forest green, sandstone cream, golden amber, coral, turquoise
const COL_BG_DARK := Color("#152424")
const COL_PANEL := Color(0.10, 0.17, 0.18, 0.90)
const COL_SANDSTONE := Color("#E8D8B9")
const COL_GOLD := Color("#E5B55C")
const COL_FOREST := Color("#235A46")
const COL_CORAL := Color("#D96B4F")
const COL_TURQUOISE := Color("#2CA6A4")

func make_panel_style(border_col: Color = COL_GOLD, bg_col: Color = COL_PANEL, radius: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

func style_button(btn: Button, bg: Color = COL_FOREST, border: Color = COL_GOLD, text_col: Color = Color("#FFF9ED")) -> void:
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", COL_SANDSTONE)
	btn.add_theme_font_size_override("font_size", 18)

	var normal := make_panel_style(border, bg, 14)
	var hover := make_panel_style(Color("#FFE4A3"), bg.lightened(0.12), 14)
	var pressed := make_panel_style(border, bg.darkened(0.15), 14)
	var disabled := make_panel_style(Color(0.4, 0.4, 0.4, 0.5), Color(0.16, 0.2, 0.2, 0.7), 14)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.layout_direction = Control.LAYOUT_DIRECTION_RTL
	btn.pressed.connect(func(): AudioManager.play_sfx("ui_click"))
