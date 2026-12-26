extends Node3D

var _skydivers: Array[Node3D] = []
var _animators: Array[BeanAnimator] = []
var _progress_bar: ProgressBar
var _pct_lbl: Label
var _pop_lbl: Label
var _timer: float = 0.0
var _duration: float = 1.65
var _done: bool = false
var _speed_lines: Array[ColorRect] = []


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_bgm("race")

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.24, 0.70, 0.98)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.94, 1.0)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.4
	sun.rotation_degrees = Vector3(-40, -30, 0)
	add_child(sun)

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.8, 5.8)
	cam.fov = 52.0
	add_child(cam)

	# 3 Skydiving Beans (Selected Bean center-front, 2 rival beans flanking — matching Fall Guys Loading Screen!)
	var ch := GameState.get_selected_character()
	var picks := [
		[ch["path"], Vector3(0.0, 0.55, 0.8), 1.15],
		[GameState.characters[(GameState.selected_character_index + 1) % GameState.characters.size()]["path"], Vector3(-2.35, 1.25, -0.8), 0.92],
		[GameState.characters[(GameState.selected_character_index + 3) % GameState.characters.size()]["path"], Vector3(2.35, 1.05, -0.6), 0.92],
	]
	for p in picks:
		var holder := Node3D.new()
		holder.position = p[1]
		holder.scale = Vector3.ONE * p[2]
		# Face-down skydiving tilt!
		holder.rotation_degrees = Vector3(72.0, 0.0, 0.0)
		add_child(holder)
		if ResourceLoader.exists(p[0]):
			var inst: Node3D = load(p[0]).instantiate()
			inst.rotation.y = PI
			holder.add_child(inst)
			var anim := BeanAnimator.new()
			anim.bind(inst)
			_animators.append(anim)
		_skydivers.append(holder)

	_build_ui()


func _build_ui() -> void:
	var lv := GameState.levels[clampi(GameState.pending_level_index, 0, GameState.levels.size() - 1)]
	var accent: Color = lv["color"]

	var ui := CanvasLayer.new()
	add_child(ui)

	# Vertical Skydiving Speed Lines behind UI
	for i in range(18):
		var line := ColorRect.new()
		line.color = Color(1, 1, 1, randf_range(0.14, 0.34))
		line.size = Vector2(randf_range(3, 8), randf_range(90, 220))
		line.position = Vector2(randf_range(20, 1260), randf_range(0, 720))
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(line)
		_speed_lines.append(line)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	ui.add_child(margin)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	margin.add_child(v)

	# Top Title ("MAIN SHOW" + Round Name)
	var show_lbl := UIStyle.make_label("MAIN SHOW  •  %s" % lv["mode"], 22, Color.WHITE, 5)
	show_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(show_lbl)

	var title_lbl := UIStyle.make_label(lv["name"].to_upper(), 44, Color(1.0, 0.88, 0.14), 7)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title_lbl)

	var rule_lbl := UIStyle.make_label(lv.get("rule", ""), 22, Color.WHITE, 4)
	rule_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rule_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)

	# Populating Counter (exact Fall Guys style!)
	_pop_lbl = UIStyle.make_label("1 / 24", 42, Color.WHITE, 7)
	_pop_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_pop_lbl)

	var pop_sub := UIStyle.make_label("POPULATING", 20, Color.WHITE, 5)
	pop_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pop_sub)

	var tip_lbl := UIStyle.make_label(lv.get("tip", ""), 16, Color(1.0, 0.96, 0.70), 4)
	tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tip_lbl)

	# Black-bordered Angled Fall Guys Progress Bar + LOADING...
	var prog_row := HBoxContainer.new()
	prog_row.add_theme_constant_override("separation", 14)
	v.add_child(prog_row)

	var bar_sp := Control.new()
	bar_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_row.add_child(bar_sp)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.custom_minimum_size = Vector2(460, 26)
	_progress_bar.show_percentage = false
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.06, 0.06, 0.10)
	bg_sb.border_color = Color.WHITE
	bg_sb.set_border_width_all(3)
	bg_sb.set_corner_radius_all(6)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = accent
	fill_sb.set_corner_radius_all(4)
	_progress_bar.add_theme_stylebox_override("background", bg_sb)
	_progress_bar.add_theme_stylebox_override("fill", fill_sb)
	prog_row.add_child(_progress_bar)

	_pct_lbl = UIStyle.make_label("0%", 20, Color.WHITE, 4)
	prog_row.add_child(_pct_lbl)

	var bar_sp2 := Control.new()
	bar_sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_row.add_child(bar_sp2)

	var loading_lbl := UIStyle.make_label("LOADING...", 18, Color.WHITE, 4)
	loading_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(loading_lbl)


func _process(delta: float) -> void:
	for line in _speed_lines:
		line.position.y -= 920.0 * delta
		if line.position.y < -240.0:
			line.position.y = 760.0
			line.position.x = randf_range(20, 1260)

	for i in range(_skydivers.size()):
		var t := Time.get_ticks_msec() * 0.004 + i * 1.7
		_skydivers[i].position.y += sin(t) * 0.35 * delta
		_skydivers[i].rotation.z = sin(t * 0.8) * 0.14
	for anim in _animators:
		anim.animate_locomotion(delta, 0.0, false, false, false, false)

	if _done:
		return
	_timer += delta
	var frac := clampf(_timer / _duration, 0.0, 1.0)
	_progress_bar.value = frac * 100.0
	_pct_lbl.text = "%d%%" % int(frac * 100.0)
	var pop := clampi(1 + int(frac * 23.0), 1, 24)
	_pop_lbl.text = "%d / 24" % pop
	if _timer >= _duration:
		_done = true
		var lv := GameState.levels[clampi(GameState.pending_level_index, 0, GameState.levels.size() - 1)]
		get_tree().change_scene_to_file(lv["scene"])
