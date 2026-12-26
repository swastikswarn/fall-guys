extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _real_waypoints: Array[Vector3] = []
var _qualified_count: int = 0
var _qualify_limit: int = 6
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -3.5)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-18, 5, -12), Vector3(18, 7, -28),
		Vector3(-20, 8, -50), Vector3(20, 6, -72),
		Vector3(-20, 9, -92),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-14.0, -44.0, -78.0, -104.0], 22.0)
	_build_tiptoe_course()
	_spawn_racers()
	_setup_hud()
	_run_countdown()


func _build_tiptoe_course() -> void:
	var cyan := Color(0.08, 0.78, 0.94)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.10)
	var purple := Color(0.50, 0.22, 0.92)

	# Start Deck
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -5.0), Vector3(18, 1.0, 10), cyan, yellow, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -8.5), Vector3(17, 0.08, 1.8), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# Stage 1 (6x12) + Safe Sanctuary Checkpoint + Stage 2 (6x12) -> 144 total tiles (~90m)!
	var cols := 6
	var stage_rows := 12
	var tile_w := 2.85
	var tile_d := 3.1
	var palette := [Color(0.98, 0.44, 0.68), Color(0.45, 0.84, 0.98), Color(1.0, 0.84, 0.34)]

	var stage1_end_z := _build_tiptoe_grid(-11.8, cols, stage_rows, tile_w, tile_d, palette)
	var mid_z := stage1_end_z - 4.5
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, mid_z), Vector3(18, 1.0, 7.5), purple, yellow, true)
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 1.5, mid_z)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(18, 4.0, 6.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 1.2, mid_z)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("HALFWAY CHECKPOINT!")
	)
	add_child(cp_area)
	_real_waypoints.append(Vector3(0, 0.6, mid_z))

	var stage2_end_z := _build_tiptoe_grid(mid_z - 6.0, cols, stage_rows, tile_w, tile_d, palette)
	var fin_z := stage2_end_z - 5.5
	_real_waypoints.append(Vector3(0, 1.5, fin_z))

	# Finish Deck & Crown
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.2, fin_z), Vector3(18, 1.2, 12), cyan, pink, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.44, fin_z + 4.2), Vector3(17, 0.08, 2.0), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	var finish_area := Area3D.new()
	finish_area.position = Vector3(0, 2.0, fin_z)
	finish_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fbs := BoxShape3D.new()
	fbs.size = Vector3(17, 4.5, 9)
	fc.shape = fbs
	finish_area.add_child(fc)
	finish_area.body_entered.connect(_on_finish_entered)
	add_child(finish_area)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 0.9, fin_z - 2.5), 1.7, 1.1, purple)
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.25
	cm.bottom_radius = 0.9
	cm.height = 1.0
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 2.4, fin_z - 2.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(yellow, 0.15, 0.8, yellow, 0.35)
	add_child(_crown_visual)


func _build_tiptoe_grid(start_z: float, cols: int, rows: int, tile_w: float, tile_d: float, palette: Array) -> float:
	var path_cells: Dictionary = {}
	var c := randi_range(1, 4)
	var r := 0
	path_cells[Vector2i(c, r)] = true
	var ordered_cells: Array[Vector2i] = [Vector2i(c, r)]

	while r < rows - 1:
		var move_choice := randi_range(0, 4)
		if move_choice <= 1 and c > 0 and not path_cells.has(Vector2i(c - 1, r)):
			c -= 1
		elif move_choice == 2 and c < cols - 1 and not path_cells.has(Vector2i(c + 1, r)):
			c += 1
		else:
			r += 1
		var cell := Vector2i(c, r)
		if not path_cells.has(cell):
			path_cells[cell] = true
			ordered_cells.append(cell)

	for cell in ordered_cells:
		var wx := -(cols - 1) * 0.5 * tile_w + cell.x * tile_w
		var wz := start_z - cell.y * tile_d
		_real_waypoints.append(Vector3(wx, 0.5, wz))

	for rr in range(rows):
		for cc in range(cols):
			var cell := Vector2i(cc, rr)
			var is_real := path_cells.has(cell)
			var near_real := false
			if not is_real:
				for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if path_cells.has(cell + off):
						near_real = true
						break
			var wx := -(cols - 1) * 0.5 * tile_w + cc * tile_w
			var wz := start_z - rr * tile_d
			var tcol: Color = palette[(rr + cc) % 3]
			add_child(Obstacles.TipToeTile.create(Vector3(wx, 0.0, wz), Vector3(tile_w - 0.14, 0.55, tile_d - 0.14), is_real, near_real, tcol))

	return start_z - (rows - 1) * tile_d


func _spawn_racers() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -2.8
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("OOPS! BACK TO START!")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-6.0 + (i % 5) * 3.0, 1.0, -1.5 - (i / 5) * 2.0)
		bot.position = sp
		bot.spawn_point = sp
		bot.waypoints = _real_waypoints
		bot.slime_limit_y = -2.8
		bot.fell_in_slime.connect(func(b: BotBean) -> void:
			b.current_wp = maxi(0, b.current_wp - 2)
			b.respawn_at_checkpoint()
		)
		add_child(bot)
		_bots.append(bot)


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("TIP TOE MYSTERY — LOGIC RACE", "QUALIFIED: 0 / %d" % _qualify_limit)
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
	_hud.show_banner("STEP CAREFULLY!", Color(0.30, 1.0, 0.58))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.85).timeout
	if not _ended:
		_hud.show_banner("")


func _physics_process(delta: float) -> void:
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 95.0) * 100.0)


func _on_finish_entered(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		_qualified_count += 1
		GameState.record_round_result(true, _qualified_count == 1, 150, 160)
		AudioManager.play("win", 0.0)
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		_hud.show_result(true, "QUALIFIED! (#%d)" % _qualified_count, "You solved Tip Toe Mystery in %.1fs! (+150 Kudos)" % _elapsed)
	elif body is BotBean and not body.qualified:
		body.qualified = true
		_qualified_count += 1
		_hud.set_status("QUALIFIED: %d / %d" % [_qualified_count, _qualify_limit])
		if _qualified_count >= _qualify_limit:
			_ended = true
			_player.can_move = false
			_hud.show_result(false, "ELIMINATED!", "All %d Tip Toe spots were taken!" % _qualify_limit)
