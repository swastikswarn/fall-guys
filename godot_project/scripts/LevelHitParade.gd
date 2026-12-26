extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "HIT PARADE FESTIVAL — RACE"
	start_banner = "PARADE ON!"
	qualify_limit = 10
	finish_z = -218.0
	_waypoints = [
		Vector3(0, 1.0, -24.0), Vector3(-4.5, 1.0, -52.0), Vector3(0, 1.0, -86.0),
		Vector3(0, 1.0, -124.0), Vector3(0, 1.0, -162.0), Vector3(0, 3.0, -196.0),
		Vector3(0, 5.2, -218.0),
	]

func _build_course_geometry() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.22, 0.56)
	var yellow := Color(1.0, 0.82, 0.12)
	var purple := Color(0.50, 0.22, 0.94)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -22), Vector3(24, 9, -78), Vector3(-24, 11, -138), Vector3(24, 10, -198)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -142.0, -200.0], 24.0)

	add_start_deck(cyan, pink, 20.0, 12.0, -6.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -24.0), Vector3(20.0, 1.0, 22.0), purple, yellow, true)
	add_door_wall(-24.0, 0.0, 5, 2, yellow, purple)

	# Narrow Balance Beams over Slime Moat
	EnvironmentHelper.add_styled_deck(self, Vector3(-5.0, -0.4, -52.0), Vector3(3.4, 0.9, 32.0), pink, yellow, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(0.0, -0.4, -52.0), Vector3(3.4, 0.9, 32.0), cyan, yellow, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.0, -0.4, -52.0), Vector3(3.4, 0.9, 32.0), pink, yellow, false)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0.2, -52.0), 17.0, 1.0, yellow, 1.55))

	# Donut Bumper Plaza + Mid Checkpoint (z = -84)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -88.0), Vector3(20.0, 1.0, 38.0), mint, pink, true)
	add_checkpoint(Vector3(0, 0, -72.0), 19.0, "PLAZA CHECKPOINT!")
	for dp in [Vector3(-5.2, 0, -80), Vector3(5.2, 0, -80), Vector3(0, 0, -88), Vector3(-4.8, 0, -96), Vector3(4.8, 0, -96), Vector3(0, 0, -104)]:
		EnvironmentHelper.add_donut_bumper(self, dp, pink if int(absf(dp.z)) % 2 == 0 else purple)

	# Twin Turntable & Pusher Bridge (z = -114 .. -176)
	add_checkpoint(Vector3(0, 0, -110.0), 19.0, "BRIDGE CHECKPOINT!")
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.8, 0, -120.0), 4.8, cyan, 2.0))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.8, 0, -120.0), 4.8, yellow, -2.0))
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -152.0), Vector3(18.0, 1.0, 48.0), purple, cyan, true)
	add_child(Obstacles.PusherBlock.create(Vector3(-7.5, 1.1, -138.0), Vector3(4.0, 2.0, 2.6), Vector3(1, 0, 0), 4.8, 3.0, 0.0, pink))
	add_child(Obstacles.PusherBlock.create(Vector3(7.5, 1.1, -150.0), Vector3(4.0, 2.0, 2.6), Vector3(-1, 0, 0), 4.8, 3.1, 1.8, yellow))
	add_child(Obstacles.PusherBlock.create(Vector3(-7.5, 1.1, -162.0), Vector3(4.0, 2.0, 2.6), Vector3(1, 0, 0), 4.8, 3.2, 0.9, pink))

	# Slime-Slick Uphill Parade Ramp + Swinging Wrecking Balls
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 2.2, -191.0), Vector3(15.5, 1.0, 30.0), 4.2, -1.0, Vector3(11.0, 0, 0), pink))
	add_child(Obstacles.SwingHammer.create(Vector3(-3.5, 2.6, -186.0), 3.0, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.5, 3.4, -196.0), 3.0, 2.5))

	add_finish_deck(Vector3(0, 5.0, -218.0), cyan, yellow, yellow, false)
