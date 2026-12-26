extends Control

var _bg_tex: TextureRect
var _prompt_lbl: Label
var _prompt_pill: PanelContainer
var _sparkles: Array[ColorRect] = []
var _transitioning: bool = false
var _cooldown: float = 0.25


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_bgm("lobby")

	# Full-screen Fall Guys Splash Art (Image 1)
	_bg_tex = TextureRect.new()
	_bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex.pivot_offset = Vector2(640, 360)
	if ResourceLoader.exists("res://assets/ui/title_splash_nano.jpg"):
		_bg_tex.texture = load("res://assets/ui/title_splash_nano.jpg")
	add_child(_bg_tex)

	# Subtle bottom gradient vignette so "PRESS ANY BUTTON TO START" pops crisply
	var bot_grad := ColorRect.new()
	bot_grad.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_grad.custom_minimum_size = Vector2(0, 175)
	bot_grad.position.y = 545
	bot_grad.color = Color(0.06, 0.08, 0.24, 0.55)
	bot_grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_grad)

	# Floating sparkle motes over the splash art
	for i in range(18):
		var sp := ColorRect.new()
		sp.size = Vector2(8, 8)
		sp.color = Color(1.0, 0.96, 0.65, randf_range(0.35, 0.85))
		sp.position = Vector2(randf_range(40, 1240), randf_range(40, 680))
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(sp)
		_sparkles.append(sp)

	# "PRESS ANY BUTTON TO START" Banner at bottom center
	var bot_margin := MarginContainer.new()
	bot_margin.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_margin.add_theme_constant_override("margin_bottom", 34)
	bot_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bot_margin)

	var center := CenterContainer.new()
	bot_margin.add_child(center)

	_prompt_pill = PanelContainer.new()
	_prompt_pill.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.20, 0.56, 0.96), Color.WHITE, 26, 4, 8))
	center.add_child(_prompt_pill)

	_prompt_lbl = UIStyle.make_label("PRESS ANY BUTTON TO START", 28, Color.WHITE, 6)
	_prompt_pill.add_child(_prompt_lbl)

	# Top-right Controller Status Pill
	var top_m := MarginContainer.new()
	top_m.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_m.add_theme_constant_override("margin_top", 18)
	top_m.add_theme_constant_override("margin_right", 22)
	add_child(top_m)
	var pad_pill := PanelContainer.new()
	pad_pill.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.12, 0.14, 0.34, 0.88), Color(0.08, 0.82, 0.96), 16, 3, 5))
	top_m.add_child(pad_pill)
	pad_pill.add_child(UIStyle.make_label(GameState.get_controller_label(), 14, Color.WHITE, 2))


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
	var t := Time.get_ticks_msec() * 0.001
	var zoom := 1.03 + 0.025 * sin(t * 0.6)
	_bg_tex.scale = Vector2(zoom, zoom)

	var pulse := 0.96 + 0.05 * sin(t * 5.0)
	_prompt_pill.pivot_offset = _prompt_pill.size * 0.5
	_prompt_pill.scale = Vector2(pulse, pulse)

	for s in _sparkles:
		s.position.y -= 28.0 * delta
		if s.position.y < -12.0:
			s.position.y = 730.0
			s.position.x = randf_range(40, 1240)


func _input(event: InputEvent) -> void:
	if _transitioning or _cooldown > 0.0:
		return
	var triggered := false
	if event is InputEventKey and event.pressed and not event.echo:
		triggered = true
	elif event is InputEventJoypadButton and event.pressed:
		triggered = true
	elif event is InputEventMouseButton and event.pressed:
		triggered = true

	if triggered:
		_transitioning = true
		get_viewport().set_input_as_handled()
		AudioManager.play("go")
		var tw := create_tween()
		tw.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.25)
		tw.tween_callback(func() -> void:
			get_tree().change_scene_to_file("res://scenes/HomeScreen.tscn")
		)
