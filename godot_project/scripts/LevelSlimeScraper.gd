extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.CLIMB_SURVIVAL
	round_title = "SLIME SCRAPER TOWER — CLIMB RACE"
	start_banner = "OUTRUN THE NEON SLIME!"
	bot_count = 15
	slime_y_start = -1.5
	slime_rise_speed = 0.21
	slime_max_y = 20.5
	finish_z = -126.0
	_waypoints = [
		Vector3(0, 2.0, -18.0), Vector3(0, 5.0, -40.0), Vector3(0, 8.5, -62.0),
		Vector3(0, 12.0, -82.0), Vector3(0, 16.5, -104.0), Vector3(0, 20.5, -126.0),
	]

func _build_course_geometry() -> void:
	var dark := Color(0.16, 0.18, 0.38)
	var cyan := Color(0.06, 0.88, 1.0)
	var pink := Color(0.98, 0.18, 0.62)
	var purple := Color(0.54, 0.22, 0.96)
	var gold := Color(1.0, 0.84, 0.12)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-22, 10, -24), Vector3(22, 16, -68), Vector3(-22, 22, -112)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -64.0, -112.0], 24.0)

	add_start_deck(dark, cyan, 18.0, 12.0, -6.0)
	# Tier 1 Uphill Reverse Conveyor (y = 0 -> 4.5)
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 2.2, -22.0), Vector3(15.0, 1.0, 22.0), 4.4, 1.0, Vector3(12.0, 0, 0), pink))
	add_child(Obstacles.BounceDrum.create(Vector3(-5.2, 0.1, -11.5), 1.5))

	# Tier 2 Neon Pusher Plaza (y = 4.5 -> 8.5)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 4.2, -41.0), Vector3(18.0, 1.0, 18.0), dark, pink, true)
	add_child(Obstacles.PusherBlock.create(Vector3(-7.5, 5.6, -37.0), Vector3(3.8, 2.0, 2.5), Vector3(1, 0, 0), 4.6, 3.0, 0.0, cyan))
	add_child(Obstacles.PusherBlock.create(Vector3(7.5, 5.6, -44.5), Vector3(3.8, 2.0, 2.5), Vector3(-1, 0, 0), 4.6, 3.2, 1.7, pink))
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 6.6, -59.0), Vector3(14.5, 1.0, 20.0), 4.6, -1.0, Vector3(12.5, 0, 0), purple))

	# Tier 3 Laser Sweeper & Fan Deck (y = 8.8 -> 13.5)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 8.6, -75.0), Vector3(18.0, 1.0, 14.0), dark, cyan, true)
	add_child(Obstacles.SweeperArm.create(Vector3(0, 9.2, -75.0), 15.0, 1.0, pink, 1.75))
	add_child(Obstacles.ConveyorBelt.create(Vector3(0, 11.4, -92.0), Vector3(14.5, 1.0, 22.0), 4.8, 1.0, Vector3(13.0, 0, 0), pink))
	add_child(Obstacles.SwingHammer.create(Vector3(-3.5, 11.6, -90.0), 3.0, 0.0))
	add_child(Obstacles.SwingHammer.create(Vector3(3.5, 11.6, -96.0), 3.0, 2.2))

	# Tier 4 Low-Gravity Bounce & Twin Fan Summit Ramp (y = 14.2 -> 20.0)
	EnvironmentHelper.add_styled_deck(self, Vector3(0, 13.8, -108.0), Vector3(18.0, 1.0, 14.0), purple, gold, true)
	add_child(Obstacles.BigFan.create(Vector3(0, 14.4, -108.0), 5.6, 2.8))
	add_child(Obstacles.BounceDrum.create(Vector3(0, 14.4, -114.0), 1.9))

	add_finish_deck(Vector3(0, 19.6, -126.0), dark, cyan, gold, false)
