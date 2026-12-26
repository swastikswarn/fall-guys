extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _rollers: Array[Obstacles.RotatingDrumRoller] = []
var _alive_bots: int = 0
var _time_left: float = 40.0
var _active: bool = false
var _ended: bool = false


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -5.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-24, 6, -12), Vector3(24, 8, -14),
		Vector3(-24, 9, 16), Vector3(24, 7, 16),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-15.0, 0.0, 15.0], 28.0)
	_build_rollers()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_rollers() -> void:
	var cols := [
		Color(0.08, 0.78, 0.94),
		Color(0.98, 0.20, 0.56),
		Color(1.00, 0.80, 0.10),
		Color(0.54, 0.24, 0.94),
	]
	# 4 Wide Counter-Rotating Drums (radius=5.6, center y=-4.6 => top surface y=+1.0)
	var xs: Array[float] = [-17.4, -5.8, 5.8, 17.4]
	for i in range(4):
		var spd := 0.36 if i % 2 == 0 else -0.36
		var r := Obstacles.RotatingDrumRoller.create(Vector3(xs[i], -4.6, 0.0), 5.6, 28.0, cols[i], spd, i)
		add_child(r)
		_rollers.append(r)

	# Front & Back Bouncy Guard Rings
	for z_end in [-14.6, 14.6]:
		EnvironmentHelper.add_box_platform(self, Vector3(0, 1.5, z_end), Vector3(48, 2.4, 1.2), Color(0.98, 0.20, 0.56))


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(-5.8, 1.8, 0.0)
	_player.slime_limit_y = -4.5
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	var rx_list: Array[float] = [-17.4, -5.8, 5.8, 17.4]
	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.ROLL_OUT
		var d_idx := i % 4
		bot.target_drum_idx = d_idx
		bot.roll_drum_xs = rx_list
		bot.position = Vector3(rx_list[d_idx], 1.8, -7.0 + (i / 4) * 4.5)
		bot.slime_limit_y = -4.5
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("ROLL OUT MANIA — SURVIVAL", "ALIVE: %d / 16" % (_alive_bots + 1))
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
	_hud.show_banner("KEEP ROLLING!", Color(0.30, 1.0, 0.58))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for r in _rollers:
		r.active = true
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
	# Gradually speed up rollers smoothly over the 40s survival
	for i in range(_rollers.size()):
		var sign := 1.0 if i % 2 == 0 else -1.0
		var target_spd := minf(0.68, 0.36 + (40.0 - _time_left) * 0.008)
		_rollers[i].roll_speed = sign * target_spd

	if _time_left <= 0.0:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 220, 220)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "SURVIVED!", "You mastered all 4 spinning drums! (+1 Crown, +220 Kudos)")


func _on_bot_fell(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d / 16" % (_alive_bots + 1))


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	GameState.record_round_result(false, false, 40, 70)
	_hud.show_result(false, "ELIMINATED!", "You slipped through a gap into the slime!")
