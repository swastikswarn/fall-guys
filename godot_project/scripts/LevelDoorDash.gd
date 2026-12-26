extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _qualified_count: int = 0
var _qualify_limit: int = 10
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-24, 7, -18), Vector3(24, 8, -48),
		Vector3(-24, 9, -86), Vector3(24, 8, -124),
		Vector3(-24, 11, -162),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -58.0, -104.0, -152.0], 24.0)
	_build_door_dash()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_door_dash() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.48, 0.22, 0.92)
	var mint := Color(0.20, 0.88, 0.62)
	var orange := Color(1.0, 0.50, 0.10)

	# Huge Carnival Highway Deck (z = 0 .. -174)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -84.0), Vector3(24.0, 1.0, 174.0), cyan, yellow, true)
	EnvironmentHelper.add_safety_fence(self, Vector3(-11.8, 0.0, -84.0), 172.0)
	EnvironmentHelper.add_safety_fence(self, Vector3(11.8, 0.0, -84.0), 172.0)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -10.0), Vector3(22.5, 0.08, 2.0), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# 7 Funneling Multi-Door Walls (7 -> 6 -> 6 -> 5 -> 5 -> 4 -> 3 doors!)
	var wall_specs := [
		[-22.0, 7, 3, pink],
		[-44.0, 6, 3, cyan],
		[-66.0, 6, 2, mint],
		[-92.0, 5, 2, yellow],
		[-114.0, 5, 2, orange],
		[-136.0, 4, 1, pink],
		[-156.0, 3, 1, purple],
	]
	for spec in wall_specs:
		var wz: float = spec[0]
		var count: int = spec[1]
		var real_cnt: int = spec[2]
		var header_col: Color = spec[3]
		var door_w := 3.25
		var span := float(count) * door_w
		for k in range(count + 1):
			var px := -span * 0.5 + float(k) * door_w
			EnvironmentHelper.add_box_platform(self, Vector3(px, 2.2, wz), Vector3(0.75, 4.4, 1.2), purple)
		EnvironmentHelper.add_box_platform(self, Vector3(0, 4.75, wz), Vector3(span + 1.2, 1.1, 1.4), header_col)
		var flags: Array[bool] = []
		for d_idx in range(count):
			flags.append(d_idx < real_cnt)
		flags.shuffle()
		for d_idx in range(count):
			var dx := -span * 0.5 + door_w * 0.5 + float(d_idx) * door_w
			add_child(Obstacles.BreakableDoor.create(Vector3(dx, 0.0, wz), flags[d_idx], orange if d_idx % 2 == 0 else yellow))

	# Fun Carnival Hazards BETWEEN the door walls!
	add_child(Obstacles.BounceDrum.create(Vector3(-4.5, 0.0, -33.0), 1.6))
	add_child(Obstacles.BounceDrum.create(Vector3(4.5, 0.0, -33.0), 1.6))
	for dp in [Vector3(-5.0, 0, -55), Vector3(5.0, 0, -55), Vector3(0.0, 0, -78), Vector3(-5.5, 0, -103), Vector3(5.5, 0, -103)]:
		EnvironmentHelper.add_donut_bumper(self, dp, pink if int(absf(dp.z)) % 2 == 1 else cyan)

	add_child(Obstacles.SpinTurntable.create(Vector3(0.0, 0.08, -79.0), 5.2, yellow, 2.1))
	add_child(Obstacles.SwingHammer.create(Vector3(-4.2, 0.0, -125.0), 3.1, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(4.2, 0.0, -125.0), 3.1, 2.8))
	add_child(Obstacles.BigFan.create(Vector3(0.0, 0.0, -146.0), 4.8, 2.8))

	# Halfway Checkpoint at z = -82
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 1.5, -83.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(22, 4.5, 4.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 1.2, -83.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("CARNIVAL CHECKPOINT!")
	)
	add_child(cp_area)

	# Finish Stadium & Crown (z = -176)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -176.0), Vector3(22, 1.2, 16), mint, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.24, -171.0), Vector3(20, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 2.2, -175.0)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(20, 5.0, 7.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 1.2, -180.5), 2.0, 1.2, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.35
	cm.bottom_radius = 0.95
	cm.height = 1.15
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 2.8, -180.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(yellow, 0.15, 0.8, yellow, 0.38)
	add_child(_crown_visual)


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -3.5)
	_player.spawn_point = Vector3(0, 1.2, -3.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SLIMED! RESPAWNING...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 1.0, -22.0),
		Vector3(0, 1.0, -44.0),
		Vector3(0, 1.0, -66.0),
		Vector3(0, 1.0, -92.0),
		Vector3(0, 1.0, -114.0),
		Vector3(0, 1.0, -136.0),
		Vector3(0, 1.0, -156.0),
		Vector3(0, 1.0, -175.0),
	]
	for i in range(23):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-8.5 + (i % 6) * 3.4, 1.0, -2.0 - (i / 6) * 2.1)
		bot.position = sp
		bot.spawn_point = sp
		bot.waypoints = wps
		bot.slime_limit_y = -2.8
		bot.fell_in_slime.connect(func(b: BotBean) -> void: b.respawn_at_checkpoint())
		add_child(bot)
		_bots.append(bot)


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("DOOR DASH CARNIVAL — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("SMASH THOSE DOORS!", Color(1.0, 0.56, 0.14))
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
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 175.0) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		GameState.record_round_result(true, _qualified_count == 1, 165, 180)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Smashed through 7 Door Walls in %.1fs! (+165 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 40, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d Door Dash Carnival spots filled!" % _qualify_limit)
