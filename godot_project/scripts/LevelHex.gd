extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _tiles: Array = []
var _alive_bots: int = 0
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -6.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-26, 8, -16), Vector3(26, 10, -14),
		Vector3(-24, 15, 18), Vector3(25, 14, 20),
	])
	_build_hex_arena()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_hex_arena() -> void:
	var colors := [
		Color(0.55, 0.20, 0.92),
		Color(0.08, 0.80, 0.94),
		Color(0.20, 0.88, 0.62),
		Color(0.98, 0.20, 0.56),
		Color(1.00, 0.48, 0.10),
		Color(1.00, 0.82, 0.10),
	]
	var hex_r := 1.48
	var dx := hex_r * 1.78
	var dz := hex_r * 1.54

	for layer_idx in range(6):
		var y := layer_idx * 4.0
		var ring := 5 if layer_idx >= 3 else 6
		for q in range(-ring, ring + 1):
			for r in range(-ring, ring + 1):
				if abs(q + r) > ring:
					continue
				var x := dx * (q + r * 0.5)
				var z := dz * r
				var tile := Obstacles.HexTile.create(Vector3(x, y, z), hex_r, colors[layer_idx])
				add_child(tile)
				_tiles.append(tile)

	# Stadium Halo Rings
	for r_info in [[4.0, Color(0.08, 0.80, 0.94)], [14.0, Color(0.98, 0.20, 0.56)]]:
		var tor := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 23.0
		tm.outer_radius = 23.8
		tor.mesh = tm
		tor.position.y = r_info[0]
		tor.material_override = EnvironmentHelper.make_vinyl_mat(r_info[1], 0.25, 0.5, r_info[1], 0.25)
		add_child(tor)

	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.9
	cm.bottom_radius = 1.4
	cm.height = 1.4
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 24.5, 0)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.08), 0.15, 0.8, Color(1.0, 0.78, 0.1), 0.35)
	add_child(_crown_visual)


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 21.2, 0)
	_player.slime_limit_y = -4.5
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	for i in range(17):
		var ang := i * (TAU / 17.0)
		var rad := 5.0 if i < 8 else 9.0
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.HEX
		bot.position = Vector3(cos(ang) * rad, 21.2, sin(ang) * rad)
		bot.slime_limit_y = -4.5
		bot.hex_tiles_ref = _tiles
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("HEX-A-CROWN XL — FINAL", "ALIVE: %d / 18" % (_alive_bots + 1))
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


func _on_bot_fell(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d / 18" % (_alive_bots + 1))
	if _alive_bots <= 0:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 250, 260)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "CROWN WINNER!", "Last Bean Standing on Hex-A-Crown XL in %.1fs! (+1 Crown, +250 Kudos)" % _elapsed)


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	_hud.show_result(false, "ELIMINATED!", "You fell into the slime! %d rival beans survived." % _alive_bots)
