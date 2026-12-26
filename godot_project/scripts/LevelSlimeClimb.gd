extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _slime_mesh: MeshInstance3D
var _slime_y: float = -1.2
var _alive_bots: int = 0
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -12.0)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-18, 6, -8), Vector3(22, 9, -14),
		Vector3(-20, 13, -30), Vector3(24, 16, -38),
	])
	_build_rising_slime()
	_build_climb_course()
	_spawn_climbers()
	_setup_hud()
	_run_countdown()


func _build_rising_slime() -> void:
	_slime_mesh = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(280, 280)
	pm.subdivide_width = 20
	pm.subdivide_depth = 20
	_slime_mesh.mesh = pm
	_slime_mesh.position = Vector3(0, _slime_y, -20)
	_slime_mesh.material_override = EnvironmentHelper.make_slime_shader_mat()
	add_child(_slime_mesh)


func _build_climb_course() -> void:
	var cyan := Color(0.08, 0.80, 0.94)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.50, 0.22, 0.92)
	var orange := Color(1.0, 0.46, 0.10)
	var mint := Color(0.20, 0.88, 0.62)

	# Tier 0: Start Deck + Bounce shortcut!
	EnvironmentHelper.spawn_stadium_decor(self, [-4.0, -24.0], 22.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 0.0, 0), Vector3(16, 1.2, 10), cyan, yellow, true)
	add_child(Obstacles.BounceDrum.create(Vector3(5.6, 0.6, -3.5), 1.65))

	# Tier 1: Ascending Zig-Zag Ramp (+X) + Pusher Wall Gauntlet (y = 1.2 .. 4.4)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.5, 2.2, -10.5), Vector3(18, 1.0, 6.8), mint, pink, false, Vector3(0, 0, 12.0))
	EnvironmentHelper.add_box_platform(self, Vector3(7.5, 5.2, -14.2), Vector3(18, 4.8, 1.4), purple)
	add_child(Obstacles.PusherBlock.create(Vector3(1.5, 3.6, -13.0), Vector3(2.8, 1.9, 2.4), Vector3(0, 0, 1), 3.9, 2.8, 0.0, pink))
	add_child(Obstacles.PusherBlock.create(Vector3(6.5, 4.6, -13.0), Vector3(2.8, 1.9, 2.4), Vector3(0, 0, 1), 3.9, 3.0, 1.8, yellow))
	add_child(Obstacles.PusherBlock.create(Vector3(11.5, 5.5, -13.0), Vector3(2.8, 1.9, 2.4), Vector3(0, 0, 1), 3.9, 3.2, 3.4, pink))

	# Tier 2: Landing + Steep Conveyor Boulder Ramp (-X, y = 4.4 .. 9.6)
	EnvironmentHelper.add_styled_deck(self, Vector3(15.5, 4.4, -15.0), Vector3(7.5, 1.0, 11.5), cyan, yellow, true)
	add_child(Obstacles.ConveyorBelt.create(Vector3(4.5, 7.0, -21.0), Vector3(19.0, 1.0, 7.6), 4.6, 1.0, Vector3(0, -90, 14.0), orange))
	for b_idx in range(4):
		add_child(Obstacles.RollingBoulder.create(Vector3(-3.0 + b_idx * 2.5, 12.2, -19.2 - (b_idx % 2) * 3.4), 1.15, pink if b_idx % 2 == 0 else yellow))

	# Tier 3: Top Landing + Narrow Balance Beams + Swinging Hammers (+X, y = 9.6 .. 12.2)
	EnvironmentHelper.add_styled_deck(self, Vector3(-6.8, 9.4, -24.5), Vector3(8.5, 1.0, 11.5), purple, cyan, true)
	EnvironmentHelper.add_box_platform(self, Vector3(4.5, 10.2, -26.8), Vector3(18.0, 0.7, 1.35), yellow)
	EnvironmentHelper.add_box_platform(self, Vector3(4.5, 10.2, -30.5), Vector3(18.0, 0.7, 1.35), yellow)
	add_child(Obstacles.SwingHammer.create(Vector3(1.5, 10.4, -28.6), 2.9, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(8.5, 10.4, -28.6), 3.1, 2.5))

	# Tier 4: Turntable & Big Fan Skybridge (+X, y = 11.4 -> 14.5)
	EnvironmentHelper.add_styled_deck(self, Vector3(17.5, 11.0, -28.6), Vector3(8.5, 1.2, 11.0), purple, yellow, true)
	add_child(Obstacles.SpinTurntable.create(Vector3(26.5, 11.8, -28.6), 4.2, pink, 1.8))
	EnvironmentHelper.add_styled_deck(self, Vector3(36.0, 13.0, -28.6), Vector3(11.0, 1.0, 11.0), mint, cyan, false, Vector3(0, 0, 10.0))
	add_child(Obstacles.BigFan.create(Vector3(36.0, 13.5, -28.6), 4.6, -2.5))

	# Tier 5: High Bridge + Moving Pusher Gauntlet (+X, y = 14.2 .. 18.2)
	EnvironmentHelper.add_styled_deck(self, Vector3(47.5, 14.2, -28.6), Vector3(13.0, 1.2, 11.0), cyan, yellow, true)
	add_child(Obstacles.PusherBlock.create(Vector3(46.0, 15.8, -23.2), Vector3(3.0, 2.0, 2.4), Vector3(0, 0, 1), 3.6, 2.8, 0.0, pink))
	add_child(Obstacles.PusherBlock.create(Vector3(51.0, 15.8, -34.0), Vector3(3.0, 2.0, 2.4), Vector3(0, 0, -1), 3.6, 3.1, 1.6, yellow))

	# Tier 6: Final Uphill Speed Conveyor + Dual Hammers (x = 54 .. 72, y = 14.2 -> 18.4)
	add_child(Obstacles.ConveyorBelt.create(Vector3(62.5, 16.3, -28.6), Vector3(16.0, 1.0, 8.5), 4.5, -1.0, Vector3(0, -90, -14.0), orange))
	add_child(Obstacles.SwingHammer.create(Vector3(61.0, 16.6, -28.6), 3.0, 0.0))

	# Tier 7: Summit Finish & Crown Deck (y = 18.2, x = 76)
	EnvironmentHelper.add_styled_deck(self, Vector3(76.5, 18.2, -28.6), Vector3(13.0, 1.2, 12.0), cyan, yellow, true)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(80.5, 19.3, -28.6), 1.6, 1.0, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 0.85
	cm.height = 1.0
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(80.5, 20.8, -28.6)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.08), 0.15, 0.8, Color(1.0, 0.78, 0.1), 0.38)
	add_child(_crown_visual)

	var finish_area := Area3D.new()
	finish_area.position = Vector3(78.0, 20.2, -28.6)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(6.5, 4.5, 11.0)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)


func _spawn_climbers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.5, 1.5)
	_player.slime_limit_y = _slime_y
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(-1.5, 1.2, -7.5),
		Vector3(14.5, 5.2, -13.5),
		Vector3(14.5, 5.2, -20.5),
		Vector3(-6.0, 10.2, -23.5),
		Vector3(4.5, 10.8, -26.8),
		Vector3(26.5, 12.6, -28.6),
		Vector3(47.5, 15.2, -28.6),
		Vector3(62.5, 17.2, -28.6),
		Vector3(77.5, 19.2, -28.6),
	]

	for i in range(13):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		bot.position = Vector3(-5.5 + (i % 5) * 2.6, 1.5, 1.0 - (i / 5) * 2.2)
		bot.waypoints = wps
		bot.slime_limit_y = _slime_y
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("SLIME ASCENT — CLIMB RACE", "ALIVE: %d / 14" % (_alive_bots + 1))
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
	_hud.show_banner("CLIMB!", Color(0.30, 1.0, 0.58))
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
	if not _active or _ended:
		return
	_elapsed += delta
	_hud.set_timer(_elapsed)

	# Rising Pink Slime Tide!
	_slime_y = minf(17.6, _slime_y + 0.19 * delta)
	_slime_mesh.position.y = _slime_y
	_player.slime_limit_y = _slime_y - 0.1
	for b in _bots:
		b.slime_limit_y = _slime_y - 0.1


func _on_bot_fell(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d / 14" % (_alive_bots + 1))


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	GameState.record_round_result(false, false, 40, 70)
	_hud.show_result(false, "SLIMED!", "The rising pink slime got you! Reach the top faster next run!")


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 180, 200)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "SUMMIT CROWN!", "You escaped the rising slime in %.1fs! (+1 Crown, +180 Kudos)" % _elapsed)
