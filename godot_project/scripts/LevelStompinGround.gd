extends CourseLevelBase

func _setup_course_params() -> void:
	level_mode = Mode.RING_SURVIVAL
	round_title = "RHINO RAMPAGE RING — SURVIVAL"
	start_banner = "DODGE THE CHAOS (45s)!"
	bot_count = 17
	survival_duration = 45.0
	slime_y_start = -3.8
	ring_sweeper_accel = true

func _build_course_geometry() -> void:
	var jungle := Color(0.18, 0.78, 0.44)
	var wood := Color(0.72, 0.40, 0.16)
	var pink := Color(0.98, 0.20, 0.56)
	var gold := Color(1.0, 0.82, 0.10)
	var purple := Color(0.50, 0.22, 0.94)

	EnvironmentHelper.spawn_clouds(self, [Vector3(-22, 8, -18), Vector3(22, 9, -20), Vector3(-20, 10, 22), Vector3(22, 8, 22)])
	EnvironmentHelper.spawn_stadium_decor(self, [-24.0, 24.0], 26.0)

	# Giant Hex/Circular Survival Ring Stadium (R = 16m!)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.6, 0), 16.5, 1.2, jungle, 42)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.5, 0), 13.0, 1.25, wood, 42)
	EnvironmentHelper.add_cylinder_platform(self, Vector3(0, -0.45, 0), 5.0, 1.3, purple, 32)

	# 4 Outer Donut Bumpers + 3 Bounce Drums
	for i in range(4):
		var a := float(i) * PI * 0.5 + 0.4
		EnvironmentHelper.add_donut_bumper(self, Vector3(cos(a) * 10.5, 0.1, sin(a) * 10.5), pink if i % 2 == 0 else gold)
	for i in range(3):
		var a := float(i) * (TAU / 3.0)
		add_child(Obstacles.BounceDrum.create(Vector3(cos(a) * 6.5, 0.15, sin(a) * 6.5), 1.45))

	# Twin Counter-Rotating Low & High Sweeper Beams
	var sw1 := Obstacles.SweeperArm.create(Vector3(0, 0.2, 0), 29.0, 0.95, pink, 1.35)
	add_child(sw1)
	_moving_sweepers.append(sw1)
	var sw2 := Obstacles.SweeperArm.create(Vector3(0, 0.2, 0), 27.0, 1.15, gold, -1.15)
	add_child(sw2)
	_moving_sweepers.append(sw2)

	# 4 Swinging Yeetus Hammers around the Mid Ring
	for i in range(4):
		var a := float(i) * PI * 0.5
		add_child(Obstacles.SwingHammer.create(Vector3(cos(a) * 9.0, 0.1, sin(a) * 9.0), 2.8, float(i) * 1.4))

	# 4 Giant Circling "Rhino" Boulders spawned on the deck!
	for bi in range(4):
		var a := float(bi) * PI * 0.5
		add_child(Obstacles.RollingBoulder.create(Vector3(cos(a) * 11.5, 2.5, sin(a) * 11.5), 1.45, pink if bi % 2 == 0 else gold))
