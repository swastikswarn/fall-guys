extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.CROWN_FINAL
	round_title = "FALL MOUNTAIN CROWN — FINAL"
	start_banner = "CLAIM THE CROWN!"
	bot_count = 11
	finish_z = -202.0
	_waypoints = [
		Vector3(0, 1.5, -24.0), Vector3(0, 4.5, -58.0), Vector3(0, 8.0, -94.0),
		Vector3(0, 12.0, -132.0), Vector3(0, 16.5, -168.0), Vector3(0, 21.5, -202.0),
	]

func _build_course_geometry() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.82, 0.12)
	var purple := Color(0.50, 0.22, 0.94)
	var orange := Color(1.0, 0.48, 0.12)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 9, -22), Vector3(24, 14, -78), Vector3(-24, 19, -136), Vector3(24, 23, -188)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -136.0, -190.0], 24.0)

	add_start_deck(cyan, gold, 20.0, 12.0, -6.0)

	# Huge Continuous Uphill Fall Mountain Slope + Hazards (z = -12 .. -188, y = 0 -> 18.2)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 8.8, -100.0), Vector3(19.0, 1.2, 178.0), purple, Vector3(6.2, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(-9.3, 9.4, -100.0), 176.0, Vector3(6.2, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(9.3, 9.4, -100.0), 176.0, Vector3(6.2, 0, 0))

	# Zone 1: Breakable Door Wall at lower slope + Spinners
	add_door_wall(-26.0, 1.4, 5, 2, orange, cyan)
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.5, 4.4, -52.0), 4.6, pink, 2.0))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.5, 4.4, -52.0), 4.6, gold, -2.0))

	# Zone 2: Donut Bumper Field + Checkpoints
	add_checkpoint(Vector3(0, 7.6, -78.0), 19.0, "MOUNTAIN CHECKPOINT!")
	for di in range(8):
		var dz := -74.0 - float(di) * 10.0
		var dy := 6.6 + float(di) * 1.08
		EnvironmentHelper.add_donut_bumper(self, Vector3(-4.6 if di % 2 == 0 else 4.6, dy, dz), pink if di % 2 == 0 else mint)

	# Zone 3: Twin Swinging Hammers & Rolling Boulder Barrage!
	add_checkpoint(Vector3(0, 13.0, -132.0), 19.0, "FINAL ASCENT!")
	add_child(Obstacles.SwingHammer.create(Vector3(-4.0, 11.4, -118.0), 3.1, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(4.0, 12.6, -128.0), 3.1, 2.7))
	add_child(Obstacles.SwingHammer.create(Vector3(0.0, 14.8, -148.0), 3.4, 1.2))
	add_child(Obstacles.SwingHammer.create(Vector3(-4.2, 16.5, -165.0), 3.2, 0.4))
	add_child(Obstacles.SwingHammer.create(Vector3(4.2, 16.5, -165.0), 3.2, 3.1))

	for bi in range(10):
		var bx := -6.0 + float(bi % 4) * 4.0
		var bz := -178.0 + float(bi / 4) * 32.0
		add_child(Obstacles.RollingBoulder.create(Vector3(bx, 22.0, bz), 1.35, orange if bi % 2 == 0 else gold))

	# Summit Crown Pedestal (Bounce Drum -> Touch the Floating Crown!)
	add_finish_deck(Vector3(0, 18.4, -198.0), cyan, pink, gold, true)
