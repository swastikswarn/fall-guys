class_name BotBean
extends CharacterBody3D

signal fell_in_slime(bot: BotBean)

enum Mode { RACE, HEX, SURVIVAL, BLOCK_PARTY, ROLL_OUT, SOCCER }

@export var mode: Mode = Mode.RACE
@export var move_speed: float = 9.0
@export var jump_velocity: float = 10.6
@export var gravity: float = 26.0

var can_move: bool = false
var qualified: bool = false
var eliminated: bool = false
var spawn_point: Vector3 = Vector3.ZERO
var slime_limit_y: float = -3.2

var waypoints: Array[Vector3] = []
var current_wp: int = 0
var hex_tiles_ref: Array = []
var sweeper_center: Vector3 = Vector3.ZERO
var roll_drum_xs: Array[float] = [-15.9, -5.3, 5.3, 15.9]
var target_drum_idx: int = 1
var _drum_switch_timer: float = 2.5
var soccer_team: int = 0  # 0 = Pink (attacks +X), 1 = Cyan (attacks -X)
var soccer_balls: Array = []

var _visual_root: Node3D
var _model_holder: Node3D
var _animator: BeanAnimator = BeanAnimator.new()
var _stumble_timer: float = 0.0
var _jump_cd: float = 0.0
var _strafe_bias: float = 0.0
var _orbit_angle: float = 0.0
var _orbit_radius: float = 9.0


func _ready() -> void:
	add_to_group("beans")
	add_to_group("bots")
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	floor_snap_length = 0.25
	_strafe_bias = randf_range(-2.8, 2.8)
	_orbit_angle = randf_range(0.0, TAU)
	_orbit_radius = randf_range(6.5, 13.5)
	move_speed = randf_range(7.4, 9.5)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.55
	col.shape = cap
	col.position = Vector3(0, 0.78, 0)
	add_child(col)

	_visual_root = Node3D.new()
	add_child(_visual_root)
	_model_holder = Node3D.new()
	_visual_root.add_child(_model_holder)

	var chars := GameState.characters
	var pick: Dictionary = chars[randi() % chars.size()]
	var path: String = pick.get("path", "res://assets/models/characters/bean_character.glb")
	if ResourceLoader.exists(path):
		var inst: Node3D = load(path).instantiate()
		inst.rotation.y = PI
		_model_holder.add_child(inst)
		_animator.bind(inst)


func _physics_process(delta: float) -> void:
	if eliminated:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2

	if not can_move or qualified:
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
		move_and_slide()
		_animator.animate_locomotion(delta, 0.0, is_on_floor(), false, false, qualified)
		return

	_stumble_timer = maxf(0.0, _stumble_timer - delta)
	_jump_cd = maxf(0.0, _jump_cd - delta)

	var desired_dir := Vector3.ZERO
	if mode == Mode.RACE and waypoints.size() > 0:
		var target: Vector3 = waypoints[mini(current_wp, waypoints.size() - 1)]
		target.x += _strafe_bias
		var flat := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
		if flat.length() < 3.0 and current_wp < waypoints.size() - 1:
			current_wp += 1
			_strafe_bias = randf_range(-3.0, 3.0)
		if flat.length() > 0.15:
			desired_dir = flat.normalized()
		if is_on_floor() and _jump_cd <= 0.0 and randf() < 0.025:
			velocity.y = jump_velocity
			_jump_cd = 0.75
	elif mode == Mode.HEX:
		desired_dir = _compute_hex_dir()
		if is_on_floor() and _jump_cd <= 0.0 and randf() < 0.04:
			velocity.y = jump_velocity
			_jump_cd = 0.65
	elif mode == Mode.SURVIVAL:
		_orbit_angle += 0.58 * delta
		var goal := sweeper_center + Vector3(cos(_orbit_angle) * _orbit_radius, 0.0, sin(_orbit_angle) * _orbit_radius)
		var flat := Vector3(goal.x - global_position.x, 0.0, goal.z - global_position.z)
		if flat.length() > 0.2:
			desired_dir = flat.normalized()
		if is_on_floor() and _jump_cd <= 0.0 and randf() < 0.05:
			velocity.y = jump_velocity
			_jump_cd = 0.62
	elif mode == Mode.BLOCK_PARTY:
		var goal := Vector3(sin(Time.get_ticks_msec() * 0.0015 + _strafe_bias) * 7.5, 0.0, -4.0 + cos(Time.get_ticks_msec() * 0.001 + _orbit_angle) * 3.0)
		var flat := Vector3(goal.x - global_position.x, 0.0, goal.z - global_position.z)
		if flat.length() > 0.3:
			desired_dir = flat.normalized()
		if is_on_floor() and _jump_cd <= 0.0 and randf() < 0.045:
			velocity.y = jump_velocity
			_jump_cd = 0.65
	elif mode == Mode.ROLL_OUT:
		_drum_switch_timer -= delta
		if _drum_switch_timer <= 0.0:
			_drum_switch_timer = randf_range(2.2, 4.5)
			if randf() < 0.45:
				target_drum_idx = clampi(target_drum_idx + (-1 if randf() < 0.5 else 1), 0, roll_drum_xs.size() - 1)
				if is_on_floor():
					velocity.y = jump_velocity * 0.95
		var tx: float = roll_drum_xs[clampi(target_drum_idx, 0, roll_drum_xs.size() - 1)]
		var tz: float = sin(Time.get_ticks_msec() * 0.0012 + _orbit_angle) * 7.5
		var flat := Vector3(tx - global_position.x, 0.0, tz - global_position.z)
		if flat.length() > 0.25:
			desired_dir = flat.normalized()
	elif mode == Mode.SOCCER:
		desired_dir = _compute_soccer_dir()
		if is_on_floor() and _jump_cd <= 0.0 and randf() < 0.03:
			velocity.y = jump_velocity * 0.85
			_jump_cd = 1.1

	if _stumble_timer <= 0.0:
		velocity.x = move_toward(velocity.x, desired_dir.x * move_speed, 18.0 * delta)
		velocity.z = move_toward(velocity.z, desired_dir.z * move_speed, 18.0 * delta)
		if desired_dir.length() > 0.1:
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, atan2(-desired_dir.x, -desired_dir.z), 10.0 * delta)
		_model_holder.rotation.z = lerp_angle(_model_holder.rotation.z, 0.0, 12.0 * delta)
	else:
		_model_holder.rotation.z += 10.0 * delta

	move_and_slide()

	var h_speed := Vector2(velocity.x, velocity.z).length()
	_animator.animate_locomotion(delta, h_speed, is_on_floor(), false, _stumble_timer > 0.0, false)

	if global_position.y < slime_limit_y:
		fell_in_slime.emit(self)


func _compute_hex_dir() -> Vector3:
	var best_pos := global_position
	var best_score := -9999.0
	for t in hex_tiles_ref:
		if not is_instance_valid(t) or t.triggered:
			continue
		var d: float = Vector2(t.global_position.x - global_position.x, t.global_position.z - global_position.z).length()
		if abs(t.global_position.y - global_position.y) < 1.8 and d < 6.5:
			var sc := 6.5 - d
			if sc > best_score:
				best_score = sc
				best_pos = t.global_position
	var flat := Vector3(best_pos.x - global_position.x, 0.0, best_pos.z - global_position.z)
	return flat.normalized() if flat.length() > 0.2 else Vector3.ZERO


func _compute_soccer_dir() -> Vector3:
	var best_ball: RigidBody3D = null
	var best_d := 9999.0
	for b in soccer_balls:
		if is_instance_valid(b):
			var d: float = global_position.distance_to(b.global_position)
			if d < best_d:
				best_d = d
				best_ball = b
	if best_ball == null:
		return Vector3.ZERO
	# Approach behind ball relative to opponent goal (+X for team 0, -X for team 1)
	var attack_dir := Vector3(1.0, 0.0, 0.0) if soccer_team == 0 else Vector3(-1.0, 0.0, 0.0)
	var approach := best_ball.global_position - attack_dir * 1.4
	if global_position.distance_to(best_ball.global_position) < 2.6:
		approach = best_ball.global_position + attack_dir * 0.5
		if best_ball is RigidBody3D and global_position.distance_to(best_ball.global_position) < 2.2:
			best_ball.apply_central_impulse(attack_dir * 6.5 + Vector3(0, 1.5, randf_range(-2, 2)))
	var flat := Vector3(approach.x - global_position.x, 0.0, approach.z - global_position.z)
	return flat.normalized() if flat.length() > 0.2 else Vector3.ZERO


func apply_knockback(impulse: Vector3) -> void:
	velocity.x = impulse.x
	velocity.z = impulse.z
	velocity.y = maxf(velocity.y, impulse.y)
	_stumble_timer = 0.65


func respawn_at_checkpoint() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	_stumble_timer = 0.0
