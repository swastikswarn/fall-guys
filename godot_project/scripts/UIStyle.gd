class_name UIStyle
extends RefCounted

static var _cached_font: Font = null


static func get_rounded_font() -> Font:
	if _cached_font == null:
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["Arial Rounded MT Bold", "SF Pro Rounded", "Avenir Next Heavy", "Helvetica Neue"])
		sf.font_weight = 800
		_cached_font = sf
	return _cached_font


static func make_panel_style(bg: Color, border: Color = Color.WHITE, radius: int = 24, border_w: int = 4, bottom_lip: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = border_w
	s.border_width_right = border_w
	s.border_width_top = border_w
	s.border_width_bottom = bottom_lip
	s.set_corner_radius_all(radius)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 14 + max(0, bottom_lip - border_w)
	s.shadow_color = Color(0.08, 0.04, 0.22, 0.28)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 5)
	return s


static func make_glass_card(bg: Color = Color(1.0, 1.0, 1.0, 0.94), border: Color = Color(0.16, 0.14, 0.42), radius: int = 26) -> StyleBoxFlat:
	return make_panel_style(bg, border, radius, 4, 9)


static func style_button(btn: Button, bg: Color, hover_bg: Color, focus_border: Color = Color(1.0, 0.88, 0.14), radius: int = 22, font_size: int = 20) -> void:
	var dark_lip := bg.darkened(0.32)
	var normal := make_panel_style(bg, Color.WHITE, radius, 3, 7)
	var hover := make_panel_style(hover_bg, Color.WHITE, radius, 4, 8)
	var focus := make_panel_style(hover_bg, focus_border, radius, 5, 9)
	var pressed := make_panel_style(dark_lip, focus_border, radius, 4, 4)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_font_override("font", get_rounded_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_focus_color", Color(1.0, 0.98, 0.72))
	btn.add_theme_color_override("font_outline_color", Color(0.10, 0.08, 0.26, 0.95))
	btn.add_theme_constant_override("outline_size", 5)


static func style_white_pill_button(btn: Button, border_col: Color, text_col: Color = Color(0.14, 0.12, 0.36), radius: int = 20, font_size: int = 18) -> void:
	var normal := make_panel_style(Color(1.0, 1.0, 1.0, 0.96), border_col, radius, 3, 7)
	var hover := make_panel_style(Color(0.96, 0.99, 1.0, 1.0), Color(0.98, 0.20, 0.56), radius, 4, 8)
	var focus := make_panel_style(Color(1.0, 0.96, 0.74, 1.0), Color(0.98, 0.20, 0.56), radius, 5, 9)
	var pressed := make_panel_style(Color(0.88, 0.92, 0.98, 1.0), Color(0.98, 0.20, 0.56), radius, 4, 4)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_font_override("font", get_rounded_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", Color(0.92, 0.12, 0.46))
	btn.add_theme_color_override("font_focus_color", Color(0.12, 0.10, 0.30))
	btn.add_theme_constant_override("outline_size", 0)


static func make_label(text: String, size: int = 22, color: Color = Color.WHITE, outline: int = 4) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", get_rounded_font())
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if outline > 0:
		lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.08, 0.26, 0.92))
		lbl.add_theme_constant_override("outline_size", outline)
	return lbl
