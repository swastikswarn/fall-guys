extends Node

signal controller_status_changed(connected: bool, joy_name: String)

var has_seen_controls_once: bool = false
var selected_character_index: int = 0
var selected_level_index: int = 0
var crowns_won: int = 0
var kudos_earned: int = 1000
var show_bucks: int = 0
var season_level: int = 1
var season_xp: int = 120
var season_xp_max: int = 500
var rounds_played: int = 0
var rounds_qualified: int = 0
var pending_level_index: int = 0

var characters: Array[Dictionary] = [
	{"id": "classic", "name": "Classic Pink", "tagline": "Original Jellybean", "path": "res://assets/models/characters/bean_character.glb", "accent": Color(0.98, 0.22, 0.56)},
	{"id": "astronaut", "name": "Astro Bean", "tagline": "Zero-G Explorer", "path": "res://assets/models/characters/bean_astronaut.glb", "accent": Color(0.08, 0.78, 0.96)},
	{"id": "dino", "name": "Dino Bean", "tagline": "Prehistoric Dash", "path": "res://assets/models/characters/bean_dino.glb", "accent": Color(0.16, 0.82, 0.46)},
	{"id": "knight", "name": "Knight Bean", "tagline": "Crown Defender", "path": "res://assets/models/characters/bean_knight.glb", "accent": Color(0.24, 0.46, 0.96)},
	{"id": "pineapple", "name": "Sunny Pine", "tagline": "Cool Shades", "path": "res://assets/models/characters/bean_pineapple.glb", "accent": Color(1.0, 0.74, 0.08)},
	{"id": "kitty", "name": "Kitty Bean", "tagline": "Purr-fect Bounce", "path": "res://assets/models/characters/bean_kitty.glb", "accent": Color(1.0, 0.44, 0.78)},
	{"id": "ninja", "name": "Ninja Bean", "tagline": "Shadow Diver", "path": "res://assets/models/characters/bean_ninja.glb", "accent": Color(0.32, 0.28, 0.78)},
]

var levels: Array[Dictionary] = [
	{
		"id": "race_blunder",
		"name": "Blunder Dash",
		"mode": "RACE",
		"rule": "RACE TO THE FINISH!",
		"difficulty": "HARD",
		"subtitle": "220m 7-Zone Gauntlet: Conveyors, 6-Door Wall, Spinning Discs, Fan Bridges & Hammers!",
		"tip": "TIP: Only 8 of 24 qualify! Use [X / Shift] to Dive past hammers and across gaps!",
		"scene": "res://scenes/LevelRace.tscn",
		"color": Color(0.06, 0.76, 0.94),
	},
	{
		"id": "logic_tiptoe",
		"name": "Tip Toe Mystery",
		"mode": "LOGIC RACE",
		"rule": "FIND THE HIDDEN PATH!",
		"difficulty": "HARD",
		"subtitle": "Step carefully across 72 tiles—fake tiles shatter into the slime!",
		"tip": "TIP: Watch which tiles wobble and follow cautious rivals across the real path!",
		"scene": "res://scenes/LevelTipToe.tscn",
		"color": Color(0.96, 0.46, 0.14),
	},
	{
		"id": "climb_slime",
		"name": "Slime Ascent",
		"mode": "CLIMB RACE",
		"rule": "OUTRUN THE RISING SLIME!",
		"difficulty": "HARD",
		"subtitle": "Climb 4 vertical tiers past pusher walls, boulders & balance beams before slime rises!",
		"tip": "TIP: One fall into the rising pink slime eliminates you instantly!",
		"scene": "res://scenes/LevelSlimeClimb.tscn",
		"color": Color(0.54, 0.24, 0.94),
	},
	{
		"id": "surv_blockparty",
		"name": "Block Party Dash",
		"mode": "SURVIVAL",
		"rule": "DODGE THE MOVING WALLS!",
		"difficulty": "HARD",
		"subtitle": "Weave through gaps and leap over hurdles as giant foam walls sweep the deck!",
		"tip": "TIP: Stay near the front half of the platform so walls don't trap you!",
		"scene": "res://scenes/LevelBlockParty.tscn",
		"color": Color(0.16, 0.80, 0.52),
	},
	{
		"id": "surv_rollout",
		"name": "Roll Out Mania",
		"mode": "SURVIVAL",
		"rule": "STAY ON THE ROLLERS!",
		"difficulty": "EXPERT",
		"subtitle": "Balance across 4 counter-rotating giant drums with holes and bumper walls!",
		"tip": "TIP: Hop between neighboring rollers whenever an open gap rotates toward you!",
		"scene": "res://scenes/LevelRollOut.tscn",
		"color": Color(0.24, 0.48, 0.96),
	},
	{
		"id": "race_fruitchute",
		"name": "Fruit Chute Sprint",
		"mode": "RACE",
		"rule": "CLIMB AGAINST THE BELT!",
		"difficulty": "HARD",
		"subtitle": "Sprint up a reverse conveyor highway while giant boulders rain down!",
		"tip": "TIP: Stick near the bumper shields and Dive forward when climbing steep sections!",
		"scene": "res://scenes/LevelFruitChute.tscn",
		"color": Color(0.98, 0.22, 0.56),
	},
	{
		"id": "survival_ring",
		"name": "Slime Sweeper XL",
		"mode": "SURVIVAL",
		"rule": "JUMP THE SWEEPER!",
		"difficulty": "HARD",
		"subtitle": "Giant stadium ring with 3 accelerating sweeper beams & dropping floor wedges!",
		"tip": "TIP: Watch the fast pink cross-bars and time your jumps cleanly!",
		"scene": "res://scenes/LevelSurvival.tscn",
		"color": Color(0.90, 0.18, 0.58),
	},
	{
		"id": "logic_memory",
		"name": "Fruit Memory Match",
		"mode": "LOGIC",
		"rule": "MATCH THE FRUIT!",
		"difficulty": "MEDIUM",
		"subtitle": "Memorize 16 fruit tiles, then sprint to the matching fruit before wrong tiles drop!",
		"tip": "TIP: Watch the giant Jumbotron screen and memorize nearby safe tiles!",
		"scene": "res://scenes/LevelMemoryLogic.tscn",
		"color": Color(0.18, 0.84, 0.46),
	},
	{
		"id": "team_soccer",
		"name": "Fall Ball Cup",
		"mode": "TEAM",
		"rule": "SCORE MORE GOALS!",
		"difficulty": "FUN-HARD",
		"subtitle": "5v5 Pink vs. Cyan Team Soccer with 2 Giant Balls and Midfield Spinners!",
		"tip": "TIP: Press [X / Shift] to Dive-Shot or [B / F] near a ball for a Mega Kick!",
		"scene": "res://scenes/LevelTeamSoccer.tscn",
		"color": Color(0.98, 0.22, 0.56),
	},
	{
		"id": "race_skyline",
		"name": "Skyline Gauntlet",
		"mode": "RACE",
		"rule": "SURVIVE THE SLIME VALLEY!",
		"difficulty": "HARD",
		"subtitle": "Slime Slide with Donut Bumpers, Wrecking Balls, Whirlygig Fans & Spiked Rollers!",
		"tip": "TIP: Weave past the stacked donut bumpers and watch the swinging wrecking balls!",
		"scene": "res://scenes/LevelSkyline.tscn",
		"color": Color(0.98, 0.34, 0.72),
	},
	{
		"id": "race_hoverway",
		"name": "Starlight Hoverway",
		"mode": "RACE",
		"rule": "RIDE THE HOVERBOARDS!",
		"difficulty": "HARD",
		"subtitle": "Neon twilight skyway with cruising hoverboard ferries and laser sweepers!",
		"tip": "TIP: Stay on the hoverboard ferries and jump cleanly over the neon laser bars!",
		"scene": "res://scenes/LevelHoverway.tscn",
		"color": Color(0.24, 0.34, 0.96),
	},
	{
		"id": "race_treetop",
		"name": "Treetop Temple",
		"mode": "RACE",
		"rule": "BOUNCE ACROSS THE CANOPY!",
		"difficulty": "MEDIUM-HARD",
		"subtitle": "Bounce across giant lily pad trampolines and dodge boulders on split log bridges!",
		"tip": "TIP: Aim for the pink bounce centers on each lily pad!",
		"scene": "res://scenes/LevelTreetop.tscn",
		"color": Color(0.16, 0.84, 0.52),
	},
	{
		"id": "final_blast",
		"name": "Royal Blast Finale",
		"mode": "FINAL",
		"rule": "DODGE BLAST BOMBS!",
		"difficulty": "EXPERT",
		"subtitle": "3-Ring Coliseum where exploding proximity bombs and dropping wedges eliminate rivals!",
		"tip": "TIP: Stay near the center golden disc as outer wedges drop into the slime!",
		"scene": "res://scenes/LevelBlastFinale.tscn",
		"color": Color(1.0, 0.38, 0.14),
	},
	{
		"id": "final_hex",
		"name": "Hex-A-Crown XL",
		"mode": "FINAL",
		"rule": "LAST BEAN STANDING WINS!",
		"difficulty": "EXPERT",
		"subtitle": "6 Rainbow Tiers of fast-crumbling 0.42s tiles vs. 17 agile rival beans!",
		"tip": "TIP: Hop slowly tile-by-tile to preserve your floor instead of sprinting!",
		"scene": "res://scenes/LevelHex.tscn",
		"color": Color(1.0, 0.68, 0.10),
	},
	{
		"id": "race_pendulum",
		"name": "Pendulum Peak",
		"mode": "RACE",
		"rule": "BALANCE & DODGE!",
		"difficulty": "HARD",
		"subtitle": "165m Ridge of Giant Tilting See-Saws, Swinging Blades, Slimy Chutes & Royal Hammers!",
		"tip": "TIP: Stay near the pivot center of tilting see-saws before leaping across!",
		"scene": "res://scenes/LevelPendulumPeak.tscn",
		"color": Color(0.96, 0.28, 0.44),
	},
	{
		"id": "race_doordash",
		"name": "Door Dash Carnival",
		"mode": "RACE",
		"rule": "SMASH THE REAL DOORS!",
		"difficulty": "FUN-HARD",
		"subtitle": "180m Marathon with 7 Breakable Door Walls, Pinball Bumpers & Trampoline Hurdles!",
		"tip": "TIP: Dive through questionable doors or follow the front-runners through gaps!",
		"scene": "res://scenes/LevelDoorDash.tscn",
		"color": Color(1.0, 0.52, 0.08),
	},
	{
		"id": "final_pipedream",
		"name": "Neon Pipe Dream",
		"mode": "FINAL",
		"rule": "GRAB THE GOLDEN CROWN!",
		"difficulty": "EXPERT",
		"subtitle": "155m Neon Crown Ascent: Laser Ferries, Boost Pads, Conveyors & Rotating Crown Pedestal!",
		"tip": "TIP: First Bean to leap and touch the floating Golden Crown wins the Show!",
		"scene": "res://scenes/LevelPipeDream.tscn",
		"color": Color(0.24, 0.88, 0.96),
	},
	{
		"id": "race_knightfever",
		"name": "Knight Fever XL",
		"mode": "RACE",
		"rule": "CHARGE THE CASTLE!",
		"difficulty": "HARD",
		"subtitle": "215m Medieval Drawbridge Gauntlet with Sweeper Blades, Quad See-Saws & Slime Slides!",
		"tip": "TIP: Stay center on drawbridge see-saws and weave past the swinging hammers!",
		"scene": "res://scenes/LevelKnightFever.tscn",
		"color": Color(0.98, 0.20, 0.56),
	},
	{
		"id": "race_lilyleapers",
		"name": "Lily Leapers Marathon",
		"mode": "RACE",
		"rule": "BOUNCE ACROSS THE CANOPY!",
		"difficulty": "FUN-HARD",
		"subtitle": "195m Jungle Bounce Marathon across 14 Giant Lily Trampolines & Balance Logs!",
		"tip": "TIP: Chain bounces smoothly from lily pad to lily pad to fly past rivals!",
		"scene": "res://scenes/LevelLilyLeapers.tscn",
		"color": Color(0.14, 0.82, 0.50),
	},
	{
		"id": "race_bigfans",
		"name": "Whirlygig Skyway",
		"mode": "RACE",
		"rule": "RIDE THE TURBINES!",
		"difficulty": "HARD",
		"subtitle": "210m Sky Archipelago of Giant Spinning Fans, Propellers & Dual Blade Bridges!",
		"tip": "TIP: Jump slightly early against rotating fan blades to avoid getting knocked!",
		"scene": "res://scenes/LevelBigFans.tscn",
		"color": Color(0.08, 0.80, 0.96),
	},
	{
		"id": "climb_slimescraper",
		"name": "Slime Scraper Tower",
		"mode": "CLIMB RACE",
		"rule": "OUTRUN THE NEON SLIME!",
		"difficulty": "EXPERT",
		"subtitle": "Ascend 6 Vertical Neon Tiers past Pusher Walls, Conveyors & Laser Sweepers!",
		"tip": "TIP: Don't hesitate—the neon pink slime rises steadily beneath the tower!",
		"scene": "res://scenes/LevelSlimeScraper.tscn",
		"color": Color(0.54, 0.22, 0.96),
	},
	{
		"id": "race_wallguys",
		"name": "Block Climb Courtyard",
		"mode": "RACE",
		"rule": "SCALE THE FORTRESS WALLS!",
		"difficulty": "MEDIUM-HARD",
		"subtitle": "190m 4-Tier Fortress Climb with Stepped Blocks, Bounce Boosters & Wall Sweepers!",
		"tip": "TIP: Use the center bounce drums or stepped blocks to vault every castle wall!",
		"scene": "res://scenes/LevelWallGuys.tscn",
		"color": Color(1.0, 0.48, 0.12),
	},
	{
		"id": "race_hitparade",
		"name": "Hit Parade Festival",
		"mode": "RACE",
		"rule": "PARADE TO THE FINISH!",
		"difficulty": "FUN-HARD",
		"subtitle": "220m Festival Course with Door Walls, Triple Balance Beams & Slime Pusher Bridges!",
		"tip": "TIP: Take the outer balance beams if the middle beam is crowded with rivals!",
		"scene": "res://scenes/LevelHitParade.tscn",
		"color": Color(0.98, 0.22, 0.56),
	},
	{
		"id": "race_cosmic",
		"name": "Cosmic Asteroid Highway",
		"mode": "RACE",
		"rule": "DODGE SPACE BOULDERS!",
		"difficulty": "HARD",
		"subtitle": "205m Outer-Space Route with 3 Hover Ferries, Asteroid Ramps & Dual Star Fans!",
		"tip": "TIP: Ride the hoverboard ferries patiently before sprinting up the asteroid chute!",
		"scene": "res://scenes/LevelCosmicHighway.tscn",
		"color": Color(0.24, 0.34, 0.96),
	},
	{
		"id": "race_candyrush",
		"name": "Candy Rush Factory",
		"mode": "RACE",
		"rule": "DASH THE CANDY LINE!",
		"difficulty": "FUN-HARD",
		"subtitle": "215m Pastel Factory featuring Mint Conveyors, Frosting Doors & Gumball Boulders!",
		"tip": "TIP: Stick to the fast green conveyors and jump over rolling gumballs!",
		"scene": "res://scenes/LevelSweetThieves.tscn",
		"color": Color(1.0, 0.42, 0.72),
	},
	{
		"id": "race_tundra",
		"name": "Tundra Yeti Sprint",
		"mode": "RACE",
		"rule": "SURVIVE THE ICE RIDGE!",
		"difficulty": "HARD",
		"subtitle": "225m Glacier Sprint with Speed Conveyors, Ice See-Saws, Yeti Pushers & Snowballs!",
		"tip": "TIP: Time your sprint past the yeti puncher blocks on the center ice sheet!",
		"scene": "res://scenes/LevelTundraRun.tscn",
		"color": Color(0.32, 0.84, 0.98),
	},
	{
		"id": "race_speedcircuit",
		"name": "Turbo Conveyor Circuit",
		"mode": "RACE",
		"rule": "FULL THROTTLE SPRINT!",
		"difficulty": "MEDIUM-HARD",
		"subtitle": "230m Multi-Lap Conveyor Speedway with Split Boost Lanes, Sweepers & Door Chicanes!",
		"tip": "TIP: Hit the bright green speed belts and Dive across obstacle gaps!",
		"scene": "res://scenes/LevelSpeedCircuit.tscn",
		"color": Color(0.24, 0.90, 0.42),
	},
	{
		"id": "race_rollcall",
		"name": "Barrel Roll Bridge",
		"mode": "RACE",
		"rule": "KEEP BALANCING!",
		"difficulty": "HARD",
		"subtitle": "190m Suspended Bridge of 7 Rotating Roller Drums, Turntables & Final Hammer Sprint!",
		"tip": "TIP: Counter-steer gently sideways while crossing each rotating drum barrel!",
		"scene": "res://scenes/LevelRollCall.tscn",
		"color": Color(0.18, 0.78, 0.92),
	},
	{
		"id": "race_freezypeak",
		"name": "Blizzard Summit Ascent",
		"mode": "RACE",
		"rule": "CONQUER THE SUMMIT!",
		"difficulty": "HARD",
		"subtitle": "205m Snowy Mountain Climb with Spring Slopes, Blizzard Fans & Avalanche Conveyors!",
		"tip": "TIP: Bounce off the spring drums early to bypass steep icy slopes!",
		"scene": "res://scenes/LevelFreezyPeak.tscn",
		"color": Color(0.36, 0.76, 1.0),
	},
	{
		"id": "surv_rhino",
		"name": "Rhino Rampage Ring",
		"mode": "SURVIVAL",
		"rule": "SURVIVE 45 SECONDS!",
		"difficulty": "EXPERT",
		"subtitle": "Jungle Coliseum vs. Twin Accelerating Sweepers, 4 Hammers & 4 Giant Circling Boulders!",
		"tip": "TIP: Keep moving around the middle ring and watch both sweepers and boulders!",
		"scene": "res://scenes/LevelStompinGround.tscn",
		"color": Color(0.18, 0.78, 0.44),
	},
	{
		"id": "final_jumpshowdown",
		"name": "Jump Blowdown Finale",
		"mode": "FINAL",
		"rule": "LAST BEAN STANDING!",
		"difficulty": "EXPERT",
		"subtitle": "Dropping Pie-Wedge Finale with Dual Accelerating Jump Bars & Central Big Fan!",
		"tip": "TIP: Jump smoothly over the fast pink bar and stay on stable wedges!",
		"scene": "res://scenes/LevelJumpShowdown.tscn",
		"color": Color(0.98, 0.20, 0.56),
	},
	{
		"id": "final_fallmountain",
		"name": "Fall Mountain Crown",
		"mode": "FINAL",
		"rule": "GRAB THE GOLDEN CROWN!",
		"difficulty": "EXPERT",
		"subtitle": "205m Iconic Mountain Ascent: Doors, Bumpers, Hammers, Boulders & Summit Crown!",
		"tip": "TIP: First Bean to launch off the summit bounce pad and grab the Crown wins!",
		"scene": "res://scenes/LevelFallMountain.tscn",
		"color": Color(1.0, 0.78, 0.10),
	},
]


func _ready() -> void:
	_setup_input_map()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	var pads := Input.get_connected_joypads()
	if pads.size() > 0:
		controller_status_changed.emit(true, Input.get_joy_name(pads[0]))
	else:
		controller_status_changed.emit(false, "")


func get_controller_label() -> String:
	var pads := Input.get_connected_joypads()
	if pads.size() > 0:
		return "PAD: " + Input.get_joy_name(pads[0]).left(18)
	return "CONTROLLER / KEYBOARD"


func get_selected_character() -> Dictionary:
	return characters[clampi(selected_character_index, 0, characters.size() - 1)]


func get_selected_level() -> Dictionary:
	return levels[clampi(selected_level_index, 0, levels.size() - 1)]


func launch_level_with_loading(level_idx: int) -> void:
	selected_level_index = clampi(level_idx, 0, levels.size() - 1)
	pending_level_index = selected_level_index
	get_tree().change_scene_to_file("res://scenes/LoadingScreen.tscn")


func record_round_result(qualified: bool, won_crown: bool, kudos: int, xp: int) -> void:
	rounds_played += 1
	if qualified:
		rounds_qualified += 1
	if won_crown:
		crowns_won += 1
	kudos_earned += kudos
	season_xp += xp
	while season_xp >= season_xp_max:
		season_xp -= season_xp_max
		season_level += 1


func _setup_input_map() -> void:
	_ensure_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]])
	_ensure_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]])
	_ensure_action("move_forward", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]])
	_ensure_action("move_backward", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]])

	_ensure_action("cam_left", [KEY_Q], [], [[JOY_AXIS_RIGHT_X, -1.0]])
	_ensure_action("cam_right", [KEY_E], [], [[JOY_AXIS_RIGHT_X, 1.0]])
	_ensure_action("cam_up", [], [], [[JOY_AXIS_RIGHT_Y, -1.0]])
	_ensure_action("cam_down", [], [], [[JOY_AXIS_RIGHT_Y, 1.0]])

	_ensure_action("jump", [KEY_SPACE], [JOY_BUTTON_A], [])
	_ensure_action("dive", [KEY_SHIFT], [JOY_BUTTON_X], [])
	_ensure_action("grab", [KEY_F], [JOY_BUTTON_B], [])
	_ensure_action("pause_game", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START, JOY_BUTTON_BACK], [])
	_ensure_action("tab_prev", [KEY_1], [JOY_BUTTON_LEFT_SHOULDER], [])
	_ensure_action("tab_next", [KEY_2], [JOY_BUTTON_RIGHT_SHOULDER], [])

	_add_joy_button_to_action("ui_accept", JOY_BUTTON_A)
	_add_key_to_action("ui_accept", KEY_SPACE)
	_add_joy_button_to_action("ui_cancel", JOY_BUTTON_B)
	_add_joy_axis_to_action("ui_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis_to_action("ui_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis_to_action("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis_to_action("ui_down", JOY_AXIS_LEFT_Y, 1.0)


func _ensure_action(action_name: String, keys: Array, joy_buttons: Array, joy_axes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.22)
	for k in keys:
		_add_key_to_action(action_name, k)
	for b in joy_buttons:
		_add_joy_button_to_action(action_name, b)
	for ax in joy_axes:
		_add_joy_axis_to_action(action_name, ax[0], ax[1])


func _add_key_to_action(action_name: String, keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	if not InputMap.action_has_event(action_name, ev):
		InputMap.action_add_event(action_name, ev)


func _add_joy_button_to_action(action_name: String, btn: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = btn
	if not InputMap.action_has_event(action_name, ev):
		InputMap.action_add_event(action_name, ev)


func _add_joy_axis_to_action(action_name: String, axis: int, axis_val: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = axis_val
	if not InputMap.action_has_event(action_name, ev):
		InputMap.action_add_event(action_name, ev)
