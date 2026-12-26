extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _balls: Array[RigidBody3D] = []
var _pink_score: int = 0
var _cyan_score: int = 0
var _time_left: float = 75.0
var _golden_spawned: bool = false
var _active: bool = false
var _ended: bool = false
var _goal_lock_timer: float = 0.0


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-26, 8, -14), Vector3(26, 9, -14),
		Vector3(-24, 9, 16), Vector3(24, 8, 16),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, 18.0], 28.0)
	_build_stadium()
	_spawn_balls()
	_spawn_teams()
	_setup_hud()
	_run_countdown()


func _build_stadium() -> void:
	var pink := Color(0.98, 0.20, 0.56)
	var cyan := Color(0.06, 0.78, 0.94)
	var yellow := Color(1.00, 0.82, 0.10)
	var purple := Color(0.50, 0.22, 0.92)

	# Symmetrical Split Pitch (Pink Left -X, Cyan Right +X)
	EnvironmentHelper.add_styled_deck(self, Vector3(-10.5, -0.5, 0), Vector3(21.0, 1.0, 26.0), Color(0.96, 0.36, 0.66), pink, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(10.5, -0.5, 0), Vector3(21.0, 1.0, 26.0), Color(0.16, 0.78, 0.94), cyan, false)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, 0), Vector3(0.45, 0.08, 25.5), Color.WHITE)

	var circ := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 4.0
	tm.outer_radius = 4.4
	circ.mesh = tm
	circ.position = Vector3(0, 0.04, 0)
	circ.scale = Vector3(1, 0.15, 1)
	circ.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE)
	add_child(circ)

	# Tall Inflatable Perimeter Walls (keep balls inside pitch!)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 2.2, -13.5), Vector3(44.0, 4.4, 1.2), purple)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 2.2, 13.5), Vector3(44.0, 4.4, 1.2), purple)
	for goal_spec in [[-21.5, pink], [21.5, cyan]]:
		var sx: float = goal_spec[0]
		var col: Color = goal_spec[1]
		EnvironmentHelper.add_box_platform(self, Vector3(sx, 2.2, -9.0), Vector3(1.2, 4.4, 8.2), col)
		EnvironmentHelper.add_box_platform(self, Vector3(sx, 2.2, 9.0), Vector3(1.2, 4.4, 8.2), col)
		# Goal Arch & Net Backboard
		var gx: float = sx + (2.4 if sx > 0 else -2.4)
		EnvironmentHelper.add_box_platform(self, Vector3(gx, -0.45, 0), Vector3(4.6, 0.9, 10.0), col)
		EnvironmentHelper.add_box_platform(self, Vector3(gx + (2.0 if sx > 0 else -2.0), 2.5, 0), Vector3(0.8, 5.0, 10.6), col)
		EnvironmentHelper.add_box_platform(self, Vector3(sx, 5.0, 0), Vector3(1.4, 1.2, 10.6), yellow)

	# Goal Triggers (Left Pink Goal -> Cyan Scores! Right Cyan Goal -> Pink Scores!)
	_add_goal_trigger(Vector3(-22.8, 2.0, 0), 1)
	_add_goal_trigger(Vector3(22.8, 2.0, 0), 0)

	# Midfield Rotating Cross Spinners (iconic Fall Ball chaos!)
	for sy in [-5.8, 5.8]:
		EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 3.2, sy), 0.75, 2.8, purple, 20)
		add_child(Obstacles.BigFan.create(Vector3(0, 0.0, sy), 4.0, 1.8 if sy < 0 else -1.8))


func _add_goal_trigger(pos: Vector3, scoring_team: int) -> void:
	var area := Area3D.new()
	area.position = pos
	area.collision_mask = 4  # RigidBody balls
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.2, 5.0, 9.5)
	cs.shape = bs
	area.add_child(cs)
	area.body_entered.connect(func(body: Node3D) -> void:
		if _ended or _goal_lock_timer > 0.0 or not (body is RigidBody3D):
			return
		_on_goal_scored(scoring_team, body as RigidBody3D)
	)
	add_child(area)


func _spawn_balls() -> void:
	var ball_spots := [Vector3(0, 3.5, -3.5), Vector3(0, 3.5, 3.5)]
	for idx in range(ball_spots.size()):
		var rb := RigidBody3D.new()
		rb.add_to_group("soccer_balls")
		rb.position = ball_spots[idx]
		rb.collision_layer = 4
		rb.collision_mask = 1 | 2 | 4
		rb.mass = 2.2
		rb.linear_damp = 0.35
		rb.angular_damp = 0.3
		var pm := PhysicsMaterial.new()
		pm.bounce = 0.72
		pm.friction = 0.5
		rb.physics_material_override = pm

		var cs := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = 1.65
		cs.shape = sp
		rb.add_child(cs)

		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.65
		sm.height = 3.3
		mi.mesh = sm
		mi.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE, 0.20, 0.65)
		rb.add_child(mi)

		var band := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 1.56
		tm.outer_radius = 1.72
		band.mesh = tm
		band.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.78, 0.08), 0.2, 0.6)
		rb.add_child(band)

		add_child(rb)
		_balls.append(rb)


func _spawn_teams() -> void:
	# Player on Pink Team (left side, attacking right +X!)
	_player = PlayerBean.new()
	_player.position = Vector3(-9.0, 1.0, 0.0)
	_player.spawn_point = Vector3(-9.0, 1.2, 0.0)
	_player.slime_limit_y = -3.0
	_player.fell_in_slime.connect(func() -> void: _player.respawn_at_checkpoint())
	add_child(_player)
	_attach_team_ring(_player, Color(0.98, 0.20, 0.56))

	# 4 Pink Teammates + 5 Cyan Opponents
	for i in range(9):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.SOCCER
		bot.soccer_balls = _balls
		var is_pink := i < 4
		bot.soccer_team = 0 if is_pink else 1
		var bx := randf_range(-14.0, -4.0) if is_pink else randf_range(4.0, 14.0)
		var bz := randf_range(-8.0, 8.0)
		bot.position = Vector3(bx, 1.0, bz)
		bot.spawn_point = bot.position
		bot.slime_limit_y = -3.0
		bot.fell_in_slime.connect(func(b: BotBean) -> void: b.respawn_at_checkpoint())
		add_child(bot)
		_attach_team_ring(bot, Color(0.98, 0.20, 0.56) if is_pink else Color(0.06, 0.78, 0.94))
		_bots.append(bot)


func _attach_team_ring(bean: Node3D, col: Color) -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.62
	tm.outer_radius = 0.80
	ring.mesh = tm
	ring.position.y = 0.12
	ring.scale = Vector3(1.0, 0.25, 1.0)
	ring.material_override = EnvironmentHelper.make_vinyl_mat(col, 0.2, 0.6, col, 0.45)
	bean.add_child(ring)


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("FALL BALL CUP — PINK TEAM", "PINK 0  -  0 CYAN")
	_hud.set_timer(_time_left)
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
	_hud.show_banner("KICK OFF!", Color(0.30, 1.0, 0.58))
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
	if _goal_lock_timer > 0.0:
		_goal_lock_timer -= delta
	if not _active or _ended:
		return

	# Keep balls inside arena height
	for b in _balls:
		if is_instance_valid(b) and b.global_position.y < -2.0:
			b.global_position = Vector3(0, 4.0, randf_range(-3, 3))
			b.linear_velocity = Vector3.ZERO

	_time_left -= delta
	_hud.set_timer(maxf(0.0, _time_left))
	if not _golden_spawned and _time_left <= 25.0:
		_golden_spawned = true
		_hud.show_toast("GOLDEN BALL DROPPED! (2x CHAOS!)")
		var b := _balls[0].duplicate() as RigidBody3D
		b.position = Vector3(0, 6.0, 0)
		add_child(b)
		_balls.append(b)
		for bot in _bots:
			bot.soccer_balls = _balls
	if _time_left <= 0.0:
		if _pink_score == _cyan_score:
			_hud.show_banner("GOLDEN GOAL!", Color(1.0, 0.86, 0.14))
		else:
			_finish_match()


func _on_goal_scored(scoring_team: int, ball: RigidBody3D) -> void:
	_goal_lock_timer = 1.0
	if scoring_team == 0:
		_pink_score += 1
		_hud.show_banner("PINK GOAL!", Color(0.98, 0.24, 0.58))
	else:
		_cyan_score += 1
		_hud.show_banner("CYAN GOAL!", Color(0.08, 0.82, 0.96))
	AudioManager.play("bounce", 0.0)
	_hud.set_status("PINK %d  -  %d CYAN" % [_pink_score, _cyan_score])
	ball.global_position = Vector3(0, 4.5, randf_range(-3.0, 3.0))
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO

	if _time_left <= 0.0 and _pink_score != _cyan_score:
		_finish_match()
	else:
		await get_tree().create_timer(1.2).timeout
		if not _ended:
			_hud.show_banner("")


func _finish_match() -> void:
	_ended = true
	_player.can_move = false
	var won := _pink_score > _cyan_score
	if won:
		_player.celebrating = true
		GameState.record_round_result(true, true, 200, 210)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "PINK WINS!", "Final Score: Pink %d - %d Cyan! (+1 Crown, +200 Kudos)" % [_pink_score, _cyan_score])
	else:
		GameState.record_round_result(false, false, 45, 75)
		_hud.show_result(false, "CYAN WINS!", "Final Score: Pink %d - %d Cyan!" % [_pink_score, _cyan_score])
