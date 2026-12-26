extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "COSMIC ASTEROID HIGHWAY — RACE"
	start_banner = "BLAST OFF!"
	qualify_limit = 9
	finish_z = -204.0
	_waypoints = [
		Vector3(0, 1.2, -24.0), Vector3(0, 1.2, -52.0), Vector3(0, 1.2, -78.0),
		Vector3(0, 3.0, -112.0), Vector3(0, 5.0, -144.0), Vector3(0, 5.5, -176.0),
		Vector3(0, 5.8, -204.0),
	]

func _build_course_geometry() -> void:
	var dark := Color(0.14, 0.16, 0.36)
	var neon_cyan := Color(0.06, 0.88, 1.0)
	var neon_pink := Color(0.98, 0.18, 0.64)
	var gold := Color(1.0, 0.84, 0.12)
	var purple := Color(0.50, 0.20, 0.94)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -20), Vector3(24, 10, -76), Vector3(-24, 12, -134), Vector3(24, 12, -188)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -138.0, -194.0], 24.0)

	add_start_deck(dark, neon_cyan, 19.0, 12.0, -6.0)

	# 3 Starlight Hover Ferries + Laser Sweepers
	for rx in [-3.8, 3.8]:
		EnvironmentHelper.add_box_platform(self, Vector3(rx, -0.9, -46.0), Vector3(0.45, 0.45, 70.0), neon_cyan)
	add_hover_ferry(Vector3(0, 0, -18.0), -14.5, -29.0, 4.0, dark, neon_pink)
	add_hover_ferry(Vector3(0, 0, -40.0), -34.0, -51.0, 4.4, dark, purple)
	add_hover_ferry(Vector3(0, 0, -62.0), -56.0, -71.0, 4.8, dark, neon_cyan)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0, -24.0), 15.0, 1.0, neon_pink, 1.7))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0, -46.0), 15.0, 1.0, neon_cyan, -1.7))

	# Mid Space Station + Checkpoint (z = -78)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -78.0), Vector3(19.0, 1.0, 12.0), purple, neon_cyan, true)
	add_checkpoint(Vector3(0, 0, -78.0), 18.0, "ORBIT CHECKPOINT!")

	# Asteroid Storm Uphill Conveyor (z = -84 .. -138, y = 0 -> 5.2)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 2.5, -112.0), Vector3(16.0, 1.0, 56.0), 4.8, -1.0, Vector3(6.0, 0, 0), dark))
	EnvironmentHelper.add_safety_fence(self, Vector3(-7.8, 3.0, -112.0), 54.0, Vector3(6.0, 0, 0))
	EnvironmentHelper.add_safety_fence(self, Vector3(7.8, 3.0, -112.0), 54.0, Vector3(6.0, 0, 0))
	for ai in range(10):
		add_child(Obstacles.RollingBoulder.create(Vector3(-5.5 + (ai % 4) * 3.6, 8.8, -132.0 + (ai / 4) * 16.0), 1.35, neon_pink if ai % 2 == 0 else gold))

	# Twin Star Gate Fans + Hover Bridge to Finish (z = -144 .. -204)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 5.0, -146.0), Vector3(19.0, 1.0, 14.0), dark, neon_pink, true)
	add_checkpoint(Vector3(0, 5.5, -146.0), 18.0, "PORTAL CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 5.0, -174.0), Vector3(18.0, 1.0, 38.0), dark, neon_cyan, true)
	add_child(Obstacles.BigFan.create(Vector3(-4.5, 5.6, -166.0), 4.5, 2.8))
	add_child(Obstacles.BigFan.create(Vector3(4.5, 5.6, -166.0), 4.5, -2.8))
	add_child(Obstacles.BigFan.create(Vector3(0.0, 5.6, -182.0), 5.6, 3.0))

	add_finish_deck(Vector3(0, 5.4, -204.0), dark, neon_cyan, gold, false)
