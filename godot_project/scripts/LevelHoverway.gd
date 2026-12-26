extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _hoverboards: Array[Dictionary] = []  # {body, start_z, end_z, speed, dir}
var _qualified_count: int = 0
var _qualify_limit: int = 8
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -4.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-22, 7, -14), Vector3(22, 9, -40),
		Vector3(-24, 10, -76), Vector3(24, 8, -112),
		Vector3(-22, 11, -140),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -56.0, -96.0, -138.0], 24.0)
	_build_hoverway()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_hoverway() -> void:
	var deck_col := Color(0.18, 0.20, 0.42)
	var neon_cyan := Color(0.06, 0.88, 1.0)
	var neon_pink := Color(0.98, 0.18, 0.62)
	var yellow := Color(1.0, 0.84, 0.12)
	var purple := Color(0.52, 0.22, 0.96)

	# Start Station
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -5.5), Vector3(18, 1.0, 11), deck_col, neon_cyan, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -9.5), Vector3(17, 0.08, 1.8), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# Extended Sky-Rails (135m skyway!)
	for rx in [-3.6, 3.6]:
		EnvironmentHelper.add_box_platform(self, Vector3(rx, -0.9, -76.0), Vector3(0.45, 0.45, 132.0), neon_cyan)

	# Stage 1: 3 Cruising Hoverboard Ferries + Laser Sweepers (z = -14 .. -72)
	var ferries := [
		[Vector3(0, 0.0, -17.0), -14.0, -29.0, 3.6, neon_pink],
		[Vector3(0, 0.0, -39.0), -33.0, -51.0, 4.2, purple],
		[Vector3(0, 0.0, -61.0), -55.0, -70.0, 4.5, neon_pink],
		[Vector3(0, 0.0, -92.0), -86.0, -104.0, 4.6, neon_cyan],
		[Vector3(0, 0.0, -116.0), -110.0, -128.0, 4.9, neon_pink],
	]
	for f in ferries:
		var hb := AnimatableBody3D.new()
		hb.position = f[0]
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
		glow.material_override = EnvironmentHelper.make_vinyl_mat(f[4], 0.16, 0.8, f[4], 0.45)
		hb.add_child(glow)
		add_child(hb)
		_hoverboards.append({"body": hb, "max_z": f[1], "min_z": f[2], "speed": f[3], "dir": -1.0})

	# Mid-Course Neon Station Checkpoint (z = -78)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -78.0), Vector3(18, 1.0, 11), purple, neon_cyan, true)
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 1.6, -78.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(17, 4.0, 6.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 1.2, -78.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("STATION CHECKPOINT!")
	)
	add_child(cp_area)

	# Neon Laser Gate Sweepers along all 5 ferry zones
	for g_spec in [[0, -24.0], [1, -46.0], [2, -66.0], [3, -98.0], [4, -122.0]]:
		var g_idx: int = g_spec[0]
		var gz: float = g_spec[1]
		add_child(Obstacles.SweeperArm.create(Vector3(0, 0.0, gz), 16.0, 1.05, neon_pink if g_idx % 2 == 0 else neon_cyan, 1.55 if g_idx % 2 == 0 else -1.55))

	# Twin Starlight Fan Turntable Exit before Finish (z = -134 .. -142)
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.2, 0.0, -134.5), 4.6, neon_pink, 2.0))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.2, 0.0, -134.5), 4.6, neon_cyan, -2.0))
	add_child(Obstacles.BigFan.create(Vector3(-4.2, 0.2, -134.5), 4.2, 2.4))
	add_child(Obstacles.BigFan.create(Vector3(4.2, 0.2, -134.5), 4.2, -2.4))

	# Holographic Finish Deck & Crown
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 0.0, -148.0), Vector3(19, 1.2, 14), deck_col, neon_cyan, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.64, -143.5), Vector3(18, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 2.4, -147.0)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(18, 5.0, 6.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 1.2, -151.5), 1.9, 1.2, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 0.95
	cm.height = 1.1
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 2.8, -151.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(yellow, 0.15, 0.8, yellow, 0.38)
	add_child(_crown_visual)


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -3.5
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SLIMED! RESPAWNING...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 1.2, -20),
		Vector3(0, 1.2, -40),
		Vector3(0, 1.2, -62),
		Vector3(0, 1.2, -78),
		Vector3(0, 1.2, -94),
		Vector3(0, 1.2, -118),
		Vector3(-4.0, 1.2, -134.5),
		Vector3(0, 1.5, -147),
	]
	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-6.0 + (i % 4) * 4.0, 1.0, -1.5 - (i / 4) * 2.0)
		bot.position = sp
		bot.spawn_point = sp
		bot.waypoints = wps
		bot.slime_limit_y = -3.5
		bot.fell_in_slime.connect(func(b: BotBean) -> void: b.respawn_at_checkpoint())
		add_child(bot)
		_bots.append(bot)


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("STARLIGHT HOVERWAY — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("HOVER ON!", Color(0.08, 0.92, 1.0))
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
	for h in _hoverboards:
		var hb: AnimatableBody3D = h["body"]
		hb.position.z += h["dir"] * h["speed"] * delta
		if hb.position.z <= h["min_z"]:
			h["dir"] = 1.0
		elif hb.position.z >= h["max_z"]:
			h["dir"] = -1.0
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 147.0) * 100.0)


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
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Surfed Starlight Hoverway in %.1fs! (+165 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 40, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d Starlight Hoverway spots filled!" % _qualify_limit)
