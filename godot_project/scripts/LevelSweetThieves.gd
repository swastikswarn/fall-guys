extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RACE
	round_title = "CANDY RUSH FACTORY — RACE"
	start_banner = "SUGAR RUSH!"
	qualify_limit = 10
	finish_z = -214.0
	_waypoints = [
		Vector3(0, 1.0, -26.0), Vector3(0, 1.0, -54.0), Vector3(0, 1.0, -88.0),
		Vector3(0, 1.0, -124.0), Vector3(0, 1.0, -164.0), Vector3(0, 1.5, -214.0),
	]

func _build_course_geometry() -> void:
	var pastel_pink := Color(1.0, 0.42, 0.72)
	var mint := Color(0.24, 0.90, 0.68)
	var lemon := Color(1.0, 0.88, 0.24)
	var cocoa := Color(0.46, 0.26, 0.16)
	var berry := Color(0.74, 0.22, 0.88)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-24, 8, -22), Vector3(24, 9, -76), Vector3(-24, 11, -138), Vector3(24, 10, -196)])
	EnvironmentHelper.spawn_stadium_decor(self, [-18.0, -76.0, -142.0, -198.0], 24.0)

	add_start_deck(pastel_pink, lemon, 20.0, 12.0, -6.0)

	# Zone 1 Mint-Cocoa Conveyor Assembly Lines
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -34.0), Vector3(20.0, 1.0, 44.0), cocoa, mint, true)
	add_child(Obstacles.ConveyorBelt.create(Vector3(-4.8, 0.15, -34.0), Vector3(7.0, 0.3, 40.0), 5.6, -1.0, Vector3.ZERO, mint))
	add_child(Obstacles.ConveyorBelt.create(Vector3(4.8, 0.15, -34.0), Vector3(7.0, 0.3, 40.0), 5.6, 1.0, Vector3.ZERO, pastel_pink))
	for dp in [Vector3(-4.8, 0, -24), Vector3(4.8, 0, -34), Vector3(0, 0, -44)]:
		EnvironmentHelper.add_donut_bumper(self, dp, lemon)

	# Zone 2 Frosting Door Walls + Lollipop Spinners (z = -58 .. -108)
	add_checkpoint(Vector3(0, 0, -58.0), 19.0, "BAKERY CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -84.0), Vector3(20.0, 1.0, 50.0), mint, pastel_pink, true)
	add_door_wall(-72.0, 0.0, 5, 2, pastel_pink, cocoa)
	add_child(Obstacles.SpinTurntable.create(Vector3(-4.5, 0.1, -86.0), 4.6, lemon, 2.1))
	add_child(Obstacles.SpinTurntable.create(Vector3(4.5, 0.1, -86.0), 4.6, berry, -2.1))
	add_door_wall(-100.0, 0.0, 4, 2, lemon, cocoa)

	# Zone 3 Rolling Gumball Boulders + Trampoline Leap (z = -112 .. -164)
	add_checkpoint(Vector3(0, 0, -112.0), 19.0, "GUMBALL CHECKPOINT!")
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -142.0), Vector3(19.0, 1.0, 52.0), lemon, berry, true)
	EnvironmentHelper.add_safety_fence(self, Vector3(-9.2, 0, -142.0), 50.0)
	EnvironmentHelper.add_safety_fence(self, Vector3(9.2, 0, -142.0), 50.0)
	for gi in range(6):
		add_child(Obstacles.RollingBoulder.create(Vector3(-5.6 + (gi % 3) * 5.6, 3.0, -158.0 + (gi / 3) * 20.0), 1.4, pastel_pink if gi % 2 == 0 else mint))
	add_child(Obstacles.BounceDrum.create(Vector3(-4.5, 0, -162.0), 1.6))
	add_child(Obstacles.BounceDrum.create(Vector3(4.5, 0, -162.0), 1.6))

	# Zone 4 Sugar Sprinkles Pusher Deck to Finish
	EnvironmentHelper.add_styled_deck(self, Vector3(0, -0.5, -186.0), Vector3(18.0, 1.0, 34.0), berry, lemon, true)
	add_child(Obstacles.PusherBlock.create(Vector3(-7.4, 1.1, -178.0), Vector3(4.0, 2.0, 2.5), Vector3(1, 0, 0), 4.8, 3.0, 0.0, pastel_pink))
	add_child(Obstacles.PusherBlock.create(Vector3(7.4, 1.1, -190.0), Vector3(4.0, 2.0, 2.5), Vector3(-1, 0, 0), 4.8, 3.2, 1.5, mint))

	add_finish_deck(Vector3(0, 0.0, -214.0), pastel_pink, lemon, lemon, false)
