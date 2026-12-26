extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _qualified_count: int = 0
var _qualify_limit: int = 8
var _elapsed: float = 0.0
var _race_active: bool = false
var _race_ended: bool = false
var _seesaws: Array[AnimatableBody3D] = []
var _seesaw_t: float = 0.0
var _crown_visual: Node3D
var _confetti: CPUParticles3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-22, 6, -15), Vector3(24, 8, -32),
		Vector3(-24, 9, -68), Vector3(24, 6, -98),
		Vector3(-22, 10, -132), Vector3(24, 8, -168),
		Vector3(-24, 11, -206), Vector3(22, 9, -244),
	])
	_build_mega_course()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_mega_course() -> void:
	var cyan := Color(0.08, 0.78, 0.94)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.80, 0.10)
	var purple := Color(0.48, 0.22, 0.90)
	var mint := Color(0.20, 0.88, 0.62)
	var orange := Color(1.0, 0.46, 0.12)

	# 1. START STADIUM (z = 0 .. -14)
	EnvironmentHelper.spawn_stadium_decor(self, [-20.0, -64.0, -118.0, -174.0, -236.0], 24.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -7), Vector3(22, 1.0, 14), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -10.5), Vector3(20.5, 0.08, 2.2), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())
	_build_arch(Vector3(0, 0, -12.5), 20.0, 5.8, pink, yellow, true)

	# 2. ZONE 1: CONVEYOR LANES & BUMPER GAUNTLET (z = -14 .. -38)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -26), Vector3(22, 1.0, 24), purple, pink, true)
	# Twin reverse-pushing conveyors in center, speed-boost conveyors on far edges
	add_child(Obstacles.ConveyorBelt.create(Vector3(-3.5, 0.15, -26), Vector3(4.6, 0.3, 21), 6.2, 1.0))
	add_child(Obstacles.ConveyorBelt.create(Vector3(3.5, 0.15, -26), Vector3(4.6, 0.3, 21), 6.2, 1.0))
	add_child(Obstacles.ConveyorBelt.create(Vector3(-8.5, 0.15, -26), Vector3(3.2, 0.3, 21), 4.5, -1.0, Vector3.ZERO, Color(0.14, 0.72, 0.50)))
	add_child(Obstacles.ConveyorBelt.create(Vector3(8.5, 0.15, -26), Vector3(3.2, 0.3, 21), 4.5, -1.0, Vector3.ZERO, Color(0.14, 0.72, 0.50)))
	var bumper_spots := [Vector3(0, 0.0, -20), Vector3(0, 0.0, -31), Vector3(-8.5, 0.0, -25), Vector3(8.5, 0.0, -25)]
	for idx in range(bumper_spots.size()):
		EnvironmentHelper.add_donut_bumper(self, bumper_spots[idx], pink if idx % 2 == 0 else purple)

	# 3. ZONE 2: DOOR DASH WALL #1 (6 Doors! z = -38 .. -50)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -44), Vector3(22, 1.0, 12), mint, yellow, true)
	var pillars_6 := [-10.2, -6.8, -3.4, 0.0, 3.4, 6.8, 10.2]
	for px in pillars_6:
		EnvironmentHelper.add_box_platform(self, Vector3(px, 2.2, -44), Vector3(0.95, 4.4, 1.2), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.75, -44), Vector3(21.6, 1.1, 1.4), pink)
	var flags_6 := [true, true, false, false, false, false]
	flags_6.shuffle()
	for i in range(6):
		var dx := -8.5 + i * 3.4
		add_child(Obstacles.BreakableDoor.create(Vector3(dx, 0.0, -44), flags_6[i], orange if i % 2 == 0 else yellow))

	_add_checkpoint(Vector3(0, 1.5, -48.5), Vector3(22, 4, 2.5), Vector3(0, 1.2, -48.0))

	# 4. ZONE 3: MEGA TURNTABLE ARCHIPELAGO (z = -50 .. -88)
	# Open slime gaps between huge spinning discs!
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.8, 0.0, -56.0), 4.8, pink, 2.15))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.8, 0.0, -56.0), 4.8, yellow, -2.15))
	add_child(Obstacles.SpinTurntable.create(Vector3(0.0, 0.0, -65.0), 5.2, cyan, 2.35))
	add_child(Obstacles.SpinTurntable.create(Vector3(-5.0, 0.0, -74.5), 4.8, yellow, -2.25))
	add_child(Obstacles.SpinTurntable.create(Vector3(5.0, 0.0, -74.5), 4.8, pink, 2.25))
	add_child(Obstacles.SpinTurntable.create(Vector3(0.0, 0.0, -83.0), 4.6, cyan, -2.4))

	# 5. ZONE 4: TWIN BIG FAN BRIDGES (z = -88 .. -122)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -91), Vector3(20, 1.0, 6), purple, cyan, true)
	_add_checkpoint(Vector3(0, 1.5, -91.0), Vector3(20, 4, 2.5), Vector3(0, 1.2, -91.0))

	EnvironmentHelper.add_styled_deck(self, Vector3(-5.5, -0.5, -106), Vector3(7.5, 1.0, 25), cyan, yellow, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.5, -0.5, -106), Vector3(7.5, 1.0, 25), cyan, yellow, false)
	EnvironmentHelper.add_safety_fence(self, Vector3(-9.2, 0.0, -106), 24.5)
	EnvironmentHelper.add_safety_fence(self, Vector3(9.2, 0.0, -106), 24.5)
	add_child(Obstacles.BigFan.create(Vector3(-5.5, 0.0, -101.0), 4.8, 2.8))
	add_child(Obstacles.BigFan.create(Vector3(5.5, 0.0, -101.0), 4.8, -2.8))
	add_child(Obstacles.BigFan.create(Vector3(-5.5, 0.0, -112.0), 4.8, -3.0))
	add_child(Obstacles.BigFan.create(Vector3(5.5, 0.0, -112.0), 4.8, 3.0))

	# 6. ZONE 5: PUSHER WALLS & SWINGING HAMMERS (z = -120 .. -156)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -138), Vector3(17.0, 1.0, 36), mint, pink, true)
	_add_checkpoint(Vector3(0, 1.5, -122.0), Vector3(18, 4, 2.5), Vector3(0, 1.2, -122.0))

	# Side Pusher Walls + 4 Sliding Pusher Blocks
	EnvironmentHelper.add_box_platform(self, Vector3(-9.4, 1.8, -130), Vector3(1.8, 3.6, 16), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(9.4, 1.8, -130), Vector3(1.8, 3.6, 16), purple)
	add_child(Obstacles.PusherBlock.create(Vector3(-8.2, 1.1, -126), Vector3(4.2, 2.0, 2.6), Vector3(1, 0, 0), 4.8, 2.9, 0.0, pink))
	add_child(Obstacles.PusherBlock.create(Vector3(8.2, 1.1, -131), Vector3(4.2, 2.0, 2.6), Vector3(-1, 0, 0), 4.8, 3.0, 2.2, yellow))
	add_child(Obstacles.PusherBlock.create(Vector3(-8.2, 1.1, -136), Vector3(4.2, 2.0, 2.6), Vector3(1, 0, 0), 4.8, 3.2, 1.1, pink))

	# 4 Big Yeetus Swinging Hammers + Bounce Pads
	add_child(Obstacles.SwingHammer.create(Vector3(-3.8, 0.0, -143.5), 3.1, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.8, 0.0, -143.5), 3.1, 2.8))
	add_child(Obstacles.SwingHammer.create(Vector3(-3.8, 0.0, -151.0), 3.4, 1.4))
	add_child(Obstacles.SwingHammer.create(Vector3(3.8, 0.0, -151.0), 3.4, 4.2))
	add_child(Obstacles.BounceDrum.create(Vector3(0.0, 0.0, -147.2)))

	# 7. ZONE 6: TWIN SEE-SAWS & DOOR WALL #2 (z = -156 .. -184)
	_add_checkpoint(Vector3(0, 1.5, -155.5), Vector3(18, 4, 2.5), Vector3(0, 1.2, -155.5))
	for sx in [-4.8, 4.8]:
		var ss := AnimatableBody3D.new()
		ss.position = Vector3(sx, 0.35, -163.0)
		ss.sync_to_physics = true
		var sc := CollisionShape3D.new()
		var sbox := BoxShape3D.new()
		sbox.size = Vector3(8.2, 0.55, 11.0)
		sc.shape = sbox
		ss.add_child(sc)
		var sm := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(8.2, 0.55, 11.0)
		sm.mesh = sbm
		sm.material_override = EnvironmentHelper.make_vinyl_mat(pink if sx < 0 else yellow)
		ss.add_child(sm)
		add_child(ss)
		_seesaws.append(ss)

	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -175.5), Vector3(18, 1.0, 12), cyan, yellow, true)
	for px in [-8.2, -4.1, 0.0, 4.1, 8.2]:
		EnvironmentHelper.add_box_platform(self, Vector3(px, 2.2, -176.0), Vector3(0.9, 4.4, 1.2), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.75, -176.0), Vector3(17.5, 1.1, 1.4), pink)
	var flags_4 := [true, false, false, false]
	flags_4.shuffle()
	for i in range(4):
		add_child(Obstacles.BreakableDoor.create(Vector3(-6.15 + i * 4.1, 0.0, -176.0), flags_4[i], orange if i % 2 == 0 else yellow))

	# 8. ZONE 7: BOUNCE TRAMPOLINE HURDLES, DONUT VALLEY & DOOR WALL #3 (z = -180 .. -232)
	_add_checkpoint(Vector3(0, 1.5, -180.5), Vector3(18, 4, 2.5), Vector3(0, 1.2, -180.5))
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -206.0), Vector3(19.0, 1.0, 48.0), purple, mint, true)
	add_child(Obstacles.BounceDrum.create(Vector3(-4.5, 0.0, -190.0), 1.6))
	add_child(Obstacles.BounceDrum.create(Vector3(4.5, 0.0, -190.0), 1.6))
	EnvironmentHelper.add_donut_bumper(self, Vector3(0.0, 0.0, -198.0), pink)
	EnvironmentHelper.add_donut_bumper(self, Vector3(-5.2, 0.0, -204.0), yellow)
	EnvironmentHelper.add_donut_bumper(self, Vector3(5.2, 0.0, -204.0), cyan)
	add_child(Obstacles.BigFan.create(Vector3(0.0, 0.0, -212.0), 5.0, 2.8))
	for px in [-8.4, -4.2, 0.0, 4.2, 8.4]:
		EnvironmentHelper.add_box_platform(self, Vector3(px, 2.2, -222.0), Vector3(0.9, 4.4, 1.2), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.75, -222.0), Vector3(18.0, 1.1, 1.4), pink)
	var flags_4b := [true, true, false, false]
	flags_4b.shuffle()
	for i in range(4):
		add_child(Obstacles.BreakableDoor.create(Vector3(-6.3 + i * 4.2, 0.0, -222.0), flags_4b[i], orange if i % 2 == 0 else yellow))

	# 9. ZONE 8: FRUIT CHUTE BOULDER RAMP & FINISH CROWN STADIUM (z = -232 .. -268)
	_add_checkpoint(Vector3(0, 1.5, -230.0), Vector3(18, 4, 2.5), Vector3(0, 1.2, -230.0))
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 2.2, -242.5), Vector3(14.5, 0.9, 20.0), 5.0, 1.0, Vector3(14.0, 0.0, 0.0), orange))
	EnvironmentHelper.add_box_platform(self, Vector3(-7.6, 3.2, -242.5), Vector3(0.8, 2.2, 20.0), pink, Vector3(14.0, 0.0, 0.0))
	EnvironmentHelper.add_box_platform(self, Vector3(7.6, 3.2, -242.5), Vector3(0.8, 2.2, 20.0), pink, Vector3(14.0, 0.0, 0.0))

	for b_idx in range(6):
		var bx := -5.2 + b_idx * 2.1
		var bz := -249.5 + (b_idx % 2) * 3.8
		add_child(Obstacles.RollingBoulder.create(Vector3(bx, 6.2, bz), 1.2, pink if b_idx % 2 == 0 else yellow))

	# Finish Stadium Deck
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 4.5, -259.0), Vector3(18.0, 1.2, 14.0), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 5.14, -256.5), Vector3(17.5, 0.08, 2.4), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())
	_build_arch(Vector3(0, 5.1, -254.0), 16.5, 6.0, yellow, pink, true)

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 6.8, -257.5)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(17.5, 5.0, 6.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 5.6, -262.5), 1.8, 1.2, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.3
	cm.bottom_radius = 0.95
	cm.height = 1.1
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 7.2, -262.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.08), 0.15, 0.8, Color(1.0, 0.78, 0.1), 0.38)
	add_child(_crown_visual)

	_confetti = CPUParticles3D.new()
	_confetti.position = Vector3(0, 9.0, -257.5)
	_confetti.emitting = false
	_confetti.amount = 60
	_confetti.lifetime = 2.0
	_confetti.direction = Vector3(0, 1, 0)
	_confetti.spread = 80.0
	_confetti.initial_velocity_min = 6.0
	_confetti.initial_velocity_max = 12.0
	var cbox := BoxMesh.new()
	cbox.size = Vector3(0.22, 0.22, 0.06)
	_confetti.mesh = cbox
	_confetti.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.86, 0.14), 0.2, 0.5, Color(1.0, 0.86, 0.14), 0.5)
	add_child(_confetti)


func _build_arch(pos: Vector3, width: float, height: float, post_col: Color, banner_col: Color, checkered: bool) -> void:
	for sx in [-width * 0.5, width * 0.5]:
		EnvironmentHelper.add_cylinder_platform(self, pos + Vector3(sx, height * 0.5, 0), 0.58, height, post_col, 20)
	EnvironmentHelper.add_box_platform(self, pos + Vector3(0, height + 0.4, 0), Vector3(width + 1.4, 1.3, 1.3), banner_col)
	if checkered:
		for i in range(12):
			var c := Color.WHITE if i % 2 == 0 else Color(0.14, 0.16, 0.24)
			var cx := -(11 * 0.5) * 1.2 + i * 1.2
			EnvironmentHelper.add_box_platform(self, pos + Vector3(cx, height + 0.4, 0.68), Vector3(1.08, 0.9, 0.08), c)


func _add_bumper(pos: Vector3, c1: Color, c2: Color) -> void:
	EnvironmentHelper.add_cylinder_platform(self, pos, 0.9, 1.3, c1, 24)
	var area := Area3D.new()
	area.position = pos
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = 1.12
	cs.height = 1.4
	col.shape = cs
	area.add_child(col)
	var ring := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 1.04
	rm.bottom_radius = 1.04
	rm.height = 0.34
	ring.mesh = rm
	ring.position.y = 0.25
	ring.material_override = EnvironmentHelper.make_vinyl_mat(c2)
	area.add_child(ring)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body.has_method("apply_knockback"):
			var push := (body.global_position - pos)
			push.y = 0
			body.apply_knockback(push.normalized() * 12.0 + Vector3(0, 5.8, 0))
	)
	add_child(area)


func _add_checkpoint(pos: Vector3, size: Vector3, respawn: Vector3) -> void:
	var area := Area3D.new()
	area.position = pos
	area.collision_mask = 2
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	area.add_child(col)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body is PlayerBean or body is BotBean:
			body.spawn_point = respawn + Vector3(randf_range(-4.0, 4.0), 0.0, 0.0)
	)
	add_child(area)


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SLIMED! RESPAWNING AT CHECKPOINT...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 1.0, -25.0),
		Vector3(0, 1.0, -44.0),
		Vector3(0, 1.0, -56.0),
		Vector3(0, 1.0, -65.0),
		Vector3(0, 1.0, -75.0),
		Vector3(0, 1.0, -91.0),
		Vector3(-5.0, 1.0, -108.0),
		Vector3(0, 1.0, -124.0),
		Vector3(0, 1.0, -146.0),
		Vector3(0, 1.0, -164.0),
		Vector3(0, 1.0, -176.0),
		Vector3(0, 1.0, -200.0),
		Vector3(0, 1.0, -222.0),
		Vector3(0, 3.0, -242.0),
		Vector3(0, 5.5, -258.0),
	]

	for i in range(23):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var col_i := i % 6
		var row_i := i / 6
		var sp := Vector3(-7.5 + col_i * 3.0, 1.0, -1.5 - row_i * 2.1)
		if (sp - _player.position).length() < 1.5:
			sp.x += 2.2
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
	_hud.set_round_info("BLUNDER DASH MEGA — RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_race_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.8).timeout
	if not _race_ended:
		_hud.show_banner("")


func _physics_process(delta: float) -> void:
	_seesaw_t += 1.65 * delta
	for i in range(_seesaws.size()):
		var sign := 1.0 if i % 2 == 0 else -1.0
		_seesaws[i].rotation.z = sin(_seesaw_t) * deg_to_rad(14.0) * sign
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if _race_active and not _race_ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 257.5) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _race_ended:
		return
	if body == _player:
		_race_ended = true
		_player.can_move = false
		_player.celebrating = true
		_confetti.emitting = true
		_qualified_count += 1
		var place := _qualified_count
		GameState.record_round_result(true, place == 1, 120, 140)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % place, "Finished the 260m Blunder Dash Mega in %.1fs! (+120 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_race_ended = true
			_player.can_move = false
			GameState.record_round_result(false, false, 35, 60)
			_hud.show_result(false, "ELIMINATED!", "All %d qualification spots were filled!" % _qualify_limit)
