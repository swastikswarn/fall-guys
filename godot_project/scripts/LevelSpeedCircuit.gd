extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "TURBO CONVEYOR CIRCUIT — RACE"
	start_banner = "FULL THROTTLE!"
	qualify_limit = 9
	finish_z = -230.0
	_waypoints = [
		Vector3(0, 1.0, -32.0), Vector3(0, 1.0, -72.0), Vector3(0, 1.0, -110.0),
		Vector3(0, 1.0, -150.0), Vector3(0, 1.0, -192.0), Vector3(0, 1.5, -230.0),
	]

func _build_course_geometry() -> void:
	var neon_orange := Color(1.0, 0.46, 0.08)
	var dark := Color(0.18, 0.20, 0.38)
	var lime := Color(0.24, 0.94, 0.36)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.84, 0.12)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -24), Vector3(24, 9, -82), Vector3(-24, 11, -148), Vector3(24, 10, -208)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -80.0, -146.0, -210.0], 24.0)

	add_start_deck(dark, neon_orange, 20.0, 12.0, -6.0)

	# Lap 1: High-Speed Alternating Forward & Reverse Conveyors + Donut Slalom (z = -14 .. -98)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 0.0, -34.0), Vector3(18.0, 1.0, 40.0), 6.8, -1.0, Vector3.ZERO, lime))
	for zi in [-22.0, -34.0, -46.0]:
		EnvironmentHelper.add_donut_bumper(self, Vector3(-4.5 if int(absf(zi)) % 4 == 2 else 4.5, 0.5, zi), pink)

	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 0.0, -76.0), Vector3(17.5, 1.0, 42.0), 4.6, 1.0, Vector3.ZERO, neon_orange))
	add_child(Obstacles.BounceDrum.create(Vector3(-5.0, 0.5, -66.0), 1.55))
	add_child(Obstacles.BounceDrum.create(Vector3(5.0, 0.5, -66.0), 1.55))
	add_child(Obstacles.SwingHammer.create(Vector3(0, 0.5, -82.0), 3.2, 0.0))

	# Mid Pit-Stop Checkpoint (z = -104)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -104.0), Vector3(19.0, 1.0, 12.0), dark, lime, true)
	add_checkpoint(Vector3(0, 0, -104.0), 18.0, "PIT-STOP CHECKPOINT!")

	# Lap 2: Twin Split Speed Lanes + Sweeper Chicanes (z = -114 .. -174)
	add_child(Obstacles.ConveyorBelt.create(Vector3(-5.2, 0.0, -142.0), Vector3(7.0, 1.0, 56.0), 6.5, -1.0, Vector3.ZERO, lime))
	add_child(Obstacles.ConveyorBelt.create(Vector3(5.2, 0.0, -142.0), Vector3(7.0, 1.0, 56.0), 6.5, -1.0, Vector3.ZERO, lime))
	add_child(Obstacles.SweeperArm.create(Vector3(-5.2, 0.5, -130.0), 6.8, 1.0, pink, 1.85))
	add_child(Obstacles.SweeperArm.create(Vector3(5.2, 0.5, -154.0), 6.8, 1.0, neon_orange, -1.85))

	# Lap 3: Final Door Chicane & Nitro Finish Sprint (z = -176 .. -230)
	add_checkpoint(Vector3(0, 0, -175.0), 19.0, "FINAL LAP!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -196.0), Vector3(18.0, 1.0, 42.0), dark, pink, true)
	add_door_wall(-186.0, 0.0, 5, 2, neon_orange, dark)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 0.1, -206.0), Vector3(16.0, 0.4, 20.0), 7.2, -1.0, Vector3.ZERO, lime))

	add_finish_deck(Vector3(0, 0.0, -230.0), dark, lime, gold, false)
