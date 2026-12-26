extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _qualified_count: int = 0
var _qualify_limit: int = 8
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-20, 6, -12), Vector3(20, 8, -32),
		Vector3(-22, 14, -64), Vector3(22, 20, -104),
		Vector3(-22, 26, -142),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -56.0, -96.0, -144.0], 22.0)
	_build_fruit_chute()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_fruit_chute() -> void:
	var cyan := Color(0.08, 0.78, 0.94)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.50, 0.22, 0.92)
	var orange := Color(1.0, 0.46, 0.12)

	# Start Pad
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -5.0), Vector3(18, 1.0, 10), cyan, yellow, true)
	add_child(Obstacles.BounceDrum.create(Vector3(-5.8, 0.0, -8.5), 1.45))
	add_child(Obstacles.BounceDrum.create(Vector3(5.8, 0.0, -8.5), 1.45))

	# Stage 1: 82m Uphill Reverse Conveyor Chute (z = -10 .. -90, y = 0 .. 16.0)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 8.0, -50.0), Vector3(16.5, 1.1, 82.0), 5.0, 1.0, Vector3(11.2, 0.0, 0.0), orange))
	EnvironmentHelper.add_box_platform(self, Vector3(-8.8, 9.4, -50.0), Vector3(1.0, 3.0, 82.0), pink, Vector3(11.2, 0.0, 0.0))
	EnvironmentHelper.add_box_platform(self, Vector3(8.8, 9.4, -50.0), Vector3(1.0, 3.0, 82.0), pink, Vector3(11.2, 0.0, 0.0))

	# Protective Donut Bumpers (Stage 1)
	var dcols := [pink, purple, Color(0.20, 0.88, 0.62), Color(0.98, 0.42, 0.12)]
	var z_list1 := [-22.0, -38.0, -54.0, -70.0, -84.0]
	for idx in range(z_list1.size()):
		var z_pos: float = z_list1[idx]
		var y_h := (absf(z_pos) - 10.0) * 0.20 + 0.2
		var x_pos := -3.8 if idx % 2 == 0 else 3.8
		EnvironmentHelper.add_donut_bumper(self, Vector3(x_pos, y_h, z_pos), dcols[idx % dcols.size()])

	# Mid-Course Recovery Sanctuary + Checkpoint (z = -96, y = 16.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 15.6, -96.0), Vector3(18.5, 1.1, 12.0), purple, cyan, true)
	add_child(Obstacles.BounceDrum.create(Vector3(-5.8, 16.2, -99.5), 1.45))
	add_child(Obstacles.BounceDrum.create(Vector3(5.8, 16.2, -99.5), 1.45))
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 17.5, -96.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(18.0, 4.5, 6.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 17.2, -96.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("HALFWAY CHECKPOINT!")
	)
	add_child(cp_area)

	# Stage 2: 56m Final Uphill Conveyor + Swinging Hammer (z = -102 .. -158, y = 16.2 .. 27.6)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 21.8, -130.0), Vector3(16.0, 1.1, 56.0), 5.4, 1.0, Vector3(11.6, 0.0, 0.0), pink))
	EnvironmentHelper.add_box_platform(self, Vector3(-8.5, 23.2, -130.0), Vector3(1.0, 3.0, 56.0), cyan, Vector3(11.6, 0.0, 0.0))
	EnvironmentHelper.add_box_platform(self, Vector3(8.5, 23.2, -130.0), Vector3(1.0, 3.0, 56.0), cyan, Vector3(11.6, 0.0, 0.0))
	for idx in range(3):
		var z2 := -114.0 - idx * 16.0
		var y2 := 16.2 + (absf(z2) - 102.0) * 0.205
		EnvironmentHelper.add_donut_bumper(self, Vector3(3.6 if idx % 2 == 0 else -3.6, y2, z2), dcols[(idx + 2) % dcols.size()])

	# 20 Giant Rolling Fruits/Boulders raining down both chutes!
	var fruit_cols := [pink, yellow, Color(0.18, 0.84, 0.46), orange]
	for b_idx in range(12):
		var bx := -5.8 + (b_idx % 5) * 2.9
		var bz := -86.0 + (b_idx / 5) * 20.0
		add_child(Obstacles.RollingBoulder.create(Vector3(bx, 19.5, bz), 1.35, fruit_cols[b_idx % fruit_cols.size()]))
	for b_idx in range(8):
		var bx := -5.2 + (b_idx % 4) * 3.4
		var bz := -152.0 + (b_idx / 4) * 18.0
		add_child(Obstacles.RollingBoulder.create(Vector3(bx, 31.0, bz), 1.35, fruit_cols[(b_idx + 1) % fruit_cols.size()]))

	# Summit Finish Deck
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 27.6, -165.0), Vector3(19, 1.2, 14), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 28.24, -160.5), Vector3(18, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 30.0, -163.5)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(18, 5.0, 6.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 28.8, -168.5), 1.8, 1.1, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 0.95
	cm.height = 1.1
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 30.4, -168.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(yellow, 0.15, 0.8, yellow, 0.38)
	add_child(_crown_visual)


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SLIMED! RESPAWNING...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 2.0, -20.0),
		Vector3(0, 8.0, -52.0),
		Vector3(0, 16.5, -96.0),
		Vector3(0, 22.0, -128.0),
		Vector3(0, 28.5, -163.0),
	]
	for i in range(19):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-6.8 + (i % 5) * 3.4, 1.0, -1.5 - (i / 5) * 2.0)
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
	_hud.set_round_info("FRUIT CHUTE SPRINT — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("SPRINT UP!", Color(0.30, 1.0, 0.58))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.8).timeout
	if not _ended:
		_hud.show_banner("")


func _physics_process(delta: float) -> void:
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 163.5) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		GameState.record_round_result(true, _qualified_count == 1, 140, 150)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "You conquered Fruit Chute Sprint in %.1fs! (+140 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			_hud.show_result(false, "ELIMINATED!", "All %d Fruit Chute spots were taken!" % _qualify_limit)
