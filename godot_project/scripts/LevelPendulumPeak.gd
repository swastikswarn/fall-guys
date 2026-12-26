extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _seesaws: Array[AnimatableBody3D] = []
var _seesaw_t: float = 0.0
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
		Vector3(-22, 7, -14), Vector3(24, 9, -40),
		Vector3(-24, 10, -78), Vector3(24, 8, -118),
		Vector3(-22, 12, -154),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -56.0, -104.0, -152.0], 24.0)
	_build_pendulum_peak()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_pendulum_peak() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.48, 0.22, 0.92)
	var mint := Color(0.20, 0.88, 0.62)
	var orange := Color(1.0, 0.48, 0.10)

	# Zone 1: Start Deck (z = 0 .. -12)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -6), Vector3(19, 1.0, 12), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -10.5), Vector3(18, 0.08, 2.0), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# Zone 2: Quad Giant Tilting See-Saws (z = -14 .. -48)
	for row_idx in range(2):
		var sz := -21.0 - row_idx * 15.0
		for sx in [-4.8, 4.8]:
			var ss := AnimatableBody3D.new()
			ss.position = Vector3(sx, 0.35, sz)
			ss.sync_to_physics = true
			var sc := CollisionShape3D.new()
			var sbox := BoxShape3D.new()
			sbox.size = Vector3(8.2, 0.58, 12.0)
			sc.shape = sbox
			ss.add_child(sc)
			var sm := MeshInstance3D.new()
			var sbm := BoxMesh.new()
			sbm.size = Vector3(8.2, 0.58, 12.0)
			sm.mesh = sbm
			sm.material_override = EnvironmentHelper.make_vinyl_mat(pink if sx < 0 else yellow)
			ss.add_child(sm)
			add_child(ss)
			_seesaws.append(ss)

	# Zone 3: Mid-Ridge Sanctuary Checkpoint + Pendulum Hammer Alley & Donut Pinball (z = -46 .. -86)
	_add_checkpoint(Vector3(0, 1.5, -48.0), Vector3(19, 4, 3.0), Vector3(0, 1.2, -48.0), "RIDGE CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -66.0), Vector3(19, 1.0, 40.0), purple, cyan, true)
	add_child(Obstacles.SwingHammer.create(Vector3(-4.0, 0.0, -54.0), 3.1, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(4.0, 0.0, -54.0), 3.1, 2.9))
	add_child(Obstacles.SwingHammer.create(Vector3(0.0, 0.0, -64.0), 3.4, 1.5))
	add_child(Obstacles.SwingHammer.create(Vector3(-4.0, 0.0, -75.0), 3.2, 0.7))
	add_child(Obstacles.SwingHammer.create(Vector3(4.0, 0.0, -75.0), 3.2, 3.6))
	for dp in [Vector3(-4.5, 0.0, -59.5), Vector3(4.5, 0.0, -59.5), Vector3(0.0, 0.0, -69.5), Vector3(-5.0, 0.0, -81.0), Vector3(5.0, 0.0, -81.0)]:
		EnvironmentHelper.add_donut_bumper(self, dp, pink if int(absf(dp.z)) % 2 == 0 else yellow)

	# Zone 4: Twin Spinning Fans & Second Tilting See-Saw Bridge (z = -88 .. -124)
	_add_checkpoint(Vector3(0, 1.5, -87.0), Vector3(19, 4, 3.0), Vector3(0, 1.2, -87.0), "SKY BRIDGE CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(-4.6, -0.5, -97.0), Vector3(7.4, 1.0, 16.0), mint, yellow, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(4.6, -0.5, -97.0), Vector3(7.4, 1.0, 16.0), mint, yellow, false)
	add_child(Obstacles.BigFan.create(Vector3(-4.6, 0.0, -97.0), 4.6, 2.5))
	add_child(Obstacles.BigFan.create(Vector3(4.6, 0.0, -97.0), 4.6, -2.5))

	for sx in [-4.8, 4.8]:
		var ss2 := AnimatableBody3D.new()
		ss2.position = Vector3(sx, 0.35, -114.0)
		ss2.sync_to_physics = true
		var sc2 := CollisionShape3D.new()
		var sbox2 := BoxShape3D.new()
		sbox2.size = Vector3(8.2, 0.58, 13.0)
		sc2.shape = sbox2
		ss2.add_child(sc2)
		var sm2 := MeshInstance3D.new()
		var sbm2 := BoxMesh.new()
		sbm2.size = Vector3(8.2, 0.58, 13.0)
		sm2.mesh = sbm2
		sm2.material_override = EnvironmentHelper.make_vinyl_mat(cyan if sx < 0 else orange)
		ss2.add_child(sm2)
		add_child(ss2)
		_seesaws.append(ss2)

	# Zone 5: Uphill Royal Drawbridge & Sweeper Crown Gate (z = -124 .. -164)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -125.5), Vector3(18, 1.0, 8.0), purple, yellow, true)
	_add_checkpoint(Vector3(0, 1.5, -125.5), Vector3(18, 4, 3.0), Vector3(0, 1.2, -125.5), "CASTLE DRAWBRIDGE!")
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 1.9, -139.0), Vector3(15.5, 0.9, 21.0), 4.8, -1.0, Vector3(12.0, 0.0, 0.0), mint))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 1.8, -137.0), 14.0, 0.9, pink, 1.6))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 3.1, -144.0), 14.0, 0.9, yellow, -1.7))

	# Finish Castle Summit (z = -158)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 4.2, -157.0), Vector3(19, 1.2, 16), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.84, -152.0), Vector3(18, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 6.4, -156.0)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(18, 5.0, 7.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 5.4, -162.0), 2.0, 1.2, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.35
	cm.bottom_radius = 0.95
	cm.height = 1.15
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 7.0, -162.0)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(yellow, 0.15, 0.8, yellow, 0.38)
	add_child(_crown_visual)


func _add_checkpoint(pos: Vector3, size: Vector3, respawn: Vector3, msg: String) -> void:
	var area := Area3D.new()
	area.position = pos
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	area.add_child(col)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body == _player:
			if _player.spawn_point.distance_to(respawn) > 1.5:
				_player.spawn_point = respawn
				_hud.show_toast(msg)
		elif body is BotBean:
			body.spawn_point = respawn + Vector3(randf_range(-3.5, 3.5), 0.0, 0.0)
	)
	add_child(area)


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
		Vector3(-4.5, 1.0, -21.0),
		Vector3(-4.5, 1.0, -36.0),
		Vector3(0, 1.0, -48.0),
		Vector3(0, 1.0, -68.0),
		Vector3(0, 1.0, -87.0),
		Vector3(-4.5, 1.0, -98.0),
		Vector3(-4.5, 1.0, -114.0),
		Vector3(0, 1.0, -125.5),
		Vector3(0, 3.0, -140.0),
		Vector3(0, 5.2, -156.0),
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
	_hud.set_round_info("PENDULUM PEAK — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("BALANCE & DASH!", Color(0.30, 1.0, 0.58))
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
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 156.0) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		GameState.record_round_result(true, _qualified_count == 1, 175, 190)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Conquered 165m Pendulum Peak in %.1fs! (+175 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 40, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d Pendulum Peak spots filled!" % _qualify_limit)
