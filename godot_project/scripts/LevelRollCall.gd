extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "BARREL ROLL BRIDGE — RACE"
	start_banner = "KEEP BALANCING!"
	qualify_limit = 9
	finish_z = -188.0
	_waypoints = [
		Vector3(0, 1.0, -24.0), Vector3(0, 1.0, -52.0), Vector3(0, 1.0, -76.0),
		Vector3(0, 1.0, -106.0), Vector3(0, 1.0, -138.0), Vector3(0, 1.5, -188.0),
	]

func _build_course_geometry() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.22, 0.56)
	var yellow := Color(1.0, 0.82, 0.12)
	var purple := Color(0.50, 0.22, 0.94)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -20), Vector3(24, 9, -76), Vector3(-24, 11, -134), Vector3(24, 10, -180)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -74.0, -132.0, -180.0], 24.0)

	add_start_deck(cyan, yellow, 20.0, 12.0, -6.0)

	# First Roller Barrel Trio (z = -24 .. -62)
	for ri in range(3):
		var rz := -24.0 - float(ri) * 14.5
		var spd := 0.85 if ri % 2 == 0 else -0.85
		add_child(Obstacles.RotatingDrumRoller.create(Vector3(0, -3.5, rz), 4.0, 14.0, pink if ri % 2 == 0 else cyan, spd, ri))

	# Mid Turntable Sanctuary Checkpoint (z = -72)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -72.0), Vector3(19.0, 1.0, 12.0), purple, yellow, true)
	add_checkpoint(Vector3(0, 0, -72.0), 18.0, "ROLLER CHECKPOINT!")

	# Second Roller Barrel Quartet + Sweeper Blades (z = -90 .. -138)
	for ri in range(4):
		var rz := -90.0 - float(ri) * 14.5
		var spd := -0.95 if ri % 2 == 0 else 0.95
		add_child(Obstacles.RotatingDrumRoller.create(Vector3(0, -3.5, rz), 4.0, 14.0, mint if ri % 2 == 0 else yellow, spd, ri + 3))

	# Final Turntable & Hammer Sprint Deck (z = -152 .. -188)
	add_checkpoint(Vector3(0, 0, -150.0), 18.0, "FINAL STRETCH!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -162.0), Vector3(18.0, 1.0, 28.0), purple, mint, true)
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.5, 0.1, -158.0), 4.4, pink, 2.0))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.5, 0.1, -158.0), 4.4, yellow, -2.0))
	add_child(Obstacles.SwingHammer.create(Vector3(0, 0, -170.0), 3.2, 0.0))

	add_finish_deck(Vector3(0, 0.0, -188.0), cyan, yellow, yellow, false)
