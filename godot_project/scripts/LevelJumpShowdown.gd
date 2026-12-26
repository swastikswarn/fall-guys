extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RING_SURVIVAL
	round_title = "JUMP BLOWDOWN FINALE — FINAL"
	start_banner = "JUMP TO WIN THE CROWN!"
	bot_count = 15
	survival_duration = 55.0
	slime_y_start = -3.8
	ring_sweeper_accel = true

func _build_course_geometry() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.82, 0.12)
	var purple := Color(0.50, 0.22, 0.94)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-22, 8, -18), Vector3(22, 9, -20), Vector3(-20, 10, 22), Vector3(22, 8, 22)])
	EnvironmentHelper.spawn_stadium_decor(self, [-24.0, 24.0], 26.0)

	# Center Hub Disc + 8 Drop-Away Pie Wedge Platforms!
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.5, 0), 5.6, 1.2, purple, 32)
	var cols := [cyan, pink, gold, mint]
	for wi in range(8):
		var ang := float(wi) * (TAU / 8.0)
		var pos := Vector3(cos(ang) * 9.8, -0.55, sin(ang) * 9.8)
		var tile := StaticBody3D.new()
		tile.position = pos
		tile.rotation.y = -ang
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(8.5, 1.1, 6.2)
		cs.shape = bs
		tile.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(8.5, 1.1, 6.2)
		mi.mesh = bm
		mi.material_override = EnvironmentHelper.make_vinyl_mat(cols[wi % cols.size()], 0.24, 0.55)
		tile.add_child(mi)
		add_child(tile)
		if wi % 2 == 1:
			_drop_tiles.append(tile)
	_drop_tiles.shuffle()

	# Accelerating Low + High Jump Sweeper Bars + Central Rotating Big Fan Hazard!
	var sw_low := Obstacles.SweeperArm.create(Vector3(0, 0.18, 0), 27.5, 0.9, pink, 1.45)
	add_child(sw_low)
	_moving_sweepers.append(sw_low)
	var sw_high := Obstacles.SweeperArm.create(Vector3(0, 0.18, 0), 26.0, 1.35, gold, -1.25)
	add_child(sw_high)
	_moving_sweepers.append(sw_high)
	add_child(Obstacles.BigFan.create(Vector3(0, 0.3, 0), 5.4, 2.2))
