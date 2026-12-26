class_name GameHUD
extends CanvasLayer

signal restart_requested
signal home_requested
signal next_round_requested

var _round_lbl: Label
var _mode_lbl: Label
var _status_lbl: Label
var _timer_lbl: Label
var _banner_panel: PanelContainer
var _banner_lbl: Label
var _progress_panel: PanelContainer
var _race_bar: ProgressBar
var _race_pct_lbl: Label
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_timer: float = 0.0

var _pause_dim: ColorRect
var _pause_panel: PanelContainer
var _pause_round_lbl: Label
var _pause_rule_lbl: Label
var _pause_pad_lbl: Label
var _pause_music_btn: Button
var _result_panel: PanelContainer
var _result_title: Label
var _result_sub: Label
var _next_btn: Button
var _retry_btn: Button
var _resume_btn: Button
var _controls_overlay: ControlsOverlay
var _is_paused: bool = false
var _round_finished: bool = false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var top_margin := MarginContainer.new()
	top_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_margin.add_theme_constant_override("margin_left", 22)
	top_margin.add_theme_constant_override("margin_right", 22)
	top_margin.add_theme_constant_override("margin_top", 16)
	add_child(top_margin)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 12)
	top_margin.add_child(top_h)

	# Left: Round + Mode Pill
	var round_card := PanelContainer.new()
	round_card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(1.0, 1.0, 1.0, 0.96), Color(0.06, 0.76, 0.94), 20, 4, 7))
	top_h.add_child(round_card)
	var r_h := HBoxContainer.new()
	r_h.add_theme_constant_override("separation", 10)
	round_card.add_child(r_h)
	var mode_pill := PanelContainer.new()
	mode_pill.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.06, 0.76, 0.94), Color.WHITE, 12, 2, 4))
	r_h.add_child(mode_pill)
	_mode_lbl = UIStyle.make_label("RACE", 14, Color.WHITE, 2)
	mode_pill.add_child(_mode_lbl)
	_round_lbl = UIStyle.make_label("BLUNDER DASH", 19, Color(0.14, 0.12, 0.36), 0)
	r_h.add_child(_round_lbl)

	# Center: Optional Race Progress Bar
	var sp_l := Control.new()
	sp_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(sp_l)

	_progress_panel = PanelContainer.new()
	_progress_panel.visible = false
	_progress_panel.custom_minimum_size = Vector2(280, 0)
	_progress_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.08, 0.08, 0.22, 0.88), Color(1.0, 0.84, 0.14), 18, 3, 5))
	top_h.add_child(_progress_panel)
	var pr_h := HBoxContainer.new()
	pr_h.add_theme_constant_override("separation", 8)
	_progress_panel.add_child(pr_h)
	_race_bar = ProgressBar.new()
	_race_bar.min_value = 0.0
	_race_bar.max_value = 100.0
	_race_bar.custom_minimum_size = Vector2(180, 16)
	_race_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_race_bar.show_percentage = false
	var rbg := StyleBoxFlat.new()
	rbg.bg_color = Color(0.20, 0.22, 0.38)
	rbg.set_corner_radius_all(8)
	var rfill := StyleBoxFlat.new()
	rfill.bg_color = Color(0.24, 0.94, 0.56)
	rfill.set_corner_radius_all(8)
	_race_bar.add_theme_stylebox_override("background", rbg)
	_race_bar.add_theme_stylebox_override("fill", rfill)
	pr_h.add_child(_race_bar)
	_race_pct_lbl = UIStyle.make_label("0%", 15, Color(1.0, 0.90, 0.24), 2)
	pr_h.add_child(_race_pct_lbl)

	var sp_r := Control.new()
	sp_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(sp_r)

	# Right: Status + Timer Pills
	var status_card := PanelContainer.new()
	status_card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.20, 0.56), Color.WHITE, 20, 4, 7))
	top_h.add_child(status_card)
	_status_lbl = UIStyle.make_label("QUALIFIED: 0 / 8", 20, Color.WHITE, 4)
	status_card.add_child(_status_lbl)

	var time_card := PanelContainer.new()
	time_card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(1.0, 0.78, 0.10), Color.WHITE, 20, 4, 7))
	top_h.add_child(time_card)
	_timer_lbl = UIStyle.make_label("00:00", 22, Color.WHITE, 5)
	time_card.add_child(_timer_lbl)

	# Center Comic Ribbon Event Banner (3, 2, 1, GO!, GOAL!)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_banner_panel = PanelContainer.new()
	_banner_panel.visible = false
	_banner_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.20, 0.56, 0.96), Color.WHITE, 30, 5, 10))
	center.add_child(_banner_panel)
	_banner_lbl = UIStyle.make_label("", 68, Color(1.0, 0.90, 0.16), 8)
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_panel.add_child(_banner_lbl)

	# Respawn / Info Toast near top-center
	var toast_m := MarginContainer.new()
	toast_m.set_anchors_preset(Control.PRESET_TOP_WIDE)
	toast_m.add_theme_constant_override("margin_top", 86)
	toast_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_m)
	var toast_c := CenterContainer.new()
	toast_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_m.add_child(toast_c)
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.54, 0.24, 0.94, 0.94), Color.WHITE, 18, 3, 5))
	toast_c.add_child(_toast_panel)
	_toast_lbl = UIStyle.make_label("", 18, Color.WHITE, 3)
	_toast_panel.add_child(_toast_lbl)

	# Bottom Hint Strip
	var bot_m := MarginContainer.new()
	bot_m.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_m.add_theme_constant_override("margin_left", 20)
	bot_m.add_theme_constant_override("margin_bottom", 14)
	bot_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_m)
	var hint_pill := PanelContainer.new()
	hint_pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hint_pill.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.08, 0.08, 0.22, 0.78), Color(1, 1, 1, 0.45), 14, 2, 3))
	bot_m.add_child(hint_pill)
	var hint := UIStyle.make_label("[A / Space] Jump   •   [X / Shift] Dive   •   [B / F] Grab-Kick   •   [Right Stick / Mouse] Camera   •   [Options / Esc] Options", 14, Color.WHITE, 2)
	hint_pill.add_child(hint)

	# Fullscreen Dim Backdrop for Options / Result
	_pause_dim = ColorRect.new()
	_pause_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_dim.color = Color(0.05, 0.04, 0.14, 0.72)
	_pause_dim.visible = false
	add_child(_pause_dim)

	# Polished Fall Guys Style Options Panel
	var pause_center := CenterContainer.new()
	pause_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pause_center)

	_pause_panel = PanelContainer.new()
	_pause_panel.visible = false
	_pause_panel.custom_minimum_size = Vector2(560, 490)
	_pause_panel.add_theme_stylebox_override("panel", UIStyle.make_glass_card(Color(1.0, 1.0, 1.0, 0.98), Color(0.08, 0.78, 0.96), 28))
	pause_center.add_child(_pause_panel)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 12)
	_pause_panel.add_child(pv)

	# Header Banner (OPTIONS + Controller Pill)
	var phdr := PanelContainer.new()
	phdr.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.18, 0.56), Color.WHITE, 18, 3, 6))
	pv.add_child(phdr)
	var ph_row := HBoxContainer.new()
	ph_row.add_theme_constant_override("separation", 10)
	phdr.add_child(ph_row)
	var pt := UIStyle.make_label("⚙  OPTIONS", 28, Color.WHITE, 4)
	pt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph_row.add_child(pt)
	_pause_pad_lbl = UIStyle.make_label(GameState.get_controller_label(), 13, Color(1.0, 0.96, 0.72), 2)
	_pause_pad_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ph_row.add_child(_pause_pad_lbl)

	# Active Show Info Card
	var show_card := PanelContainer.new()
	show_card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.93, 0.97, 1.0), Color(0.12, 0.74, 0.96), 16, 2, 4))
	pv.add_child(show_card)
	var sc_v := VBoxContainer.new()
	sc_v.add_theme_constant_override("separation", 2)
	show_card.add_child(sc_v)
	var cur_lv := GameState.get_selected_level()
	_pause_round_lbl = UIStyle.make_label("%s  [%s]" % [cur_lv["name"], cur_lv["mode"]], 18, Color(0.14, 0.12, 0.36), 0)
	_pause_round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_v.add_child(_pause_round_lbl)
	_pause_rule_lbl = UIStyle.make_label(String(cur_lv["rule"]), 13, Color(0.92, 0.16, 0.52), 0)
	_pause_rule_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_v.add_child(_pause_rule_lbl)

	_resume_btn = Button.new()
	_resume_btn.text = "Ⓐ   RESUME SHOW"
	_resume_btn.custom_minimum_size = Vector2(0, 56)
	UIStyle.style_button(_resume_btn, Color(0.14, 0.80, 0.46), Color(0.22, 0.90, 0.56), Color(1.0, 0.92, 0.20), 16, 20)
	_resume_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		_toggle_pause()
	)
	pv.add_child(_resume_btn)

	# 2-Column Utility Row (Restart + Music Toggle)
	var mid_row := HBoxContainer.new()
	mid_row.add_theme_constant_override("separation", 10)
	pv.add_child(mid_row)

	var p_restart := Button.new()
	p_restart.text = "↺  RESTART ROUND"
	p_restart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_restart.custom_minimum_size = Vector2(0, 52)
	UIStyle.style_button(p_restart, Color(0.06, 0.72, 0.96), Color(0.16, 0.82, 1.0), Color(1.0, 0.92, 0.20), 14, 16)
	p_restart.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		get_tree().paused = false
		restart_requested.emit()
	)
	mid_row.add_child(p_restart)

	_pause_music_btn = Button.new()
	_pause_music_btn.text = "♪  MUSIC: OFF" if AudioManager.music_muted else "♪  MUSIC: ON"
	_pause_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_music_btn.custom_minimum_size = Vector2(0, 52)
	UIStyle.style_button(_pause_music_btn, Color(0.98, 0.62, 0.10), Color(1.0, 0.72, 0.22), Color(1.0, 0.92, 0.20), 14, 16)
	_pause_music_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		AudioManager.music_muted = not AudioManager.music_muted
		if AudioManager.music_muted:
			AudioManager.stop_bgm()
			_pause_music_btn.text = "♪  MUSIC: OFF"
		else:
			AudioManager.play_bgm("race")
			_pause_music_btn.text = "♪  MUSIC: ON"
	)
	mid_row.add_child(_pause_music_btn)

	var p_ctrl := Button.new()
	p_ctrl.text = "🎮  CONTROLLER & KEYBOARD GUIDE"
	p_ctrl.custom_minimum_size = Vector2(0, 50)
	UIStyle.style_button(p_ctrl, Color(0.52, 0.24, 0.94), Color(0.62, 0.34, 1.0), Color(1.0, 0.92, 0.20), 14, 16)
	p_ctrl.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		_controls_overlay.open_overlay()
	)
	pv.add_child(p_ctrl)

	var p_home := Button.new()
	p_home.text = "↩   LEAVE TO LOBBY"
	p_home.custom_minimum_size = Vector2(0, 52)
	UIStyle.style_button(p_home, Color(0.98, 0.20, 0.56), Color(1.0, 0.34, 0.66), Color(1.0, 0.92, 0.20), 16, 18)
	p_home.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		get_tree().paused = false
		home_requested.emit()
	)
	pv.add_child(p_home)

	var p_foot := UIStyle.make_label("Press [B / Circle] or [Options / Esc] to Resume", 13, Color(0.36, 0.38, 0.54), 0)
	p_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(p_foot)

	# Result Panel
	_result_panel = PanelContainer.new()
	_result_panel.visible = false
	_result_panel.custom_minimum_size = Vector2(600, 330)
	_result_panel.add_theme_stylebox_override("panel", UIStyle.make_glass_card(Color(1.0, 1.0, 1.0, 0.98), Color(1.0, 0.78, 0.12), 30))
	pause_center.add_child(_result_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 16)
	_result_panel.add_child(rv)

	_result_title = UIStyle.make_label("QUALIFIED!", 46, Color(0.14, 0.78, 0.44), 0)
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_result_title)

	_result_sub = UIStyle.make_label("You crossed the finish line!", 20, Color(0.20, 0.20, 0.40), 0)
	_result_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_result_sub)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 14)
	rv.add_child(rh)

	_next_btn = Button.new()
	_next_btn.text = "Next Round"
	_next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_btn.custom_minimum_size = Vector2(0, 58)
	UIStyle.style_button(_next_btn, Color(0.14, 0.80, 0.46), Color(0.22, 0.90, 0.56))
	_next_btn.pressed.connect(func() -> void: next_round_requested.emit())
	rh.add_child(_next_btn)

	_retry_btn = Button.new()
	_retry_btn.text = "Play Again"
	_retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_retry_btn.custom_minimum_size = Vector2(0, 58)
	UIStyle.style_button(_retry_btn, Color(0.06, 0.70, 0.94), Color(0.16, 0.82, 1.0))
	_retry_btn.pressed.connect(func() -> void: restart_requested.emit())
	rh.add_child(_retry_btn)

	var r_home := Button.new()
	r_home.text = "Lobby"
	r_home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_home.custom_minimum_size = Vector2(0, 58)
	UIStyle.style_button(r_home, Color(0.98, 0.20, 0.56), Color(1.0, 0.34, 0.66))
	r_home.pressed.connect(func() -> void: home_requested.emit())
	rh.add_child(r_home)

	_controls_overlay = ControlsOverlay.new()
	add_child(_controls_overlay)
	_controls_overlay.confirmed.connect(func() -> void:
		if _is_paused:
			_resume_btn.grab_focus()
	)


func set_round_info(title: String, status_text: String) -> void:
	var parts := title.split(" — ")
	if parts.size() >= 2:
		_round_lbl.text = parts[0].to_upper()
		_mode_lbl.text = parts[1].to_upper()
	else:
		_round_lbl.text = title.to_upper()
	_status_lbl.text = status_text


func set_race_progress(pct: float) -> void:
	_progress_panel.visible = true
	var p := clampf(pct, 0.0, 100.0)
	_race_bar.value = p
	_race_pct_lbl.text = "%d%%" % int(p)


func set_status(status_text: String) -> void:
	_status_lbl.text = status_text


func set_timer(seconds: float) -> void:
	var s := maxi(0, int(seconds))
	_timer_lbl.text = "%02d:%02d" % [s / 60, s % 60]


func show_toast(text: String, dur: float = 1.4) -> void:
	_toast_lbl.text = text
	_toast_panel.visible = true
	_toast_timer = dur


func show_banner(text: String, col: Color = Color(1.0, 0.86, 0.12)) -> void:
	if text == "":
		_banner_panel.visible = false
		_banner_lbl.text = ""
		return
	_banner_panel.visible = true
	_banner_lbl.text = text
	_banner_lbl.add_theme_color_override("font_color", col)
	_banner_panel.pivot_offset = _banner_panel.size * 0.5
	_banner_panel.scale = Vector2(1.25, 1.25)
	var tw := create_tween()
	tw.tween_property(_banner_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_result(won: bool, title_text: String, sub_text: String) -> void:
	_round_finished = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_banner_panel.visible = false
	_toast_panel.visible = false
	_result_title.text = title_text
	_result_title.add_theme_color_override("font_color", Color(0.12, 0.74, 0.40) if won else Color(0.96, 0.18, 0.44))
	_result_sub.text = sub_text
	_result_panel.visible = true
	_next_btn.grab_focus()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func _input(event: InputEvent) -> void:
	if _round_finished or _controls_overlay.visible:
		return
	if event.is_action_pressed("pause_game"):
		get_viewport().set_input_as_handled()
		_toggle_pause()
	elif _is_paused and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_toggle_pause()


func _toggle_pause() -> void:
	_is_paused = not _is_paused
	get_tree().paused = _is_paused
	_pause_dim.visible = _is_paused
	_pause_panel.visible = _is_paused
	if _is_paused:
		AudioManager.play("ui_click")
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_pause_pad_lbl.text = GameState.get_controller_label()
		_pause_music_btn.text = "♪  MUSIC: OFF" if AudioManager.music_muted else "♪  MUSIC: ON"
		_pause_panel.pivot_offset = _pause_panel.size * 0.5
		_pause_panel.scale = Vector2(0.86, 0.86)
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_pause_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_resume_btn.grab_focus()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
