extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _hoverboards: Array[Dictionary] = []
var _elapsed: float = 0.0
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D
var _crown_base_y: float = 16.0


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -4.0)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-22, 7, -14), Vector3(22, 9, -40),
		Vector3(-24, 10, -76), Vector3(24, 14, -112),
		Vector3(-22, 18, -148),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -60.0, -104.0, -144.0], 24.0)
	_build_pipe_dream()
	_spawn_finalists()
	_setup_hud()
	_run_countdown()


func _build_pipe_dream() -> void:
	var deck_col := Color(0.16, 0.18, 0.40)
	var neon_cyan := Color(0.06, 0.88, 1.0)
	var neon_pink := Color(0.98, 0.18, 0.62)
	var gold := Color(1.0, 0.84, 0.12)
	var purple := Color(0.52, 0.22, 0.96)
	var mint := Color(0.20, 0.88, 0.62)

	# 1. Neon Start Station (z = 0 .. -12)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -6), Vector3(18, 1.0, 12), deck_col, neon_cyan, true)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 0.04, -10.5), Vector3(17, 0.08, 1.8), Color.WHITE, Vector3.ZERO, EnvironmentHelper.get_checker_texture())

	# 2. Cruising Neon Hoverboard Ferries + Laser Sweeper Gates (z = -14 .. -58)
	for rx in [-3.6, 3.6]:
		EnvironmentHelper.add_box_platform(self, Vector3(rx, -0.9, -35.0), Vector3(0.45, 0.45, 46.0), neon_cyan)

	for f in [
		[Vector3(0, 0.0, -18.0), -14.5, -28.5, 4.2, neon_pink],
		[Vector3(0, 0.0, -40.0), -34.0, -50.0, 4.6, purple],
	]:
		var hb := AnimatableBody3D.new()
		hb.position = f[0]
		hb.sync_to_physics = true
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(14.5, 0.8, 11.5)
		cs.shape = bs
		hb.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(14.5, 0.8, 11.5)
		mi.mesh = bm
		mi.material_override = EnvironmentHelper.make_vinyl_mat(deck_col, 0.22, 0.6)
		hb.add_child(mi)
		var glow := MeshInstance3D.new()
		var gm := BoxMesh.new()
		gm.size = Vector3(13.6, 0.14, 10.6)
		glow.mesh = gm
		glow.position.y = 0.42
		glow.material_override = EnvironmentHelper.make_vinyl_mat(f[4], 0.16, 0.8, f[4], 0.45)
		hb.add_child(glow)
		add_child(hb)
		_hoverboards.append({"body": hb, "max_z": f[1], "min_z": f[2], "speed": f[3], "dir": -1.0})

	add_child(Obstacles.SweeperArm.create(Vector3(0, 0.0, -24.0), 15.0, 1.0, neon_pink, 1.65))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0.0, -46.0), 15.0, 1.0, neon_cyan, -1.65))

	# 3. Mid-Way Checkpoint & Dual Whirlygig Launch Plaza (z = -56 .. -80)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -66.0), Vector3(19, 1.0, 22), purple, neon_cyan, true)
	var cp_area := Area3D.new()
	cp_area.position = Vector3(0, 1.5, -58.0)
	cp_area.collision_mask = 2
	var cpc := CollisionShape3D.new()
	var cpb := BoxShape3D.new()
	cpb.size = Vector3(18, 4.0, 4.0)
	cpc.shape = cpb
	cp_area.add_child(cpc)
	cp_area.body_entered.connect(func(b: Node3D) -> void:
		if b == _player:
			var cp := Vector3(0, 1.2, -58.0)
			if _player.spawn_point.distance_to(cp) > 1.0:
				_player.spawn_point = cp
				_hud.show_toast("PIPE DREAM CHECKPOINT!")
	)
	add_child(cp_area)

	add_child(Obstacles.BigFan.create(Vector3(-4.5, 0.2, -68.0), 4.4, 2.6))
	add_child(Obstacles.BigFan.create(Vector3(4.5, 0.2, -68.0), 4.4, -2.6))

	# 4. Uphill Neon Ascent Ramp: Pusher Pistons + Rolling Energy Boulders (z = -78 .. -128, y = 0 -> 10)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 4.8, -102.0), Vector3(16.0, 1.0, 50.0), 4.8, -1.0, Vector3(11.4, 0.0, 0.0), deck_col))
	EnvironmentHelper.add_safety_fence(self, Vector3(-7.8, 5.3, -102.0), 49.0, Vector3(11.4, 0.0, 0.0))
	EnvironmentHelper.add_safety_fence(self, Vector3(7.8, 5.3, -102.0), 49.0, Vector3(11.4, 0.0, 0.0))
	add_child(Obstacles.PusherBlock.create(Vector3(-7.2, 3.2, -90.0), Vector3(3.8, 2.0, 2.6), Vector3(1, 0, 0), 4.4, 3.0, 0.0, neon_pink))
	add_child(Obstacles.PusherBlock.create(Vector3(7.2, 6.2, -106.0), Vector3(3.8, 2.0, 2.6), Vector3(-1, 0, 0), 4.4, 3.2, 1.5, neon_cyan))
	for bi in range(6):
		add_child(Obstacles.RollingBoulder.create(Vector3(-5.0 + (bi % 4) * 3.3, 13.5, -122.0 + (bi / 4) * 16.0), 1.3, gold if bi % 2 == 0 else neon_pink))

	# 5. Summit Crown Shrine + Bounce Pad Jump to Grab the Golden Crown! (z = -134 .. -152, y = 10 -> 16)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 9.6, -138.0), Vector3(20, 1.2, 22), deck_col, gold, true)
	var pad := Obstacles.BounceDrum.create(Vector3(0, 10.2, -137.0), 2.3)
	pad.launch_y = 16.0
	add_child(pad)

	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 12.6, -146.5), 3.4, 1.2, mint, 28)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, 13.8, -146.5), 1.6, 1.0, purple, 20)

	# Floating Spinning Golden Crown Trigger — First Bean to touch it wins!
	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.65
	cm.bottom_radius = 1.15
	cm.height = 1.4
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, _crown_base_y, -146.5)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(gold, 0.12, 0.85, gold, 0.45)
	add_child(_crown_visual)

	var crown_area := Area3D.new()
	crown_area.position = Vector3(0, 15.6, -146.5)
	crown_area.collision_mask = 2
	var fc := CollisionShape3D.new()
	var fsp := SphereShape3D.new()
	fsp.radius = 2.6
	fc.shape = fsp
	crown_area.add_child(fc)
	crown_area.body_entered.connect(_on_crown_touched)
	add_child(crown_area)


func _spawn_finalists() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, -2.5)
	_player.spawn_point = Vector3(0, 1.2, -2.5)
	_player.slime_limit_y = -3.2
	_player.fell_in_slime.connect(func() -> void:
		_hud.show_toast("SLIMED! RESPAWNING...")
		_player.respawn_at_checkpoint()
	)
	add_child(_player)

	var wps: Array[Vector3] = [
		Vector3(0, 1.2, -19.0),
		Vector3(0, 1.2, -40.0),
		Vector3(0, 1.2, -58.0),
		Vector3(-4.5, 1.2, -68.0),
		Vector3(0, 5.2, -102.0),
		Vector3(0, 10.6, -137.0),
		Vector3(0, 15.6, -146.5),
	]
	for i in range(11):
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.RACE
		var sp := Vector3(-6.0 + (i % 4) * 4.0, 1.0, -1.5 - (i / 4) * 2.0)
		bot.position = sp
		bot.spawn_point = sp
		bot.waypoints = wps
		bot.slime_limit_y = -3.2
		bot.fell_in_slime.connect(func(b: BotBean) -> void: b.respawn_at_checkpoint())
		add_child(bot)
		_bots.append(bot)


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("NEON PIPE DREAM — FINAL", "FIRST TO CROWN WINS!")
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
	_hud.show_banner("GRAB THE CROWN!", Color(1.0, 0.86, 0.12))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.9).timeout
	if not _ended:
		_hud.show_banner("")


func _physics_process(delta: float) -> void:
	for h in _hoverboards:
		var hb: AnimatableBody3D = h["body"]
		hb.position.z += h["dir"] * h["speed"] * delta
		if hb.position.z <= h["min_z"]:
			h["dir"] = 1.0
		elif hb.position.z >= h["max_z"]:
			h["dir"] = -1.0
	if _crown_visual:
		_crown_visual.rotate_y(2.4 * delta)
		_crown_visual.position.y = _crown_base_y + sin(Time.get_ticks_msec() * 0.004) * 0.35
	if _active and not _ended:
		_elapsed += delta
		_hud.set_timer(_elapsed)
		_hud.set_race_progress((-_player.global_position.z / 146.5) * 100.0)


func _on_crown_touched(body: Node3D) -> void:
	if _ended:
		return
	if body == _player:
		_ended = true
		_player.can_move = false
		_player.celebrating = true
		GameState.record_round_result(true, true, 300, 260)
		AudioManager.play("win", 0.0)
		_hud.set_status("CROWN CLAIMED!")
		_hud.show_result(true, "CROWN CHAMPION!", "You grabbed the Golden Crown atop Neon Pipe Dream in %.1fs! (+1 Crown, +300 Kudos)" % _elapsed)
	elif body is BotBean:
		_ended = true
		_player.can_move = false
		GameState.record_round_result(false, false, 70, 100)
		_hud.set_status("CROWN TAKEN!")
		_hud.show_result(false, "CROWN LOST!", "A rival bean reached the Golden Crown first in %.1fs!" % _elapsed)
