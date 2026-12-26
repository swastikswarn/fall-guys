extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "TUNDRA YETI SPRINT — RACE"
	start_banner = "CHILL & SPRINT!"
	qualify_limit = 9
	finish_z = -222.0
	_waypoints = [
		Vector3(0, 1.0, -28.0), Vector3(-4.5, 1.0, -64.0), Vector3(0, 1.0, -96.0),
		Vector3(0, 1.0, -134.0), Vector3(0, 2.5, -174.0), Vector3(0, 4.2, -222.0),
	]

func _build_course_geometry() -> void:
	var ice := Color(0.56, 0.90, 1.0)
	var deep_blue := Color(0.14, 0.36, 0.88)
	var snow := Color(0.95, 0.98, 1.0)
	var pink := Color(0.98, 0.22, 0.56)
	var gold := Color(1.0, 0.82, 0.14)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -22), Vector3(24, 9, -78), Vector3(-24, 11, -138), Vector3(24, 10, -198)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -142.0, -204.0], 24.0)

	add_start_deck(ice, deep_blue, 20.0, 12.0, -6.0)

	# Zone 1 Fast Glacier Slip-Way + Snowball Boulders (z = -14 .. -50)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 0.0, -32.0), Vector3(17.0, 1.0, 36.0), 6.2, -1.0, Vector3.ZERO, ice))
	for si in range(5):
		add_child(Obstacles.RollingBoulder.create(Vector3(-5.0 + si * 2.5, 2.8, -42.0 + (si % 2) * 8.0), 1.35, snow))

	# Zone 2 Twin Frozen See-Saws (z = -56 .. -86)
	add_seesaw_pair(Vector3(0, 0, -58.0), ice, pink, 13.0)
	add_seesaw_pair(Vector3(0, 0, -75.0), deep_blue, ice, 13.0)

	# Zone 3 Halfway Iceberg Checkpoint & Yeti Puncher Gauntlet (z = -92 .. -146)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -94.0), Vector3(19.0, 1.0, 12.0), snow, deep_blue, true)
	add_checkpoint(Vector3(0, 0, -94.0), 18.0, "GLACIER CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -124.0), Vector3(18.0, 1.0, 44.0), ice, pink, true)
	add_child(Obstacles.PusherBlock.create(Vector3(-7.6, 1.1, -108.0), Vector3(4.2, 2.0, 2.6), Vector3(1, 0, 0), 4.9, 3.0, 0.0, snow))
	add_child(Obstacles.PusherBlock.create(Vector3(7.6, 1.1, -120.0), Vector3(4.2, 2.0, 2.6), Vector3(-1, 0, 0), 4.9, 3.1, 1.8, deep_blue))
	add_child(Obstacles.PusherBlock.create(Vector3(-7.6, 1.1, -132.0), Vector3(4.2, 2.0, 2.6), Vector3(1, 0, 0), 4.9, 3.3, 0.9, snow))
	add_child(Obstacles.SwingHammer.create(Vector3(0, 0, -140.0), 3.3, 0.0))

	# Zone 4 Ice Fan Flurry & Summit Glacier Slope (z = -152 .. -208)
	add_checkpoint(Vector3(0, 0, -150.0), 18.0, "BLIZZARD RIDGE!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -166.0), Vector3(18.0, 1.0, 26.0), deep_blue, ice, true)
	add_child(Obstacles.BigFan.create(Vector3(-4.5, 0.2, -162.0), 4.4, 2.7))
	add_child(Obstacles.BigFan.create(Vector3(4.5, 0.2, -162.0), 4.4, -2.7))
	EnvironmentHelper.add_box_platform(self, Vector3(0, 1.8, -194.0), Vector3(15.5, 1.0, 28.0), ice, Vector3(10.0, 0, 0))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 2.1, -194.0), 14.0, 1.0, pink, 1.85))

	add_finish_deck(Vector3(0, 4.0, -222.0), snow, deep_blue, gold, false)
