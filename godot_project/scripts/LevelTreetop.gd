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
		Vector3(-22, 7, -14), Vector3(22, 8, -36),
		Vector3(-24, 10, -70), Vector3(24, 9, -104),
		Vector3(-22, 12, -138),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -56.0, -96.0, -136.0], 24.0)
	_build_temple()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_temple() -> void:
	var stone := Color(0.40, 0.78, 0.86)
	var wood := Color(0.76, 0.44, 0.20)
	var gold := Color(1.0, 0.80, 0.12)
	var pink := Color(0.98, 0.20, 0.56)

	# Start Temple Deck
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -5.0), Vector3(18, 1.0, 10), stone, gold, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -8.8), Vector3(17, 0.08, 1.8), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# Giant Lily Pad Bounce Arena (z = -14 .. -40)
	var lilies := [
		[Vector3(-4.5, 0.0, -15.5), 3.2], [Vector3(4.5, 0.0, -15.5), 3.2],
		[Vector3(0.0, 0.8, -22.5), 3.6],
		[Vector3(-5.2, 1.6, -29.5), 3.2], [Vector3(5.2, 1.6, -29.5), 3.2],
		[Vector3(0.0, 2.4, -36.5), 3.6],
	]
	for l in lilies:
		EnvironmentHelper.add_cylinder_platform(self, l[0], l[1], 0.55, Color(0.16, 0.84, 0.52), 28)
		var drum := Obstacles.BounceDrum.create(l[0] + Vector3(0, 0.1, 0), l[1] * 0.55)
		drum.launch_y = 14.5
		add_child(drum)

	# Split Canopy Log Bridges + Rolling Coconut Boulders (z = -41 .. -69)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 2.5, -43.5), Vector3(18, 1.0, 7.0), wood, gold, true)
	EnvironmentHelper.add_styled_deck(self, Vector3(-5.5, 3.0, -56.0), Vector3(6.5, 0.9, 20.0), wood, gold, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.5, 3.0, -56.0), Vector3(6.5, 0.9, 20.0), wood, gold, false)
	EnvironmentHelper.add_safety_fence(self, Vector3(-8.6, 3.4, -56.0), 19.0)
	EnvironmentHelper.add_safety_fence(self, Vector3(8.6, 3.4, -56.0), 19.0)
	add_child(Obstacles.RollingBoulder.create(Vector3(-5.5, 6.0, -61.0), 1.35, Color(0.52, 0.28, 0.12)))
	add_child(Obstacles.RollingBoulder.create(Vector3(5.5, 6.0, -56.0), 1.35, Color(0.52, 0.28, 0.12)))

	# Mid-Course Temple Shrine Checkpoint (z = -72)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 3.0, -72.0), Vector3(19, 1.2, 12), stone, gold, true)
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 4.8, -72.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(18, 4.5, 6.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 4.4, -72.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("TEMPLE CHECKPOINT!")
	)
	add_child(cp_area)

	# Zone 2: Canopy Swinging Hammer Alley + Double Lily Leap (z = -80 .. -112)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 3.0, -88.0), Vector3(15.0, 1.0, 18.0), wood, gold, false)
	add_child(Obstacles.SwingHammer.create(Vector3(-3.2, 3.5, -83.0), 3.0, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.2, 3.5, -89.0), 3.0, 2.7))
	add_child(Obstacles.SwingHammer.create(Vector3(0.0, 3.5, -94.0), 3.2, 1.4))

	var lilies2 := [
		[Vector3(-4.2, 3.4, -103.5), 3.4], [Vector3(4.2, 3.4, -103.5), 3.4],
		[Vector3(0.0, 4.2, -112.0), 3.8],
	]
	for l in lilies2:
		EnvironmentHelper.add_cylinder_platform(self, l[0], l[1], 0.55, Color(0.16, 0.84, 0.52), 28)
		var drum2 := Obstacles.BounceDrum.create(l[0] + Vector3(0, 0.1, 0), l[1] * 0.55)
		drum2.launch_y = 14.5
		add_child(drum2)

	# Zone 3: Ascending Temple Boulder Ramp (z = -117 .. -136, y = 4.2 -> 8.0)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 6.0, -126.5), Vector3(15.0, 1.0, 19.0), wood, Vector3(12.0, 0.0, 0.0))
	EnvironmentHelper.add_safety_fence(self, Vector3(-7.4, 6.5, -126.5), 18.0, Vector3(12.0, 0.0, 0.0))
	EnvironmentHelper.add_safety_fence(self, Vector3(7.4, 6.5, -126.5), 18.0, Vector3(12.0, 0.0, 0.0))
	for b_idx in range(4):
		add_child(Obstacles.RollingBoulder.create(Vector3(-4.5 + b_idx * 3.0, 10.5, -132.0 + (b_idx % 2) * 3.5), 1.3, gold if b_idx % 2 == 0 else pink))

	# Golden Temple Finish Shrine (z = -143)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 7.6, -143.0), Vector3(19, 1.2, 14), stone, gold, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 8.24, -138.0), Vector3(18, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 9.8, -142.0)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(18, 5.0, 6.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 8.8, -147.0), 2.0, 1.2, gold)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 0.95
	cm.height = 1.1
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 10.4, -147.0)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(pink, 0.15, 0.8, pink, 0.38)
	add_child(_crown_visual)


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SPLASH! RESPAWNING...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 1.5, -22.5),
		Vector3(0, 3.5, -36.5),
		Vector3(-5.5, 4.0, -56.0),
		Vector3(0, 4.2, -72.0),
		Vector3(0, 4.2, -90.0),
		Vector3(0, 4.8, -112.0),
		Vector3(0, 8.8, -142.0),
	]
	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-6.0 + (i % 4) * 4.0, 1.0, -1.5 - (i / 4) * 2.0)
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
	_hud.set_round_info("TREETOP TEMPLE — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("LEAP!", Color(0.30, 1.0, 0.58))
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
		_hud.set_race_progress((-_player.global_position.z / 142.0) * 100.0)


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
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "Conquered Treetop Temple in %.1fs! (+165 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 40, 70)
			_hud.show_result(false, "ELIMINATED!", "All %d Treetop Temple spots filled!" % _qualify_limit)
