extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _alive_bots: int = 0
var _time_left: float = 45.0
var _spawn_timer: float = 1.2
var _wall_speed: float = 8.0
var _active: bool = false
var _ended: bool = false


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-22, 6, -10), Vector3(22, 7, -14),
		Vector3(-20, 8, 12), Vector3(20, 6, 14),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-16.0, 0.0, 14.0], 24.0)
	_build_arena()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_arena() -> void:
	# Wide Block Party Platform with side guard rails (back edge is open to slime!)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, 0), Vector3(20.0, 1.0, 26.0), Color(0.08, 0.78, 0.94), Color(1.0, 0.82, 0.10), true)
	# Front Wall Spawner Arch
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.5, -14.5), Vector3(22.0, 1.5, 1.5), Color(0.50, 0.22, 0.92))
	for sx in [-10.5, 10.5]:
		EnvironmentHelper.add_cylinder_platform(self, Vector3(sx, 2.2, -14.5), 0.7, 5.2, Color(0.98, 0.20, 0.56), 20)


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, 2.0)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.BLOCK_PARTY
		bot.position = Vector3(-7.0 + (i % 5) * 3.5, 1.0, -3.0 + (i / 5) * 3.2)
		bot.slime_limit_y = -2.8
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("BLOCK PARTY DASH — SURVIVAL", "ALIVE: %d / 16" % (_alive_bots + 1))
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
	_hud.show_banner("DODGE!", Color(0.30, 1.0, 0.58))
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

	_wall_speed = minf(13.5, _wall_speed + 0.14 * delta)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = maxf(1.35, 2.5 - (45.0 - _time_left) * 0.025)
		var pat := randi_range(0, 3)
		var wall := Obstacles.MovingBlockWall.create(Vector3(0, 0.0, -14.0), _wall_speed, pat)
		add_child(wall)

	if _time_left <= 0.0:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 200, 210)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "SURVIVED!", "You dodged every Block Party wall! (+1 Crown, +200 Kudos)")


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
	_hud.show_result(false, "ELIMINATED!", "A moving wall shoved you into the slime!")
