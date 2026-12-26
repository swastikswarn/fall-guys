extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "BLIZZARD SUMMIT ASCENT — RACE"
	start_banner = "CLIMB THE PEAK!"
	qualify_limit = 9
	finish_z = -204.0
	_waypoints = [
		Vector3(0, 2.0, -28.0), Vector3(0, 6.0, -64.0), Vector3(0, 9.0, -98.0),
		Vector3(0, 13.0, -136.0), Vector3(0, 18.0, -174.0), Vector3(0, 21.5, -204.0),
	]

func _build_course_geometry() -> void:
	var snow := Color(0.94, 0.98, 1.0)
	var glacier := Color(0.32, 0.82, 0.98)
	var royal := Color(0.22, 0.40, 0.92)
	var pink := Color(0.98, 0.22, 0.56)
	var gold := Color(1.0, 0.82, 0.12)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 9, -24), Vector3(24, 14, -80), Vector3(-24, 20, -138), Vector3(24, 24, -190)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -138.0, -196.0], 24.0)

	add_start_deck(snow, royal, 20.0, 12.0, -6.0)

	# Slope 1: Rising Snowy Bounce Slope (z = -12 .. -60, y = 0 -> 8)
	EnvironmentHelper.add_box_platform(self, Vector3(0, 4.0, -36.0), Vector3(17.0, 1.0, 48.0), glacier, Vector3(9.5, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(-8.3, 4.5, -36.0), 46.0, Vector3(9.5, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(8.3, 4.5, -36.0), 46.0, Vector3(9.5, 0, 0))
	add_child(Obstacles.BounceDrum.create(Vector3(-4.5, 2.5, -24.0), 1.5))
	add_child(Obstacles.BounceDrum.create(Vector3(4.5, 5.2, -42.0), 1.5))

	# Mid Mountain Lodge Checkpoint + Ice Fan Bridge (z = -64 .. -114, y = 8 -> 10)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 8.0, -68.0), Vector3(19.0, 1.1, 14.0), snow, royal, true)
	add_checkpoint(Vector3(0, 8.5, -68.0), 18.0, "BASE CAMP CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 8.2, -96.0), Vector3(18.0, 1.0, 40.0), royal, glacier, true)
	add_child(Obstacles.BigFan.create(Vector3(-4.5, 8.8, -86.0), 4.4, 2.7))
	add_child(Obstacles.BigFan.create(Vector3(4.5, 8.8, -102.0), 4.4, -2.7))
	add_child(Obstacles.PusherBlock.create(Vector3(-7.4, 9.6, -94.0), Vector3(4.0, 2.0, 2.5), Vector3(1, 0, 0), 4.8, 3.0, 0.0, snow))

	# Slope 2: Upper Avalanche Conveyor & Final Crown Climb (z = -120 .. -188, y = 8.8 -> 21.0)
	add_checkpoint(Vector3(0, 8.8, -118.0), 18.0, "SUMMIT TRAIL!")
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 14.8, -156.0), Vector3(16.0, 1.1, 66.0), 4.5, 1.0, Vector3(10.5, 0, 0), glacier))
	EnvironmentHelper.add_safety_fence(self, Vector3(-7.8, 15.3, -156.0), 64.0, Vector3(10.5, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(7.8, 15.3, -156.0), 64.0, Vector3(10.5, 0, 0))
	for ai in range(8):
		add_child(Obstacles.RollingBoulder.create(Vector3(-5.0 + (ai % 4) * 3.3, 22.5, -182.0 + (ai / 4) * 22.0), 1.35, snow if ai % 2 == 0 else pink))

	add_finish_deck(Vector3(0, 21.0, -204.0), snow, pink, gold, false)
