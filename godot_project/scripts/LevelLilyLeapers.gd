extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "LILY LEAPERS MARATHON — RACE"
	start_banner = "BOUNCE ACROSS!"
	qualify_limit = 9
	finish_z = -194.0
	_waypoints = [
		Vector3(0, 1.5, -24.0), Vector3(0, 2.8, -46.0), Vector3(0, 3.2, -68.0),
		Vector3(0, 3.6, -98.0), Vector3(0, 4.8, -128.0), Vector3(0, 5.2, -164.0),
		Vector3(0, 6.2, -194.0),
	]

func _build_course_geometry() -> void:
	var emerald := Color(0.14, 0.82, 0.50)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.82, 0.12)
	var wood := Color(0.74, 0.42, 0.18)
	var cyan := Color(0.08, 0.80, 0.94)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-22, 8, -24), Vector3(22, 9, -76), Vector3(-22, 11, -128), Vector3(22, 11, -176)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -72.0, -130.0, -182.0], 24.0)

	add_start_deck(emerald, gold, 19.0, 12.0, -6.0)

	# Stage 1 Bounce Pads
	var pads1 := [
		[Vector3(-4.5, 0.0, -16.0), 3.3], [Vector3(4.5, 0.0, -16.0), 3.3],
		[Vector3(0.0, 0.8, -24.5), 3.7],
		[Vector3(-5.0, 1.4, -33.0), 3.3], [Vector3(5.0, 1.4, -33.0), 3.3],
		[Vector3(0.0, 2.2, -41.5), 3.7],
		[Vector3(-4.2, 2.6, -50.0), 3.3], [Vector3(4.2, 2.6, -50.0), 3.3],
	]
	for p in pads1:
		EnvironmentHelper.add_cylinder_platform(self, p[0], p[1], 0.55, emerald, 28)
		var d := Obstacles.BounceDrum.create(p[0] + Vector3(0, 0.1, 0), p[1] * 0.58)
		d.launch_y = 14.5
		add_child(d)

	# Mid Jungle Sanctuary + Checkpoint (z = -62)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 2.5, -64.0), Vector3(18, 1.1, 14), wood, gold, true)
	add_checkpoint(Vector3(0, 3.0, -64.0), 18.0, "CANOPY CHECKPOINT!")

	# Stage 2 Twin Vine Balance Bridges + Sweeper Vines
	EnvironmentHelper.add_styled_deck(self, Vector3(-5.2, 2.8, -86.0), Vector3(5.5, 0.9, 26.0), wood, emerald, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.2, 2.8, -86.0), Vector3(5.5, 0.9, 26.0), wood, emerald, false)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 3.3, -86.0), 16.0, 0.9, pink, 1.65))

	# Stage 3 Vertical Climbing Lily Tower (y = 3 -> 6)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 2.8, -104.0), Vector3(17, 1.0, 10), emerald, gold, true)
	add_checkpoint(Vector3(0, 3.3, -104.0), 17.0, "HIGH CANOPY!")
	var pads2 := [
		[Vector3(-4.2, 3.4, -114.0), 3.4], [Vector3(4.2, 3.4, -114.0), 3.4],
		[Vector3(0.0, 4.2, -123.0), 3.8],
		[Vector3(-4.5, 4.8, -132.5), 3.3], [Vector3(4.5, 4.8, -132.5), 3.3],
		[Vector3(0.0, 5.2, -142.0), 3.8],
	]
	for p in pads2:
		EnvironmentHelper.add_cylinder_platform(self, p[0], p[1], 0.55, emerald, 28)
		var d2 := Obstacles.BounceDrum.create(p[0] + Vector3(0, 0.1, 0), p[1] * 0.58)
		d2.launch_y = 14.8
		add_child(d2)

	# Stage 4 Big Fan Canopy & Final Rolling Boulders (z = -152 .. -184)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 4.8, -165.0), Vector3(16.0, 1.0, 30.0), cyan, gold, true)
	add_child(Obstacles.BigFan.create(Vector3(0, 5.4, -158.0), 4.8, 2.6))
	for bi in range(4):
		add_child(Obstacles.RollingBoulder.create(Vector3(-4.5 + bi * 3.0, 8.5, -174.0 + (bi % 2) * 3.0), 1.25, wood))

	add_finish_deck(Vector3(0, 5.6, -194.0), emerald, gold, pink, false)
