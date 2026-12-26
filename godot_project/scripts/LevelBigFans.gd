extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "WHIRLYGIG SKYWAY — RACE"
	start_banner = "DODGE THE BLADES!"
	qualify_limit = 9
	finish_z = -206.0
	_waypoints = [
		Vector3(-4.5, 1.0, -24.0), Vector3(0, 1.0, -52.0), Vector3(0, 1.0, -86.0),
		Vector3(-4.5, 1.0, -118.0), Vector3(0, 1.0, -154.0), Vector3(0, 1.5, -206.0),
	]

func _build_course_geometry() -> void:
	var cyan := Color(0.08, 0.80, 0.96)
	var pink := Color(0.98, 0.20, 0.56)
	var yellow := Color(1.0, 0.82, 0.12)
	var purple := Color(0.50, 0.22, 0.94)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -22), Vector3(24, 9, -74), Vector3(-24, 10, -132), Vector3(24, 11, -186)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -72.0, -134.0, -192.0], 24.0)

	add_start_deck(cyan, yellow, 20.0, 12.0, -6.0)

	# Fan Archipelago 1 (z = -16 .. -76)
	var discs1 := [
		[Vector3(-4.8, 0, -20.0), 4.8, 2.2, pink],
		[Vector3(4.8, 0, -20.0), 4.8, -2.2, yellow],
		[Vector3(0.0, 0, -32.0), 5.2, 2.4, cyan],
		[Vector3(-5.0, 0, -44.0), 4.8, -2.5, mint],
		[Vector3(5.0, 0, -44.0), 4.8, 2.5, pink],
		[Vector3(0.0, 0, -56.0), 5.2, -2.4, yellow],
		[Vector3(-4.6, 0, -68.0), 4.8, 2.7, cyan],
		[Vector3(4.6, 0, -68.0), 4.8, -2.7, pink],
	]
	for d in discs1:
		add_child(Obstacles.SpinTurntable.create(d[0], d[1], d[3], d[2] * 0.7))
		add_child(Obstacles.BigFan.create(d[0] + Vector3(0, 0.2, 0), d[1] * 0.92, d[2]))

	# Mid Sky Station + Checkpoint (z = -84)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -84.0), Vector3(20, 1.0, 12), purple, cyan, true)
	add_checkpoint(Vector3(0, 0, -84.0), 19.0, "SKYWAY CHECKPOINT!")

	# Dual Fan Bridges with Hammers (z = -94 .. -142)
	EnvironmentHelper.add_styled_deck(self, Vector3(-5.4, -0.5, -118.0), Vector3(7.4, 1.0, 50.0), cyan, yellow, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(5.4, -0.5, -118.0), Vector3(7.4, 1.0, 50.0), cyan, yellow, false)
	for fz in [-102.0, -118.0, -134.0]:
		add_child(Obstacles.BigFan.create(Vector3(-5.4, 0.0, fz), 4.6, 2.7))
		add_child(Obstacles.BigFan.create(Vector3(5.4, 0.0, fz), 4.6, -2.7))
	add_child(Obstacles.SwingHammer.create(Vector3(-5.4, 0, -110.0), 3.0, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(5.4, 0, -126.0), 3.0, 2.2))

	# Mega Triple Whirlygig Gauntlet Deck (z = -148 .. -194)
	add_checkpoint(Vector3(0, 0, -150.0), 19.0, "FINAL TURBINE!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -172.0), Vector3(19.0, 1.0, 44.0), purple, pink, true)
	for tz in [-158.0, -172.0, -186.0]:
		add_child(Obstacles.BigFan.create(Vector3(0.0, 0.0, tz), 6.2, 2.9 if int(absf(tz)) % 4 == 2 else -2.9))
	add_child(Obstacles.BounceDrum.create(Vector3(-5.5, 0, -165.0), 1.5))
	add_child(Obstacles.BounceDrum.create(Vector3(5.5, 0, -165.0), 1.5))

	add_finish_deck(Vector3(0, 0.0, -206.0), mint, yellow, yellow, false)
