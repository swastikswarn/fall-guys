extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "BLOCK CLIMB COURTYARD — RACE"
	start_banner = "CLIMB THE WALLS!"
	qualify_limit = 9
	finish_z = -188.0
	_waypoints = [
		Vector3(0, 2.5, -28.0), Vector3(0, 5.0, -56.0), Vector3(0, 7.5, -88.0),
		Vector3(0, 10.0, -122.0), Vector3(0, 12.5, -158.0), Vector3(0, 13.2, -188.0),
	]

func _build_course_geometry() -> void:
	var stone := Color(0.56, 0.60, 0.72)
	var pink := Color(0.98, 0.22, 0.56)
	var gold := Color(1.0, 0.80, 0.12)
	var cyan := Color(0.08, 0.78, 0.96)
	var orange := Color(1.0, 0.48, 0.12)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-22, 8, -24), Vector3(22, 11, -76), Vector3(-22, 14, -130), Vector3(22, 16, -176)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -70.0, -126.0, -178.0], 24.0)

	add_start_deck(stone, gold, 20.0, 12.0, -6.0)

	# 4 Rising Fortress Courtyards separated by Stepped Climb Blocks + Bounce Pads!
	var tiers := [
		[-22.0, 0.0, 2.4, pink],
		[-52.0, 2.4, 5.2, cyan],
		[-88.0, 5.2, 8.0, orange],
		[-126.0, 8.0, 11.2, pink],
	]
	for ti in range(tiers.size()):
		var tz: float = tiers[ti][0]
		var y_lo: float = tiers[ti][1]
		var y_hi: float = tiers[ti][2]
		var tcol: Color = tiers[ti][3]
		EnvironmentHelper.add_styled_deck(self, Vector3(0, y_lo - 0.5, tz), Vector3(19.0, 1.0, 22.0), stone, tcol, true)
		# Stepped climbing blocks & wall at the far end of each courtyard
		EnvironmentHelper.add_box_platform(self, Vector3(-5.0, y_lo + 0.9, tz - 8.0), Vector3(4.5, 1.8, 3.6), gold)
		EnvironmentHelper.add_box_platform(self, Vector3(5.0, y_lo + 0.9, tz - 8.0), Vector3(4.5, 1.8, 3.6), tcol)
		EnvironmentHelper.add_box_platform(self, Vector3(0.0, y_lo + 1.4, tz - 10.5), Vector3(19.0, y_hi - y_lo + 1.2, 3.5), stone)
		add_child(Obstacles.BounceDrum.create(Vector3(0.0, y_lo + 0.1, tz - 6.5), 1.65))
		add_child(Obstacles.PusherBlock.create(Vector3(-7.0 if ti % 2 == 0 else 7.0, y_lo + 1.2, tz + 1.0), Vector3(3.8, 2.0, 2.4), Vector3(1 if ti % 2 == 0 else -1, 0, 0), 4.6, 2.9, 0.0, tcol))
		if ti == 1:
			add_checkpoint(Vector3(0, y_hi, tz - 14.0), 18.0, "KEEP CHECKPOINT!")

	# Upper Battlement Sweepers & Final Bridge (z = -140 .. -176, y = 11.2 -> 12.8)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 10.8, -158.0), Vector3(18.0, 1.0, 34.0), cyan, gold, true)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 11.4, -150.0), 15.0, 1.0, pink, 1.75))
	add_child(Obstacles.SweeperArm.create(Vector3(0, 11.4, -166.0), 15.0, 1.0, orange, -1.85))
	add_finish_deck(Vector3(0, 12.2, -188.0), stone, gold, gold, false)
