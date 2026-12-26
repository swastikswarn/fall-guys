extends Node3D

var _player: PlayerBean
var _hud: GameHUD
var _bots: Array[BotBean] = []
var _wedges: Array[Node3D] = []
var _alive_bots: int = 0
var _elapsed: float = 0.0
var _bomb_timer: float = 1.6
var _drop_timer: float = 4.5
var _active: bool = false
var _ended: bool = false
var _crown_visual: Node3D


func _ready() -> void:
	AudioManager.play_bgm("race")
	EnvironmentHelper.setup_candy_world(self, -5.0)
	EnvironmentHelper.spawn_clouds(self, [
		Vector3(-25, 6, -15), Vector3(25, 8, -15),
		Vector3(-24, 9, 18), Vector3(25, 7, 18),
	])
	EnvironmentHelper.spawn_stadium_decor(self, [-20.0, 20.0], 28.0)
	_build_coliseum()
	_spawn_players()
	_setup_hud()
	_run_countdown()


func _build_coliseum() -> void:
	var gold := Color(1.0, 0.80, 0.10)
	var pink := Color(0.98, 0.20, 0.56)
	var cyan := Color(0.08, 0.80, 0.96)
	var purple := Color(0.48, 0.20, 0.92)

	# Inner Solid Gold Platform
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.4, 0), 5.6, 0.8, gold, 32)

	# Outer Detachable Ring Platforms (12 tiles around perimeter!)
	for i in range(12):
		var ang := i * (TAU / 12.0)
		var pos := Vector3(cos(ang) * 11.2, -0.45, sin(ang) * 11.2)
		var tile := EnvironmentHelper.add_box_platform(self, pos, Vector3(5.6, 0.8, 5.2), pink if i % 2 == 0 else cyan, Vector3(0, -rad_to_deg(ang), 0))
		_wedges.append(tile)

	# 4 Stadium Crown Towers & Halo Ring
	for i in range(4):
		var ang := deg_to_rad(i * 90.0)
		EnvironmentHelper.add_cylinder_platform(self, Vector3(cos(ang) * 20.0, 3.0, sin(ang) * 20.0), 1.0, 10.5, purple, 20)

	_crown_visual = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.9
	cm.bottom_radius = 1.4
	cm.height = 1.4
	cm.radial_segments = 16
	_crown_visual.mesh = cm
	_crown_visual.position = Vector3(0, 7.2, 0)
	_crown_visual.material_override = EnvironmentHelper.make_vinyl_mat(gold, 0.15, 0.8, gold, 0.4)
	add_child(_crown_visual)


func _spawn_players() -> void:
	_player = PlayerBean.new()
	_player.position = Vector3(0, 1.0, 10.8)
	_player.slime_limit_y = -4.0
	_player.fell_in_slime.connect(_on_player_fell)
	add_child(_player)

	for i in range(15):
		var ang := deg_to_rad(25.0 + i * 22.0)
		var rad := 4.0 if i < 5 else 10.6
		var bot := BotBean.new()
		bot.mode = BotBean.Mode.SURVIVAL
		bot.sweeper_center = Vector3.ZERO
		bot.position = Vector3(cos(ang) * rad, 1.0, sin(ang) * rad)
		bot.slime_limit_y = -4.0
		bot.fell_in_slime.connect(_on_bot_fell)
		add_child(bot)
		_bots.append(bot)
		_alive_bots += 1


func _setup_hud() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_hud.set_round_info("ROYAL BLAST FINALE — FINAL", "ALIVE: %d / 16" % (_alive_bots + 1))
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
	_hud.show_banner("BLAST!", Color(1.0, 0.36, 0.24))
	AudioManager.play("go", 0.0)
	_active = true
	_player.can_move = true
	_player.set_mouse_capture(true)
	for b in _bots:
		b.can_move = true
	await get_tree().create_timer(0.8).timeout
	if not _ended:
		_hud.show_banner("")


func _spawn_blast_bomb() -> void:
	var ang := randf_range(0, TAU)
	var rad := randf_range(2.5, 11.5)
	var pos := Vector3(cos(ang) * rad, 8.0, sin(ang) * rad)

	var bomb := RigidBody3D.new()
	bomb.position = pos
	bomb.collision_layer = 4
	bomb.collision_mask = 1 | 2
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.72
	cs.shape = sp
	bomb.add_child(cs)

	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.72
	sm.height = 1.44
	mi.mesh = sm
	var bmat := EnvironmentHelper.make_vinyl_mat(Color(0.14, 0.14, 0.24), 0.2, 0.7, Color(1.0, 0.26, 0.12), 0.35)
	mi.material_override = bmat
	bomb.add_child(mi)
	add_child(bomb)

	# Fuse countdown -> Blast knockback shockwave!
	await get_tree().create_timer(2.1).timeout
	if not is_instance_valid(bomb):
		return
	var bpos := bomb.global_position
	bomb.queue_free()
	AudioManager.play("bonk", 0.1)
	for node in get_tree().get_nodes_in_group("beans"):
		if node is Node3D and node.has_method("apply_knockback"):
			var diff: Vector3 = node.global_position - bpos
			if diff.length() < 5.8:
				var dir := Vector3(diff.x, 0.0, diff.z).normalized()
				if dir.length() < 0.1:
					dir = Vector3(1, 0, 0)
				node.apply_knockback(dir * 14.5 + Vector3(0, 7.5, 0))


func _physics_process(delta: float) -> void:
	if _crown_visual:
		_crown_visual.rotate_y(1.8 * delta)
	if not _active or _ended:
		return
	_elapsed += delta
	_hud.set_timer(_elapsed)

	_bomb_timer -= delta
	if _bomb_timer <= 0.0:
		_bomb_timer = 1.45
		_spawn_blast_bomb()

	_drop_timer -= delta
	if _drop_timer <= 0.0 and _wedges.size() > 2:
		_drop_timer = 4.2
		var idx := randi() % _wedges.size()
		var w := _wedges[idx]
		_wedges.remove_at(idx)
		if is_instance_valid(w):
			var tw := create_tween()
			tw.tween_property(w, "position:y", -8.0, 1.1)
			tw.tween_callback(w.queue_free)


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
		GameState.record_round_result(true, true, 260, 280)
		AudioManager.play("win", 0.0)
		_hud.show_result(true, "CROWN WINNER!", "Last Bean Standing in Royal Blast Finale! (+1 Crown, +260 Kudos)")


func _on_player_fell() -> void:
	if _ended:
		return
	_ended = true
	_player.can_move = false
	GameState.record_round_result(false, false, 45, 80)
	_hud.show_result(false, "BLASTED!", "You got blasted into the pink slime! %d beans remained." % _alive_bots)
