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
var _rollers: Array[Node3D] = []


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-22, 7, -14), Vector3(24, 9, -34),
		Vector3(-24, 10, -68), Vector3(25, 8, -104),
		Vector3(-20, 12, -138),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -56.0, -96.0, -138.0], 24.0)
	_build_skyline()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_skyline() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.48, 0.22, 0.90)
	var mint := Color(0.20, 0.88, 0.62)
	var orange := Color(1.0, 0.48, 0.10)

	# Zone 1: Start Deck + Safety Fences
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -6), Vector3(20, 1.0, 12), cyan, yellow, false)
	EnvironmentHelper.add_safety_fence(self, Vector3(-9.8, 0, -6), 11.5)
	EnvironmentHelper.add_safety_fence(self, Vector3(9.8, 0, -6), 11.5)

	# Zone 2: Slime Slide Valley + 7 Stacked Donut Bumpers + Twin Pendulum Wrecking Balls!
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -24), Vector3(19, 1.0, 24), Color(0.98, 0.34, 0.72), pink, false)
	EnvironmentHelper.add_safety_fence(self, Vector3(-9.3, 0, -24), 23.5)
	EnvironmentHelper.add_safety_fence(self, Vector3(9.3, 0, -24), 23.5)
	var dcols := [Color(0.96, 0.18, 0.34), Color(0.50, 0.26, 0.88), Color(0.28, 0.84, 0.68), Color(0.98, 0.52, 0.12)]
	var dspots := [Vector3(-5.0, 0, -17), Vector3(4.8, 0, -18), Vector3(0, 0, -22), Vector3(-5.5, 0, -26), Vector3(5.2, 0, -27), Vector3(-2.2, 0, -31), Vector3(3.4, 0, -32)]
	for i in range(dspots.size()):
		EnvironmentHelper.add_donut_bumper(self, dspots[i], dcols[i % 4])
	add_child(Obstacles.SwingHammer.create(Vector3(-3.0, 0, -28), 2.8, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.0, 0, -28), 2.8, 3.1))

	# Zone 3: Triple Whirlygig Propeller Turntables
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.6, -51), Vector3(22, 1.0, 26), purple, cyan, true)
	add_child(Obstacles.SpinTurntable.create(Vector3(-5.2, 0, -44), 4.6, cyan, 1.9))
	add_child(Obstacles.SpinTurntable.create(Vector3(5.2, 0, -44), 4.6, pink, -1.9))
	add_child(Obstacles.SpinTurntable.create(Vector3(0.0, 0, -54), 5.0, yellow, 2.1))
	add_child(Obstacles.BigFan.create(Vector3(-5.2, 0.2, -44), 4.4, 2.3))
	add_child(Obstacles.BigFan.create(Vector3(5.2, 0.2, -44), 4.4, -2.3))
	add_child(Obstacles.BigFan.create(Vector3(0.0, 0.2, -54), 4.8, 2.5))

	# Zone 4: Mid Checkpoint + Reverse Conveyor & 4-Door Breakable Wall + Bounce Hurdles (z = -66 .. -116)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -70.0), Vector3(19, 1.0, 9.0), yellow, pink, true)
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 1.4, -70.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(18, 4.0, 5.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 1.2, -70.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("HALFWAY CHECKPOINT!")
	)
	add_child(cp_area)

	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -94.0), Vector3(18, 1.0, 36.0), purple, mint, true)
	add_child(Obstacles.ConveyorBelt.create(Vector3(-4.2, 0.15, -86.0), Vector3(5.8, 0.3, 18.0), 5.4, 1.0, Vector3.ZERO, orange))
	add_child(Obstacles.ConveyorBelt.create(Vector3(4.2, 0.15, -86.0), Vector3(5.8, 0.3, 18.0), 5.4, -1.0, Vector3.ZERO, mint))
	add_child(Obstacles.BounceDrum.create(Vector3(0.0, 0.0, -96.5), 1.65))
	for px in [-8.2, -4.1, 0.0, 4.1, 8.2]:
		EnvironmentHelper.add_box_platform(self, Vector3(px, 2.2, -104.0), Vector3(0.9, 4.4, 1.2), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.75, -104.0), Vector3(17.5, 1.1, 1.4), pink)
	var sflags := [true, false, false, false]
	sflags.shuffle()
	for di in range(4):
		add_child(Obstacles.BreakableDoor.create(Vector3(-6.15 + di * 4.1, 0.0, -104.0), sflags[di], orange if di % 2 == 0 else yellow))
	add_child(Obstacles.SwingHammer.create(Vector3(-3.6, 0.0, -110.5), 3.0, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.6, 0.0, -110.5), 3.0, 2.6))

	# Zone 5: Spiked Roller Ascent Ramp & Finish Castle (z = -118 .. -146)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 1.7, -124.0), Vector3(15, 0.9, 18), orange, Vector3(14.0, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(-7.3, 2.1, -124.0), 17.0, Vector3(14.0, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(7.3, 2.1, -124.0), 17.0, Vector3(14.0, 0, 0))
	for r_pos in [Vector3(0, 1.4, -119.5), Vector3(0, 3.4, -127.5)]:
		var arm := Obstacles.SweeperArm.create(r_pos, 13.5, 0.5, pink, 0.0)
		add_child(arm)
		_rollers.append(arm)

	EnvironmentHelper.add_styled_deck(self, Vector3(0, 3.6, -139.0), Vector3(19, 1.2, 14), mint, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.24, -134.5), Vector3(18, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 5.9, -137.5)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(18, 5.0, 6.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 4.8, -142.5), 1.9, 1.2, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 0.95
	cm.height = 1.1
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 6.4, -142.5)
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
		Vector3(0, 1.0, -22),
		Vector3(0, 1.0, -44),
		Vector3(0, 1.0, -56),
		Vector3(0, 1.0, -70),
		Vector3(0, 1.0, -88),
		Vector3(0, 1.0, -104),
		Vector3(0, 4.2, -137.5),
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
	_hud.set_round_info("SKYLINE GAUNTLET — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("GO!", Color(0.30, 1.0, 0.58))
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
		_hud.set_race_progress((-_player.global_position.z / 137.5) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		GameState.record_round_result(true, _qualified_count == 1, 160, 175)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Conquered Skyline Gauntlet in %.1fs! (+160 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 40, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d Skyline Gauntlet spots filled!" % _qualify_limit)
