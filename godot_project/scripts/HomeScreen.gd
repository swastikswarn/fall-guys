extends Node3D

var _main_bean_holder: Node3D
var _main_anim: BeanAnimator = BeanAnimator.new()
var _squad_holders: Array[Node3D] = []
var _squad_anims: Array[BeanAnimator] = []
var _squad_count: int = 0

var _play_btn: TextureButton
var _invite_btn: Button
var _crowns_lbl: Label
var _kudos_lbl: Label
var _xp_bar: ProgressBar
var _lvl_num_lbl: Label
var _xp_text_lbl: Label

var _party_dim: ColorRect
var _char_buttons: Array[Button] = []
var _show_lvl_buttons: Array[Button] = []
var _squad_status_lbl: Label
var _mute_btn: Button
var _cheer_timer: float = 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	AudioManager.play_bgm("lobby")
	_setup_season1_3d_stage()
	_build_season1_ui()
	_refresh_selection_visuals()
	_play_btn.grab_focus()


func _setup_season1_3d_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.98, 0.74, 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.95, 0.88)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = false
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.96
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-38.0, 26.0, 0.0)
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.34
	fill.light_color = Color(1.0, 0.86, 0.94)
	fill.rotation_degrees = Vector3(16.0, -145.0, 0.0)
	add_child(fill)

	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.98, 4.18)
	cam.rotation_degrees = Vector3(-3.5, 0.0, 0.0)
	cam.fov = 38.0
	add_child(cam)

	# Crisp Golden-Yellow Concentric Ring Backdrop matching Season 1 Lobby (7-9 clean rings in frame)
	var backdrop := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(54.0, 32.0)
	backdrop.mesh = pm
	backdrop.position = Vector3(0.0, 0.85, -9.5)
	backdrop.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded;
void fragment() {
	vec2 p = (UV - vec2(0.50, 0.50)) * vec2(1.70, 1.0);
	float r = length(p);
	float ring_wave = sin(r * 138.0 - TIME * 1.4);
	float band = smoothstep(-0.28, 0.28, ring_wave);
	vec3 yellow_bright = vec3(1.0, 0.82, 0.0);
	vec3 yellow_gold   = vec3(0.92, 0.65, 0.0);
	vec3 col = mix(yellow_gold, yellow_bright, band);
	col *= mix(1.02, 0.88, smoothstep(0.06, 0.28, r));
	ALBEDO = col;
}
"""
	var smat := ShaderMaterial.new()
	smat.shader = sh
	backdrop.material_override = smat
	add_child(backdrop)

	# Textured 3D Inflatable Pink Podium (centered!)
	_build_inflatable_podium(Vector3(0.0, 0.0, 0.0), 0.90, 1.15)

	# Main Centered Bean Holder (facing forward toward camera +Z!)
	_main_bean_holder = Node3D.new()
	_main_bean_holder.position = Vector3(0.0, 0.0, 0.0)
	_main_bean_holder.rotation.y = deg_to_rad(-10.0)
	add_child(_main_bean_holder)

	# Optional Squad Mini-Podiums (shown only when player clicks Invite Players)
	var side_positions := [Vector3(-1.85, -0.18, -1.25), Vector3(1.85, -0.18, -1.25)]
	for sp in side_positions:
		var pod := _build_inflatable_podium(sp, 0.68, 1.15)
		pod.visible = false
		pod.set_meta("is_squad_pod", true)
		var holder := Node3D.new()
		holder.position = sp
		holder.rotation.y = deg_to_rad(-12.0 if sp.x > 0.0 else 12.0)
		holder.visible = false
		add_child(holder)
		_squad_holders.append(holder)
		_squad_anims.append(BeanAnimator.new())


func _build_inflatable_podium(pos: Vector3, radius: float, height: float) -> Node3D:
	var pod_root := Node3D.new()
	pod_root.position = pos
	add_child(pod_root)

	# Procedural radial-pleated inflatable cushion shader in object space (perfectly centered!)
	var cap_sh := Shader.new()
	cap_sh.code = """
shader_type spatial;
render_mode specular_schlick_ggx;
uniform float pod_radius = 0.86;
varying vec3 local_pos;
void vertex() {
	local_pos = VERTEX;
}
void fragment() {
	float r = length(local_pos.xz) / pod_radius;
	float ang = atan(local_pos.z, local_pos.x);
	float edge_w = smoothstep(0.28, 0.85, r);
	float pleats = cos(ang * 24.0);
	float crease = pow(max(0.0, 0.5 - 0.5 * pleats), 1.6) * edge_w;
	float seam_ring = exp(-pow((r - 0.74) / 0.032, 2.0));
	vec3 pink_hi = vec3(0.95, 0.14, 0.80);
	vec3 pink_lo = vec3(0.56, 0.04, 0.48);
	vec3 col = mix(pink_hi, pink_lo, crease * 0.72 + seam_ring * 0.44);
	col = mix(col, vec3(1.0, 0.36, 0.90), smoothstep(0.6, 0.0, r) * 0.24);
	ALBEDO = col;
	ROUGHNESS = 0.22 + crease * 0.14;
	CLEARCOAT = 0.85;
	CLEARCOAT_ROUGHNESS = 0.14;
}
"""
	var cap_mat := ShaderMaterial.new()
	cap_mat.shader = cap_sh
	cap_mat.set_shader_parameter("pod_radius", radius * 0.94)

	# Lower deep purple-magenta drum
	var base := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 0.94
	cm.bottom_radius = radius * 0.98
	cm.height = height
	cm.radial_segments = 48
	base.mesh = cm
	base.position = Vector3(0.0, -height * 0.5 - 0.08, 0.0)
	base.material_override = EnvironmentHelper.make_vinyl_mat(Color(0.56, 0.05, 0.54), 0.26, 0.60)
	pod_root.add_child(base)

	# Inflated pleated top cushion disc
	var top_cap := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = radius * 0.92
	tm.bottom_radius = radius * 0.96
	tm.height = 0.16
	tm.radial_segments = 48
	top_cap.mesh = tm
	top_cap.position = Vector3(0.0, -0.07, 0.0)
	top_cap.material_override = cap_mat
	pod_root.add_child(top_cap)

	# Puffy rounded outer rim torus for inflatable cushion silhouette
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.82
	torus.outer_radius = radius * 1.03
	torus.rings = 48
	torus.ring_segments = 20
	rim.mesh = torus
	rim.position = Vector3(0.0, -0.08, 0.0)
	rim.material_override = EnvironmentHelper.make_vinyl_mat(Color(0.95, 0.18, 0.82), 0.20, 0.78)
	pod_root.add_child(rim)

	# Subtle seam trim collar under cushion
	var collar := MeshInstance3D.new()
	var col_m := CylinderMesh.new()
	col_m.top_radius = radius * 0.98
	col_m.bottom_radius = radius * 0.96
	col_m.height = 0.07
	col_m.radial_segments = 48
	collar.mesh = col_m
	collar.position = Vector3(0.0, -0.17, 0.0)
	collar.material_override = EnvironmentHelper.make_vinyl_mat(Color(0.42, 0.03, 0.42), 0.24, 0.68)
	pod_root.add_child(collar)

	return pod_root


func _build_season1_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)

	var main_v := VBoxContainer.new()
	main_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_v.add_theme_constant_override("separation", 0)
	main_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(main_v)

	# ── 1. FULL-WIDTH DARK TOP BAR (LOBBY left, Crowns & Kudos right — center nav removed!) ──
	var top_bar := PanelContainer.new()
	var top_sb := StyleBoxFlat.new()
	top_sb.bg_color = Color(0.11, 0.11, 0.14, 0.98)
	top_sb.content_margin_left = 28
	top_sb.content_margin_right = 28
	top_sb.content_margin_top = 8
	top_sb.content_margin_bottom = 8
	top_bar.add_theme_stylebox_override("panel", top_sb)
	main_v.add_child(top_bar)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 12)
	top_bar.add_child(top_h)

	var lobby_lbl := UIStyle.make_label("LOBBY", 26, Color.WHITE, 0)
	top_h.add_child(lobby_lbl)

	var sp_mid := Control.new()
	sp_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(sp_mid)

	# Top-Right Crowns & Kudos Pills with custom crisp icons
	_crowns_lbl = _add_currency_pill(top_h, "res://assets/ui/lobby_crown_icon.png", "%d" % GameState.crowns_won)
	_kudos_lbl = _add_currency_pill(top_h, "res://assets/ui/lobby_kudos_icon.png", "%d" % GameState.kudos_earned)

	# ── 2. SEASON 1 LOBBY HUD OVERLAY ──
	var body := Control.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(body)

	# Top-Left: FALL BEANS / SEASON 1 Textured Logo + SEASON PROGRESS
	var left_top_v := VBoxContainer.new()
	left_top_v.position = Vector2(46, 22)
	left_top_v.add_theme_constant_override("separation", 6)
	left_top_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(left_top_v)

	var logo_rect := TextureRect.new()
	logo_rect.custom_minimum_size = Vector2(245, 138)
	logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/lobby_logo.png"):
		logo_rect.texture = load("res://assets/ui/lobby_logo.png")
	left_top_v.add_child(logo_rect)

	var sp_gap := Control.new()
	sp_gap.custom_minimum_size = Vector2(0, 8)
	left_top_v.add_child(sp_gap)

	var prog_title := UIStyle.make_label("SEASON PROGRESS", 14, Color.WHITE, 4)
	prog_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left_top_v.add_child(prog_title)

	var prog_wrap := Control.new()
	prog_wrap.custom_minimum_size = Vector2(236, 46)
	left_top_v.add_child(prog_wrap)

	# Black-bordered dark XP bar underneath pink hex level badge
	var xp_panel := PanelContainer.new()
	xp_panel.position = Vector2(24, 9)
	xp_panel.size = Vector2(204, 28)
	var xp_box := StyleBoxFlat.new()
	xp_box.bg_color = Color(0.08, 0.08, 0.12, 0.96)
	xp_box.border_color = Color.WHITE
	xp_box.set_border_width_all(2)
	xp_box.set_corner_radius_all(6)
	xp_box.content_margin_left = 22
	xp_box.content_margin_right = 8
	xp_box.content_margin_top = 4
	xp_box.content_margin_bottom = 4
	xp_box.shadow_color = Color(0.05, 0.04, 0.10, 0.85)
	xp_box.shadow_size = 2
	xp_box.shadow_offset = Vector2(0, 3)
	xp_panel.add_theme_stylebox_override("panel", xp_box)
	prog_wrap.add_child(xp_panel)

	var xp_h := HBoxContainer.new()
	xp_h.add_theme_constant_override("separation", 6)
	xp_panel.add_child(xp_h)

	_xp_bar = ProgressBar.new()
	_xp_bar.min_value = 0.0
	_xp_bar.max_value = GameState.season_xp_max
	_xp_bar.value = GameState.season_xp
	_xp_bar.custom_minimum_size = Vector2(106, 12)
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.show_percentage = false
	var xp_bg := StyleBoxFlat.new()
	xp_bg.bg_color = Color(0.18, 0.18, 0.24)
	xp_bg.set_corner_radius_all(3)
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color(0.98, 0.20, 0.56)
	xp_fill.set_corner_radius_all(3)
	_xp_bar.add_theme_stylebox_override("background", xp_bg)
	_xp_bar.add_theme_stylebox_override("fill", xp_fill)
	xp_h.add_child(_xp_bar)

	_xp_text_lbl = UIStyle.make_label("%d/%d" % [GameState.season_xp, GameState.season_xp_max], 12, Color.WHITE, 0)
	xp_h.add_child(_xp_text_lbl)

	# Hexagon Level Badge overlapping left side of bar
	var hex_tex := TextureRect.new()
	hex_tex.position = Vector2(2, 1)
	hex_tex.size = Vector2(44, 44)
	hex_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hex_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/lobby_level_hex.png"):
		hex_tex.texture = load("res://assets/ui/lobby_level_hex.png")
	prog_wrap.add_child(hex_tex)

	_lvl_num_lbl = UIStyle.make_label("%d" % GameState.season_level, 16, Color.WHITE, 2)
	_lvl_num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lvl_num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lvl_num_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hex_tex.add_child(_lvl_num_lbl)

	# Bottom-Left: Cyan Chevron Striped Nameplate Texture
	var bot_left_m := MarginContainer.new()
	bot_left_m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bot_left_m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bot_left_m.grow_horizontal = Control.GROW_DIRECTION_END
	bot_left_m.add_theme_constant_override("margin_left", 42)
	bot_left_m.add_theme_constant_override("margin_bottom", 28)
	bot_left_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(bot_left_m)

	var nameplate_wrap := TextureRect.new()
	nameplate_wrap.custom_minimum_size = Vector2(285, 64)
	nameplate_wrap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nameplate_wrap.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/lobby_nameplate.png"):
		nameplate_wrap.texture = load("res://assets/ui/lobby_nameplate.png")
	bot_left_m.add_child(nameplate_wrap)

	var name_lbl := UIStyle.make_label("Bean Champion", 17, Color.WHITE, 2)
	name_lbl.position = Vector2(78, 4)
	name_lbl.size = Vector2(194, 50)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nameplate_wrap.add_child(name_lbl)

	# Bottom-Right: RED-HIGHLIGHTED WIDGET — △ Invite Players + Halftone Hot-Pink PLAY! Banner
	var bot_right_m := MarginContainer.new()
	bot_right_m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	bot_right_m.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bot_right_m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bot_right_m.add_theme_constant_override("margin_right", 28)
	bot_right_m.add_theme_constant_override("margin_bottom", 22)
	body.add_child(bot_right_m)

	var br_v := VBoxContainer.new()
	br_v.add_theme_constant_override("separation", 6)
	br_v.alignment = BoxContainer.ALIGNMENT_END
	bot_right_m.add_child(br_v)

	# △ Invite Players row (centered right above PLAY!)
	var inv_c := CenterContainer.new()
	br_v.add_child(inv_c)

	_invite_btn = Button.new()
	_invite_btn.flat = true
	_invite_btn.focus_mode = Control.FOCUS_NONE
	_invite_btn.custom_minimum_size = Vector2(215, 34)
	_invite_btn.pressed.connect(_open_party_modal)
	inv_c.add_child(_invite_btn)

	var inv_h := HBoxContainer.new()
	inv_h.set_anchors_preset(Control.PRESET_FULL_RECT)
	inv_h.alignment = BoxContainer.ALIGNMENT_CENTER
	inv_h.add_theme_constant_override("separation", 8)
	inv_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_invite_btn.add_child(inv_h)

	var tri_icon := TextureRect.new()
	tri_icon.custom_minimum_size = Vector2(26, 26)
	tri_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tri_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tri_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/ui/lobby_invite_icon.png"):
		tri_icon.texture = load("res://assets/ui/lobby_invite_icon.png")
	inv_h.add_child(tri_icon)

	var inv_lbl := UIStyle.make_label("Invite Players", 20, Color.WHITE, 5)
	inv_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inv_h.add_child(inv_lbl)

	# Exact Hot-Pink Halftone Slanted PLAY! TextureButton
	_play_btn = TextureButton.new()
	_play_btn.custom_minimum_size = Vector2(360, 82)
	_play_btn.ignore_texture_size = true
	_play_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/lobby_play_normal.png"):
		_play_btn.texture_normal = load("res://assets/ui/lobby_play_normal.png")
	if ResourceLoader.exists("res://assets/ui/lobby_play_hover.png"):
		_play_btn.texture_hover = load("res://assets/ui/lobby_play_hover.png")
		_play_btn.texture_focused = load("res://assets/ui/lobby_play_hover.png")
		_play_btn.texture_pressed = load("res://assets/ui/lobby_play_hover.png")
	_play_btn.pressed.connect(_on_play_pressed)
	br_v.add_child(_play_btn)

	# ── 3. INVITE PLAYERS / PARTY & SHOW CUSTOMIZER MODAL (Hidden until clicked!) ──
	_build_party_modal(ui)


func _add_currency_pill(parent: HBoxContainer, icon_path: String, val_text: String) -> Label:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.14, 0.18)
	sb.border_color = Color(0.88, 0.88, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	pill.add_theme_stylebox_override("panel", sb)
	parent.add_child(pill)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	pill.add_child(h)

	var ic := TextureRect.new()
	ic.custom_minimum_size = Vector2(22, 22)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(icon_path):
		ic.texture = load(icon_path)
	h.add_child(ic)

	var lbl := UIStyle.make_label(val_text, 17, Color.WHITE, 0)
	lbl.custom_minimum_size = Vector2(46, 0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(lbl)
	return lbl


func _build_party_modal(ui: CanvasLayer) -> void:
	_party_dim = ColorRect.new()
	_party_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_party_dim.color = Color(0.06, 0.06, 0.16, 0.78)
	_party_dim.visible = false
	ui.add_child(_party_dim)

	var mc := CenterContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_party_dim.add_child(mc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(920, 560)
	card.add_theme_stylebox_override("panel", UIStyle.make_glass_card(Color(1.0, 1.0, 1.0, 0.98), Color(0.12, 0.74, 0.96), 26))
	mc.add_child(card)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 12)
	card.add_child(mv)

	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.18, 0.56), Color.WHITE, 14, 2, 4))
	mv.add_child(hdr)
	var ht := UIStyle.make_label("INVITE PLAYERS & CUSTOMIZE SHOW", 22, Color.WHITE, 4)
	ht.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_child(ht)

	# Squad Invite Controls
	var sq_h := HBoxContainer.new()
	sq_h.add_theme_constant_override("separation", 10)
	mv.add_child(sq_h)

	_squad_status_lbl = UIStyle.make_label("Party: Solo (1 / 3 Beans)", 16, Color(0.14, 0.12, 0.36), 0)
	_squad_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sq_h.add_child(_squad_status_lbl)

	var add_bot_btn := Button.new()
	add_bot_btn.text = "+ ADD SQUAD BEAN"
	add_bot_btn.custom_minimum_size = Vector2(200, 40)
	UIStyle.style_button(add_bot_btn, Color(0.14, 0.78, 0.44), Color(0.22, 0.88, 0.54), Color.WHITE, 12, 15)
	add_bot_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		_squad_count = mini(2, _squad_count + 1)
		_refresh_squad_visuals()
	)
	sq_h.add_child(add_bot_btn)

	var clr_bot_btn := Button.new()
	clr_bot_btn.text = "SOLO ONLY"
	clr_bot_btn.custom_minimum_size = Vector2(140, 40)
	UIStyle.style_button(clr_bot_btn, Color(0.42, 0.44, 0.54), Color(0.54, 0.56, 0.66), Color.WHITE, 12, 15)
	clr_bot_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click")
		_squad_count = 0
		_refresh_squad_visuals()
	)
	sq_h.add_child(clr_bot_btn)

	_mute_btn = Button.new()
	_mute_btn.text = "MUSIC: ON"
	_mute_btn.custom_minimum_size = Vector2(140, 40)
	UIStyle.style_button(_mute_btn, Color(0.12, 0.74, 0.96), Color(0.22, 0.84, 1.0), Color.WHITE, 12, 15)
	_mute_btn.pressed.connect(func() -> void:
		AudioManager.music_muted = not AudioManager.music_muted
		if AudioManager.music_muted:
			AudioManager.stop_bgm()
			_mute_btn.text = "MUSIC: OFF"
		else:
			AudioManager.play_bgm("lobby")
			_mute_btn.text = "MUSIC: ON"
	)
	sq_h.add_child(_mute_btn)

	# Columns: Left = 7 Beans, Right = 14 Rounds
	var cols_h := HBoxContainer.new()
	cols_h.add_theme_constant_override("separation", 16)
	cols_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mv.add_child(cols_h)

	var left_v := VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(270, 0)
	left_v.add_theme_constant_override("separation", 6)
	cols_h.add_child(left_v)
	left_v.add_child(UIStyle.make_label("SELECT BEAN", 15, Color(0.14, 0.12, 0.36), 0))
	for i in range(GameState.characters.size()):
		var ch: Dictionary = GameState.characters[i]
		var cb := Button.new()
		cb.text = ch["name"]
		cb.custom_minimum_size = Vector2(0, 40)
		UIStyle.style_white_pill_button(cb, ch["accent"], Color(0.14, 0.12, 0.36), 12, 14)
		var idx := i
		cb.pressed.connect(func() -> void:
			AudioManager.play("ui_click")
			GameState.selected_character_index = idx
			_cheer_timer = 1.2
			_refresh_selection_visuals()
		)
		left_v.add_child(cb)
		_char_buttons.append(cb)

	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 6)
	cols_h.add_child(right_v)
	right_v.add_child(UIStyle.make_label("SELECT SHOW ROUND (%d ROUNDS)" % GameState.levels.size(), 15, Color(0.14, 0.12, 0.36), 0))

	var lscroll := ScrollContainer.new()
	lscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_child(lscroll)

	var lgrid := GridContainer.new()
	lgrid.columns = 2
	lgrid.add_theme_constant_override("h_separation", 8)
	lgrid.add_theme_constant_override("v_separation", 6)
	lgrid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lscroll.add_child(lgrid)

	for i in range(GameState.levels.size()):
		var lv: Dictionary = GameState.levels[i]
		var lb := Button.new()
		lb.text = "%s [%s]" % [lv["name"], lv["mode"]]
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.custom_minimum_size = Vector2(0, 38)
		UIStyle.style_white_pill_button(lb, lv["color"], Color(0.14, 0.12, 0.36), 12, 13)
		var idx := i
		lb.pressed.connect(func() -> void:
			AudioManager.play("ui_click")
			GameState.selected_level_index = idx
			_refresh_selection_visuals()
		)
		lgrid.add_child(lb)
		_show_lvl_buttons.append(lb)

	var cc := CenterContainer.new()
	mv.add_child(cc)
	var close_btn := Button.new()
	close_btn.text = "DONE [B / ESC]"
	close_btn.custom_minimum_size = Vector2(220, 44)
	UIStyle.style_button(close_btn, Color(0.98, 0.18, 0.56), Color(1.0, 0.32, 0.64), Color.WHITE, 14, 16)
	close_btn.pressed.connect(_close_party_modal)
	cc.add_child(close_btn)


func _open_party_modal() -> void:
	AudioManager.play("ui_click")
	_party_dim.visible = true
	_refresh_squad_visuals()
	_char_buttons[GameState.selected_character_index].grab_focus()


func _close_party_modal() -> void:
	_party_dim.visible = false
	_play_btn.grab_focus()


func _refresh_squad_visuals() -> void:
	_squad_status_lbl.text = "Party: %d / 3 Beans Ready" % (1 + _squad_count)
	var idx_pod := 0
	for child in get_children():
		if child.has_meta("is_squad_pod"):
			child.visible = idx_pod < _squad_count
			idx_pod += 1
	for i in range(_squad_holders.size()):
		var active := i < _squad_count
		_squad_holders[i].visible = active
		if active and _squad_holders[i].get_child_count() == 0:
			var ch_idx := (GameState.selected_character_index + i + 1) % GameState.characters.size()
			var p: String = GameState.characters[ch_idx]["path"]
			if ResourceLoader.exists(p):
				var inst: Node3D = load(p).instantiate()
				inst.rotation.y = 0.0
				_squad_holders[i].add_child(inst)
				_squad_anims[i].bind(inst)


func _refresh_selection_visuals() -> void:
	var ch := GameState.get_selected_character()
	for i in range(_char_buttons.size()):
		var c: Dictionary = GameState.characters[i]
		_char_buttons[i].text = ("★ " if i == GameState.selected_character_index else "") + String(c["name"])
	for i in range(_show_lvl_buttons.size()):
		var lv: Dictionary = GameState.levels[i]
		_show_lvl_buttons[i].text = ("▶ " if i == GameState.selected_level_index else "") + "%s [%s]" % [lv["name"], lv["mode"]]

	for c in _main_bean_holder.get_children():
		c.queue_free()
	var path: String = ch["path"]
	if ResourceLoader.exists(path):
		var inst: Node3D = load(path).instantiate()
		# Blender -Y front exports to glTF +Z; camera is at +Z, so 0.0 faces camera directly!
		inst.rotation.y = 0.0
		_main_bean_holder.add_child(inst)
		_main_anim.bind(inst)


func _unhandled_input(event: InputEvent) -> void:
	if _party_dim.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_game"):
			get_viewport().set_input_as_handled()
			_close_party_modal()
		return
	if event.is_action_pressed("dive_lunge") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I):
		get_viewport().set_input_as_handled()
		_open_party_modal()


func _process(delta: float) -> void:
	if _cheer_timer > 0.0:
		_cheer_timer -= delta
	_main_anim.animate_locomotion(delta, 0.0, true, false, false, _cheer_timer > 0.0)
	for i in range(_squad_anims.size()):
		if _squad_holders[i].visible:
			_squad_anims[i].animate_locomotion(delta, 0.0, true, false, false, false)


func _on_play_pressed() -> void:
	AudioManager.play("ui_click")
	GameState.has_seen_controls_once = true
	GameState.launch_level_with_loading(GameState.selected_level_index)
