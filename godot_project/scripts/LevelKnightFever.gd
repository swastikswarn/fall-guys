extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "KNIGHT FEVER XL — RACE"
	start_banner = "CHARGE THE CASTLE!"
	qualify_limit = 9
	finish_z = -212.0
	_waypoints = [
		Vector3(0, 1.0, -24.0), Vector3(-4.5, 1.0, -48.0), Vector3(0, 1.0, -76.0),
		Vector3(0, 1.0, -104.0), Vector3(0, 1.0, -138.0), Vector3(-4.5, 1.0, -162.0),
		Vector3(0, 2.5, -190.0), Vector3(0, 4.2, -212.0),
	]

func _build_course_geometry() -> void:
	var stone := Color(0.42, 0.46, 0.60)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.80, 0.12)
	var cyan := Color(0.08, 0.78, 0.96)
	var purple := Color(0.50, 0.22, 0.92)
	var mint := Color(0.20, 0.88, 0.62)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -20), Vector3(24, 9, -70), Vector3(-24, 11, -130), Vector3(24, 10, -188)])
	EnvironmentHelper.spawn_stadium_decor(self, [-20.0, -72.0, -134.0, -194.0], 24.0)

	add_start_deck(stone, gold, 20.0, 14.0, -7.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -24.0), Vector3(17.0, 1.0, 20.0), purple, gold, true)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0.0, -20.0), 15.0, 1.1, pink, 1.85))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 0.0, -29.0), 15.0, 1.1, gold, -1.95))

	# Twin Moats of Tilting Drawbridge See-Saws
	add_seesaw_pair(Vector3(0, 0.0, -44.0), pink, gold, 13.0)
	add_seesaw_pair(Vector3(0, 0.0, -60.0), cyan, mint, 13.0)

	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.4, -76.0), Vector3(19.0, 1.0, 12.0), stone, cyan, true)
	add_checkpoint(Vector3(0, 0, -76.0), 18.0, "FORTRESS CHECKPOINT!")

	# Slime Slide Alley + Donut Shields + Twin Pendulum Blades
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -104.0), Vector3(18.0, 1.0, 42.0), pink, gold, false)
	EnvironmentHelper.add_safety_fence(self, Vector3(-8.8, 0, -104.0), 40.0)
	EnvironmentHelper.add_safety_fence(self, Vector3(8.8, 0, -104.0), 40.0)
	for dp in [Vector3(-4.5, 0, -90), Vector3(4.5, 0, -94), Vector3(0, 0, -102), Vector3(-5, 0, -110), Vector3(5, 0, -116)]:
		EnvironmentHelper.add_donut_bumper(self, dp, purple if int(absf(dp.z)) % 2 == 0 else cyan)
	add_child(Obstacles.SwingHammer.create(Vector3(-3.8, 0, -98.0), 3.1, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.8, 0, -112.0), 3.2, 2.5))

	add_checkpoint(Vector3(0, 0, -128.0), 18.0, "BASTION CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -138.0), Vector3(18.0, 1.0, 20.0), mint, purple, true)
	add_door_wall(-141.0, 0.0, 5, 2, gold, purple)

	# Narrow Log Pendulum Bridges
	EnvironmentHelper.add_styled_deck(self, Vector3(-4.8, -0.4, -162.0), Vector3(6.2, 0.9, 24.0), Color(0.68, 0.38, 0.16), gold, false)
	EnvironmentHelper.add_styled_deck(self, Vector3(4.8, -0.4, -162.0), Vector3(6.2, 0.9, 24.0), Color(0.68, 0.38, 0.16), gold, false)
	add_child(Obstacles.SwingHammer.create(Vector3(-4.8, 0, -158.0), 3.0, 0.4))
	add_child(Obstacles.SwingHammer.create(Vector3(4.8, 0, -166.0), 3.0, 3.1))

	# Castle Drawbridge Conveyor Climb & Finish
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 1.6, -189.0), Vector3(15.5, 1.0, 26.0), 4.6, -1.0, Vector3(10.0, 0, 0), stone))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 1.8, -189.0), 14.0, 1.0, pink, 1.75))
	add_finish_deck(Vector3(0, 4.0, -212.0), stone, gold, gold, false)
