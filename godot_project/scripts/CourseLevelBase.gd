class_name CourseLevelBase
extends Node3D

enum Mode { RACE, CLIMB_SURVIVAL, CROWN_FINAL, RING_SURVIVAL }

var level_mode: int = Mode.RACE
var round_title: String = "SHOW ROUND — RACE"
var start_banner: String = "GO!"
var qualify_limit: int = 8
var bot_count: int = 19
var finish_z: float = -180.0
var survival_duration: float = 45.0
var slime_y_start: float = -3.5
var slime_rise_speed: float = 0.0
var slime_max_y: float = 20.0
var ring_sweeper_accel: bool = false

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _waypoints: Array[Vector3] = []
var _hoverboards: Array[Dictionary] = []
var _seesaws: Array[AnimatableBody3D] = []
var _moving_sweepers: Array[Obstacles.SweeperArm] = []
var _drop_tiles: Array[Node3D] = []
var _crown_visual: Node3D
var _slime_mesh: MeshInstance3D

var _seesaw_t: float = 0.0
var _crown_base_y: float = 0.0
var _qualified_count: int = 0
var _alive_bots: int = 0
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _slime_y: float = -3.5
var _drop_timer: float = 0.0


func _ready() -> void:
	AudioManager.play_bgm("race")
	_slime_y = slime_y_start
	_setup_course_params()
	_slime_mesh = EnvironmentHelper.setup_candy_world(self, slime_y_start)
	if slime_rise_speed > 0.0:
		_build_rising_slime_plane()
	_build_course_geometry()
	_spawn_beans()
	_setup_hud()
	_run_countdown()


func _setup_course_params() -> void:
	pass


func _build_course_geometry() -> void:
	pass


func _build_rising_slime_plane() -> void:
	var sm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(320, 320)
	pm.subdivide_width = 20
	pm.subdivide_depth = 20
	sm.mesh = pm
	sm.position = Vector3(0, _slime_y, -60.0)
	sm.material_override = EnvironmentHelper.make_slime_shader_mat()
	add_child(sm)
	_slime_mesh = sm


func _spawn_beans() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = _slime_y + 0.3
	_player.fell_in_slime.connect(_on_player_slimed)
	add_child(_player)

	var bmode := BotBean.Mode.SURVIVAL if level_mode == Mode.RING_SURVIVAL else BotBean.Mode.RACE
	for i in range(bot_count):
		var bot := BotBean.new()
		bot.mode = bmode
		var sp := Vector3(-6.8 + (i % 5) * 3.4, 1.0, -1.5 - (i / 5) * 2.0)
		if level_mode == Mode.RING_SURVIVAL:
			var ang := (float(i) / float(maxi(1, bot_count))) * TAU
			var rad := randf_range(5.0, 11.5)
			sp = Vector3(cos(ang) * rad, 1.0, sin(ang) * rad)
		bot.position = sp
		bot.spawn_point = sp
		bot.waypoints = _waypoints
		bot.slime_limit_y = _slime_y + 0.3
		bot.fell_in_slime.connect(func(b: BotBean) -> void:
			if level_mode == Mode.RING_SURVIVAL or level_mode == Mode.CLIMB_SURVIVAL:
				_eliminate_bot(b)
			else:
				b.respawn_at_checkpoint()
		)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _on_player_slimed() -> void:
	if _ended:
		return
	if level_mode == Mode.RING_SURVIVAL or level_mode == Mode.CLIMB_SURVIVAL:
		_ended = true
		_player.can_move = false
		AudioManager.play("eliminated", 0.0)
		GameState.record_round_result(false, false, 45, 75)
		_hud.show_result(false, "ELIMINATED!", "You fell into the pink slime!")
	else:
		_hud.show_toast("SLIMED! RESPAWNING...")
		_player.respawn_at_checkpoint()


func _eliminate_bot(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d / %d" % [_alive_bots + 1, bot_count + 1])
	if _alive_bots <= 0:
		_win_survival_round()


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	if level_mode == Mode.RING_SURVIVAL or level_mode == Mode.CLIMB_SURVIVAL:
		_hud.set_round_info(round_title, "ALIVE: %d / %d" % [_alive_bots + 1, bot_count + 1])
	elif level_mode == Mode.CROWN_FINAL:
		_hud.set_round_info(round_title, "FIRST TO CROWN WINS!")
	else:
		_hud.set_round_info(round_title, "QUALIFIED: 0 / %d" % qualify_limit)
	_hud.restart_requested.connect(func() -> void: GameState.launch_level_with_loading(GameState.selected_level_index))
	_hud.home_requested.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/HomeScreen.tscn"))
	_hud.next_round_requested.connect(func() -> void:
		GameState.launch_level_with_loading((GameState.selected_level_index + 1) % GameState.levels.size())
	)


func _run_countdown() -> void:
	_player.can_move = false
	for step in ["3", "2", "1"]:
		_hud.show_banner(step, Color(1.0, 0.86, 0.14))
		AudioManager.play("countdown", 0.0)
		await get_tree().create_timer(0.8).timeout
	_hud.show_banner(start_banner, Color(0.28, 1.0, 0.56))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.85).timeout
	if not _ended:
		_hud.show_banner("")


func _physics_process(delta: float) -> void:
	_seesaw_t += 1.55 * delta
	for i in range(_seesaws.size()):
		var sign_v := 1.0 if i % 2 == 0 else -1.0
		_seesaws[i].rotation.z = sin(_seesaw_t + float(i) * 0.6) * deg_to_rad(13.5) * sign_v

	for h in _hoverboards:
		var hb: AnimatableBody3D = h["body"]
		hb.position.z += h["dir"] * h["speed"] * delta
		if hb.position.z <= h["min_z"]:
			h["dir"] = 1.0
		elif hb.position.z >= h["max_z"]:
			h["dir"] = -1.0

	if _crown_visual:
		_crown_visual.rotate_y(2.0 * delta)
		if level_mode == Mode.CROWN_FINAL:
			_crown_visual.position.y = _crown_base_y + sin(Time.get_ticks_msec() * 0.004) * 0.35

	if not _active or _ended:
		return

	_elapsed += delta
	_hud.set_timer(_elapsed)

	if slime_rise_speed > 0.0:
		_slime_y = minf(slime_max_y, _slime_y + slime_rise_speed * delta)
		_slime_mesh.position.y = _slime_y
		_player.slime_limit_y = _slime_y - 0.1
		for b in _bots:
			b.slime_limit_y = _slime_y - 0.1

	if level_mode == Mode.RING_SURVIVAL:
		if ring_sweeper_accel:
			for sw in _moving_sweepers:
				sw.rot_speed += (0.045 if sw.rot_speed >= 0.0 else -0.045) * delta
		if _drop_tiles.size() > 0:
			_drop_timer += delta
			if _drop_timer >= 4.2:
				_drop_timer = 0.0
				var tile: Node3D = _drop_tiles.pop_back()
				if is_instance_valid(tile):
					var tw := create_tween()
					tw.tween_property(tile, "position:y", tile.position.y - 10.0, 1.1)
					tw.tween_callback(tile.queue_free)
		if _elapsed >= survival_duration:
			_win_survival_round()
	else:
		var denom := maxf(10.0, absf(finish_z))
		_hud.set_race_progress((-_player.global_position.z / denom) * 100.0)


func _win_survival_round() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	_player.celebrating = true
	AudioManager.play("win", 0.0)
	var is_final := round_title.find("FINAL") >= 0
	GameState.record_round_result(true, is_final, 240 if is_final else 170, 220)
	_hud.show_result(true, "CROWN CHAMPION!" if is_final else "QUALIFIED!", "Outlasted the arena in %.1fs! (+%d Kudos)" % [_elapsed, 240 if is_final else 170])


func _on_finish_area_entered(body: Node3D) -> void:
	if _ended:
		return
	if level_mode == Mode.CROWN_FINAL:
		if body == _player:
			_ended = true
			_player.can_move = false
			_player.celebrating = true
			GameState.record_round_result(true, true, 300, 260)
			AudioManager.play("win", 0.0)
			_hud.set_status("CROWN CLAIMED!")
			_hud.show_result(true, "CROWN CHAMPION!", "You grabbed the Golden Crown in %.1fs! (+1 Crown, +300 Kudos)" % _elapsed)
		elif body is BotBean:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 65, 95)
			_hud.set_status("CROWN LOST!")
			_hud.show_result(false, "CROWN LOST!", "A rival bean touched the Crown first in %.1fs!" % _elapsed)
		return

	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		var won_crown := (_qualified_count == 1) or (level_mode == Mode.CLIMB_SURVIVAL)
		GameState.record_round_result(true, won_crown, 175, 190)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Finished in %.1fs! (+175 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, qualify_limit])
		if _qualified_count >= qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 45, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d qualification spots filled!" % qualify_limit)


# ── MODULAR LONG-COURSE BUILDING HELPERS ──

func add_start_deck(top_col: Color, trim_col: Color, width: float = 19.0, length: float = 12.0, z_center: float = -6.0) -> void:
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, z_center), Vector3(width, 1.0, length), top_col, trim_col, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, z_center - length * 0.5 + 1.5), Vector3(width - 1.0, 0.08, 2.0), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())


func add_checkpoint(pos: Vector3, width: float = 19.0, msg: String = "CHECKPOINT!") -> void:
	var area := Area3D.new()
	area.position = pos + Vector3(0, 1.5, 0)
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(width, 4.5, 4.0)
	col.shape = bs
	area.add_child(col)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body == _player:
			var cp := pos + Vector3(0, 1.2, 0)
			if _player.spawn_point.distance_to(cp) > 1.5:
				_player.spawn_point = cp
				_hud.show_toast(msg)
		elif body is BotBean:
			body.spawn_point = pos + Vector3(randf_range(-3.2, 3.2), 1.2, 0.0)
	)
	add_child(area)


func add_finish_deck(center: Vector3, top_col: Color, trim_col: Color, crown_col: Color, is_crown_grab: bool = false) -> void:
	EnvironmentHelper.add_styled_deck(self, center + Vector3(0, -0.6, 0), Vector3(20, 1.2, 16), top_col, trim_col, true)
	EnvironmentHelper.add_box_platform(self, center + Vector3(0, 0.04, 5.0), Vector3(19, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	if not is_crown_grab:
		var fin := Area3D.new()
		fin.position = center + Vector3(0, 1.8, 0.5)
		fin.collision_mask = 2
		var fc := CollisionShape3D.new()
		var fbs := BoxShape3D.new()
		fbs.size = Vector3(19, 5.0, 7.0)
		fc.shape = fbs
		fin.add_child(fc)
		fin.body_entered.connect(_on_finish_area_entered)
		add_child(fin)

	var ped_pos := center + Vector3(0, 0.6, -4.5)
	if is_crown_grab:
		var bpad := Obstacles.BounceDrum.create(center + Vector3(0, 0.0, 2.5), 2.3)
		bpad.launch_y = 15.5
		add_child(bpad)
		EnvironmentHelper.add_cylinder_platform(self, center + Vector3(0, 2.5, -4.5), 3.4, 1.2, top_col, 28)
		ped_pos = center + Vector3(0, 3.6, -4.5)

	EnvironmentHelper.add_cylinder_platform(self, ped_pos, 1.9, 1.2, trim_col)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.45
	cm.bottom_radius = 1.0
	cm.height = 1.25
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_base_y = ped_pos.y + 1.8
	_crown_visual.position = Vector3(ped_pos.x, _crown_base_y, ped_pos.z)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(crown_col, 0.15, 0.85, crown_col, 0.42)
	add_child(_crown_visual)

	if is_crown_grab:
		var cr := Area3D.new()
		cr.position = Vector3(ped_pos.x, _crown_base_y, ped_pos.z)
		cr.collision_mask = 2
		var cshape := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 2.6
		cshape.shape = sp
		cr.add_child(cshape)
		cr.body_entered.connect(_on_finish_area_entered)
		add_child(cr)


func add_seesaw_pair(pos: Vector3, col1: Color, col2: Color, len_z: float = 12.5) -> void:
	for sx in [-4.8, 4.8]:
		var ss := AnimatableBody3D.new()
		ss.position = pos + Vector3(sx, 0.35, 0)
		ss.sync_to_physics = true
		var sc := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = Vector3(8.2, 0.58, len_z)
		sc.shape = sb
		ss.add_child(sc)
		var sm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(8.2, 0.58, len_z)
		sm.mesh = bm
		sm.material_override = EnvironmentHelper.make_vinyl_mat(col1 if sx < 0 else col2)
		ss.add_child(sm)
		add_child(ss)
		_seesaws.append(ss)


func add_hover_ferry(start_pos: Vector3, max_z: float, min_z: float, speed: float, deck_col: Color, glow_col: Color) -> void:
	var hb := AnimatableBody3D.new()
	hb.position = start_pos
	hb.sync_to_physics = true
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(14.5, 0.8, 11.5)
	cs.shape = bs
	hb.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(14.5, 0.8, 11.5)
	mi.mesh = bm
	mi.material_override = EnvironmentHelper.make_vinyl_mat(deck_col, 0.22, 0.6)
	hb.add_child(mi)
	var glow := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(13.6, 0.14, 10.6)
	glow.mesh = gm
	glow.position.y = 0.42
	glow.material_override = EnvironmentHelper.make_vinyl_mat(glow_col, 0.16, 0.8, glow_col, 0.45)
	hb.add_child(glow)
	add_child(hb)
	_hoverboards.append({"body": hb, "max_z": max_z, "min_z": min_z, "speed": speed, "dir": -1.0})


func add_door_wall(z_pos: float, y_base: float, count: int, real_cnt: int, door_col: Color, frame_col: Color) -> void:
	var door_w := 3.25
	var span := float(count) * door_w
	for k in range(count + 1):
		var px := -span * 0.5 + float(k) * door_w
		EnvironmentHelper.add_box_platform(self, Vector3(px, y_base + 2.2, z_pos), Vector3(0.75, 4.4, 1.2), frame_col)
	EnvironmentHelper.add_box_platform(self, Vector3(0, y_base + 4.75, z_pos), Vector3(span + 1.2, 1.1, 1.4), door_col)
	var flags: Array[bool] = []
	for i in range(count):
		flags.append(i < real_cnt)
	flags.shuffle()
	for i in range(count):
		var dx := -span * 0.5 + door_w * 0.5 + float(i) * door_w
		add_child(Obstacles.BreakableDoor.create(Vector3(dx, y_base, z_pos), flags[i], door_col))
