extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _sweepers: Array[Obstacles.SweeperArm] = []
var _alive_bots: int = 0
var _time_left: float = 45.0
var _active: bool = false
var _ended: bool = false


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-26, 5, -14), Vector3(26, 6, -16),
		Vector3(-24, 8, 20), Vector3(25, 5, 19),
	])
	_build_ring_arena()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_ring_arena() -> void:
	var ring_cols := [
		Color(0.08, 0.80, 0.94),
		Color(0.98, 0.20, 0.56),
		Color(1.00, 0.82, 0.10),
	]
	# Giant 19m Radius Stadium Ring
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.5, 0), 19.0, 1.0, ring_cols[0], 48)
	for i in range(16):
		var ang := i * (TAU / 16.0)
		var pos := Vector3(cos(ang) * 11.8, 0.04, sin(ang) * 11.8)
		EnvironmentHelper.add_box_platform(self, pos, Vector3(11.2, 0.08, 2.8), ring_cols[i % 3], Vector3(0, -rad_to_deg(ang), 0))

	# Central Hub
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 1.2, 0), 3.6, 3.6, Color(0.50, 0.22, 0.92), 36)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 3.1, 0), 2.8, 0.5, Color(1.0, 0.82, 0.10), 36)

	# Outer Bouncy Stacked Donut Bumpers + Stadium Decor
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, 18.0], 28.0)
	for i in range(6):
		var ang := i * (TAU / 6.0)
		var bpos := Vector3(cos(ang) * 16.2, 0.0, sin(ang) * 16.2)
		EnvironmentHelper.add_donut_bumper(self, bpos, Color(0.98, 0.20, 0.56) if i % 2 == 0 else Color(0.20, 0.88, 0.62))

	# Outer Spotlight Towers
	for i in range(6):
		var ang := deg_to_rad(30.0 + i * 60.0)
		var p := Vector3(cos(ang) * 23.5, 2.8, sin(ang) * 23.5)
		EnvironmentHelper.add_cylinder_platform(self, p, 0.65, 9.5, Color(0.50, 0.22, 0.92), 18)

	# Triple Accelerating Sweeper Beams!
	var s1 := Obstacles.SweeperArm.create(Vector3.ZERO, 38.0, 0.72, Color(0.98, 0.20, 0.56), 1.45)
	var s2 := Obstacles.SweeperArm.create(Vector3.ZERO, 38.0, 0.72, Color(0.18, 0.86, 0.52), 1.45)
	s2.rotation.y = PI * 0.5
	var s3 := Obstacles.SweeperArm.create(Vector3.ZERO, 36.0, 2.25, Color(1.0, 0.82, 0.10), -1.15)
	for s in [s1, s2, s3]:
		add_child(s)
		_sweepers.append(s)


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, 10.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	for i in range(15):
		var ang := deg_to_rad(25.0 + i * 22.0)
		var rad := 8.5 if i % 2 == 0 else 13.0
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.SURVIVAL
		bot.position = Vector3(cos(ang) * rad, 1.0, sin(ang) * rad)
		bot.sweeper_center = Vector3.ZERO
		bot.slime_limit_y = -2.8
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("SLIME SWEEPER XL — SURVIVAL", "ALIVE: %d / 16" % (_alive_bots + 1))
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
	_hud.show_banner("JUMP!", Color(0.30, 1.0, 0.58))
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
	if not _active or _ended:
		return
	_time_left -= delta
	_hud.set_timer(_time_left)
	_sweepers[0].rot_speed = minf(2.9, _sweepers[0].rot_speed + 0.036 * delta)
	_sweepers[1].rot_speed = _sweepers[0].rot_speed
	_sweepers[2].rot_speed = maxf(-2.2, _sweepers[2].rot_speed - 0.028 * delta)

	if _time_left <= 0.0:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 200, 210)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "SURVIVED!", "You outlasted the 45s Slime Sweeper XL! (+1 Crown, +200 Kudos)")


func _on_bot_fell(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d / 16" % (_alive_bots + 1))
	if _alive_bots <= 0:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 200, 210)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "CROWN WINNER!", "All 15 rival beans swept into the slime!")


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	_hud.show_result(false, "ELIMINATED!", "The sweeper knocked you into the slime!")
