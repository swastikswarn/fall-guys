extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _tiles: Array[Dictionary] = []  # {body, col, mesh, fruit_node, fruit_id, pos, mat}
var _jumbo_fruit_holder: Node3D
var _jumbo_label: Label3D
var _alive_bots: int = 0
var _wave: int = 1
var _max_waves: int = 4
var _phase: String = "WAIT"  # MEMORIZE, FIND, DROP
var _phase_timer: float = 0.0
var _target_fruit: int = 0
var _active: bool = false
var _ended: bool = false

const FRUIT_NAMES := ["CHERRY", "ORANGE", "BANANA", "MELON"]
const FRUIT_COLS := [
	Color(0.96, 0.16, 0.34),
	Color(1.00, 0.50, 0.08),
	Color(1.00, 0.86, 0.12),
	Color(0.18, 0.84, 0.46),
]


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -4.0)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-20, 6, -12), Vector3(20, 8, -12),
		Vector3(-18, 9, 14), Vector3(19, 7, 14),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, 14.0], 26.0)
	_build_memory_arena()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_memory_arena() -> void:
	# Outer Purple Rim Frame (safe walkways around edges are open — stay on tiles!)
	var rim_col := Color(0.50, 0.22, 0.92)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.1, -11.5), Vector3(23.0, 1.0, 1.4), rim_col)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.1, 11.5), Vector3(23.0, 1.0, 1.4), rim_col)
	EnvironmentHelper.add_box_platform(self, Vector3(-11.5, 0.1, 0), Vector3(1.4, 1.0, 23.0), rim_col)
	EnvironmentHelper.add_box_platform(self, Vector3(11.5, 0.1, 0), Vector3(1.4, 1.0, 23.0), rim_col)

	# 4x4 Grid of Memory Tiles
	var spacing := 5.1
	for r in range(4):
		for c in range(4):
			var tx := -1.5 * spacing + c * spacing
			var tz := -1.5 * spacing + r * spacing
			var body := StaticBody3D.new()
			body.position = Vector3(tx, 0.0, tz)
			add_child(body)

			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(4.6, 0.8, 4.6)
			cs.shape = bs
			body.add_child(cs)

			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(4.6, 0.8, 4.6)
			mi.mesh = bm
			var mat := EnvironmentHelper.make_vinyl_mat(Color(0.22, 0.82, 0.96), 0.24, 0.55)
			mi.material_override = mat
			body.add_child(mi)

			var pad := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 1.55
			pm.bottom_radius = 1.55
			pm.height = 0.10
			pad.mesh = pm
			pad.position.y = 0.42
			pad.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE, 0.22, 0.5)
			body.add_child(pad)

			var fnode := Node3D.new()
			fnode.position.y = 0.55
			body.add_child(fnode)

			_tiles.append({
				"body": body,
				"col": cs,
				"mat": mat,
				"fruit_node": fnode,
				"fruit_id": 0,
				"pos": Vector3(tx, 0.0, tz),
			})

	# Giant Stadium Jumbotron Screen at -Z
	EnvironmentHelper.add_cylinder_platform(self, Vector3(-8.5, 4.2, -15.5), 0.7, 8.8, Color(1.0, 0.82, 0.10), 20)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(8.5, 4.2, -15.5), 0.7, 8.8, Color(1.0, 0.82, 0.10), 20)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 8.4, -15.5), Vector3(19.0, 6.8, 1.4), Color(0.98, 0.20, 0.56))
	EnvironmentHelper.add_box_platform(self, Vector3(0, 8.4, -14.7), Vector3(16.6, 5.2, 0.3), Color(0.10, 0.12, 0.24))

	_jumbo_fruit_holder = Node3D.new()
	_jumbo_fruit_holder.position = Vector3(0, 7.6, -13.9)
	_jumbo_fruit_holder.scale = Vector3.ONE * 2.1
	add_child(_jumbo_fruit_holder)

	_jumbo_label = Label3D.new()
	_jumbo_label.text = "MEMORIZE!"
	_jumbo_label.font_size = 96
	_jumbo_label.position = Vector3(0, 10.1, -14.4)
	_jumbo_label.modulate = Color(1.0, 0.88, 0.16)
	add_child(_jumbo_label)

	_shuffle_tiles()


func _make_fruit_mesh(parent: Node3D, fruit_id: int) -> void:
	for c in parent.get_children():
		c.queue_free()
	var col: Color = FRUIT_COLS[fruit_id]
	var fmat := EnvironmentHelper.make_vinyl_mat(col, 0.20, 0.65, col, 0.15)
	var stem_mat := EnvironmentHelper.make_vinyl_mat(Color(0.20, 0.82, 0.34), 0.28, 0.45)

	if fruit_id == 0:  # Cherry pair
		for sx in [-0.40, 0.40]:
			var sp := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.42
			sm.height = 0.84
			sp.mesh = sm
			sp.position = Vector3(sx, 0.42, 0)
			sp.material_override = fmat
			parent.add_child(sp)
			var st := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.06
			cm.bottom_radius = 0.06
			cm.height = 0.78
			st.mesh = cm
			st.position = Vector3(sx * 0.5, 0.96, 0)
			st.rotation_degrees.z = -20.0 if sx < 0 else 20.0
			st.material_override = stem_mat
			parent.add_child(st)
	elif fruit_id == 1:  # Orange
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.62
		sm.height = 1.15
		sp.mesh = sm
		sp.position.y = 0.60
		sp.material_override = fmat
		parent.add_child(sp)
		var leaf := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.45, 0.10, 0.22)
		leaf.mesh = bm
		leaf.position = Vector3(0.22, 1.22, 0)
		leaf.rotation_degrees.z = 22.0
		leaf.material_override = stem_mat
		parent.add_child(leaf)
	elif fruit_id == 2:  # Banana
		var cap := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.26
		cm.height = 1.45
		cap.mesh = cm
		cap.position.y = 0.68
		cap.rotation_degrees = Vector3(0, 0, 38)
		cap.material_override = fmat
		parent.add_child(cap)
	else:  # Watermelon
		var cyl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.68
		cm.bottom_radius = 0.68
		cm.height = 0.34
		cyl.mesh = cm
		cyl.position.y = 0.55
		cyl.rotation_degrees.x = 90.0
		cyl.material_override = fmat
		parent.add_child(cyl)
		var rind := MeshInstance3D.new()
		var rm := TorusMesh.new()
		rm.inner_radius = 0.62
		rm.outer_radius = 0.78
		rind.mesh = rm
		rind.position.y = 0.55
		rind.material_override = stem_mat
		parent.add_child(rind)


func _shuffle_tiles() -> void:
	var pool: Array[int] = [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3]
	pool.shuffle()
	var tile_colors := [
		Color(0.98, 0.38, 0.64),
		Color(1.00, 0.64, 0.20),
		Color(1.00, 0.84, 0.22),
		Color(0.24, 0.84, 0.64),
	]
	for i in range(_tiles.size()):
		var t: Dictionary = _tiles[i]
		t["fruit_id"] = pool[i]
		(t["body"] as StaticBody3D).position = t["pos"]
		(t["body"] as StaticBody3D).visible = true
		(t["col"] as CollisionShape3D).disabled = false
		(t["mat"] as StandardMaterial3D).albedo_color = tile_colors[pool[i]]
		(t["fruit_node"] as Node3D).visible = true
		_make_fruit_mesh(t["fruit_node"], pool[i])


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(-2.5, 1.2, 2.5)
	_player.slime_limit_y = -3.2
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	for i in range(15):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		bot.position = Vector3(-7.5 + (i % 4) * 5.0, 1.2, -7.5 + (i / 4) * 5.0)
		bot.slime_limit_y = -3.2
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("FRUIT MEMORY MATCH — LOGIC", "WAVE 1 / %d  •  ALIVE: %d" % [_max_waves, _alive_bots + 1])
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
	_hud.show_banner("MEMORIZE!", Color(0.30, 1.0, 0.58))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	_start_memorize_phase()


func _start_memorize_phase() -> void:
	_phase = "MEMORIZE"
	_phase_timer = 4.5
	_shuffle_tiles()
	for c in _jumbo_fruit_holder.get_children():
		c.queue_free()
	_jumbo_label.text = "WAVE %d: MEMORIZE!" % _wave
	_hud.set_round_info("FRUIT MEMORY MATCH — WAVE %d/%d" % [_wave, _max_waves], "ALIVE: %d" % (_alive_bots + 1))
	_hud.show_banner("MEMORIZE FRUITS!", Color(0.08, 0.86, 1.0))
	_direct_bots_random()


func _start_find_phase() -> void:
	_phase = "FIND"
	_phase_timer = 3.6
	_target_fruit = randi() % 4
	for t in _tiles:
		(t["fruit_node"] as Node3D).visible = false
		(t["mat"] as StandardMaterial3D).albedo_color = Color(0.42, 0.36, 0.78)
	_make_fruit_mesh(_jumbo_fruit_holder, _target_fruit)
	_jumbo_label.text = "STAND ON: %s!" % FRUIT_NAMES[_target_fruit]
	_hud.show_banner("FIND: %s!" % FRUIT_NAMES[_target_fruit], FRUIT_COLS[_target_fruit])
	AudioManager.play("countdown", 0.0)
	_direct_bots_to_target()


func _start_drop_phase() -> void:
	_phase = "DROP"
	_phase_timer = 2.4
	_hud.show_banner("")
	for t in _tiles:
		if t["fruit_id"] == _target_fruit:
			(t["fruit_node"] as Node3D).visible = true
			(t["mat"] as StandardMaterial3D).albedo_color = Color(0.22, 0.94, 0.54)
		else:
			(t["col"] as CollisionShape3D).disabled = true
			(t["body"] as StaticBody3D).visible = false
	AudioManager.play("door_break", 0.0)


func _direct_bots_random() -> void:
	for b in _bots:
		if b.eliminated:
			continue
		var t: Dictionary = _tiles[randi() % _tiles.size()]
		var pos: Vector3 = t["pos"] + Vector3(randf_range(-1.2, 1.2), 1.0, randf_range(-1.2, 1.2))
		b.waypoints = [pos]
		b.current_wp = 0


func _direct_bots_to_target() -> void:
	var good_tiles: Array[Vector3] = []
	var bad_tiles: Array[Vector3] = []
	for t in _tiles:
		if t["fruit_id"] == _target_fruit:
			good_tiles.append(t["pos"])
		else:
			bad_tiles.append(t["pos"])
	for b in _bots:
		if b.eliminated:
			continue
		var pick_good := randf() < 0.74
		var pool := good_tiles if pick_good else bad_tiles
		var pos: Vector3 = pool[randi() % pool.size()] + Vector3(randf_range(-1.1, 1.1), 1.0, randf_range(-1.1, 1.1))
		b.waypoints = [pos]
		b.current_wp = 0


func _physics_process(delta: float) -> void:
	if _jumbo_fruit_holder:
		_jumbo_fruit_holder.rotate_y(1.5 * delta)
	if not _active or _ended:
		return

	_phase_timer -= delta
	_hud.set_timer(maxf(0.0, _phase_timer))

	if _phase == "MEMORIZE":
		if _phase_timer < 3.0:
			_hud.show_banner("")
		if _phase_timer <= 0.0:
			_start_find_phase()
	elif _phase == "FIND":
		if _phase_timer <= 0.0:
			_start_drop_phase()
	elif _phase == "DROP":
		if _phase_timer <= 0.0:
			_wave += 1
			if _wave > _max_waves:
				_ended = true
				_player.can_move = false
				_player.celebrating = true
				GameState.record_round_result(true, true, 180, 190)
				AudioManager.play("win", 0.0)
				_hud.show_result(true, "MEMORY MASTER!", "You survived all %d Fruit Memory waves! (+1 Crown, +180 Kudos)" % _max_waves)
			else:
				_start_memorize_phase()


func _on_bot_fell(bot: BotBean) -> void:
	if bot.eliminated or _ended:
		return
	bot.eliminated = true
	bot.visible = false
	_alive_bots -= 1
	_hud.set_status("ALIVE: %d" % (_alive_bots + 1))


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	GameState.record_round_result(false, false, 40, 70)
	_hud.show_result(false, "WRONG TILE!", "You fell into the slime on Wave %d!" % _wave)
