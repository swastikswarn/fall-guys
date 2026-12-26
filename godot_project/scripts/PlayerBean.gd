class_name PlayerBean
extends CharacterBody3D

signal fell_in_slime
signal finished_race

@export var max_speed: float = 9.6
@export var accel: float = 24.0
@export var friction: float = 12.0
@export var air_control: float = 0.58
@export var jump_velocity: float = 10.8
@export var gravity: float = 26.0
@export var dive_speed: float = 14.8
@export var dive_up: float = 4.3

var can_move: bool = false
var celebrating: bool = false
var spawn_point: Vector3 = Vector3(0, 1.5, 0)
var slime_limit_y: float = -3.2

var _cam_pivot: Node3D
var _spring_arm: SpringArm3D
var _camera: Camera3D
var _visual_root: Node3D
var _model_holder: Node3D
var _animator: BeanAnimator = BeanAnimator.new()
var _dust: CPUParticles3D

var _yaw: float = 0.0
var _pitch: float = -18.0
var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _dive_timer: float = 0.0
var _dive_recover_timer: float = 0.0
var _stumble_timer: float = 0.0
var _grab_timer: float = 0.0
var _was_on_floor: bool = true
var _mouse_captured: bool = false


func _ready() -> void:
	add_to_group("beans")
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	floor_snap_length = 0.28
	floor_max_angle = deg_to_rad(52.0)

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
	_load_selected_character()

	_setup_dust_particles()

	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(0, 1.45, 0)
	add_child(_cam_pivot)

	_spring_arm = SpringArm3D.new()
	_spring_arm.spring_length = 7.4
	_spring_arm.collision_mask = 1
	_spring_arm.margin = 0.25
	_cam_pivot.add_child(_spring_arm)

	_camera = Camera3D.new()
	_camera.fov = 64.0
	_camera.current = true
	_spring_arm.add_child(_camera)


func _setup_dust_particles() -> void:
	_dust = CPUParticles3D.new()
	_dust.emitting = false
	_dust.one_shot = true
	_dust.amount = 10
	_dust.lifetime = 0.4
	_dust.explosiveness = 0.9
	_dust.direction = Vector3(0, 1, 0)
	_dust.spread = 65.0
	_dust.initial_velocity_min = 2.0
	_dust.initial_velocity_max = 4.2
	_dust.gravity = Vector3(0, -4.0, 0)
	var sp := SphereMesh.new()
	sp.radius = 0.12
	sp.height = 0.24
	_dust.mesh = sp
	_dust.material_override = EnvironmentHelper.make_vinyl_mat(Color(1, 1, 1, 0.9), 0.7, 0.0)
	add_child(_dust)


func _load_selected_character() -> void:
	for c in _model_holder.get_children():
		c.queue_free()
	var info := GameState.get_selected_character()
	var path: String = info.get("path", "res://assets/models/characters/bean_character.glb")
	if ResourceLoader.exists(path):
		var packed: PackedScene = load(path)
		var inst: Node3D = packed.instantiate()
		inst.rotation.y = PI
		_model_holder.add_child(inst)
		_animator.bind(inst)


func set_mouse_capture(captured: bool) -> void:
	_mouse_captured = captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return
	if event is InputEventMouseMotion and _mouse_captured:
		_yaw -= event.relative.x * 0.22
		_pitch = clampf(_pitch - event.relative.y * 0.18, -55.0, 14.0)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not _mouse_captured:
		set_mouse_capture(true)


func _physics_process(delta: float) -> void:
	var cam_x := Input.get_axis("cam_left", "cam_right")
	var cam_y := Input.get_axis("cam_up", "cam_down")
	_yaw -= cam_x * 145.0 * delta
	_pitch = clampf(_pitch - cam_y * 95.0 * delta, -55.0, 14.0)
	_cam_pivot.rotation_degrees = Vector3(_pitch, _yaw, 0.0)

	if not can_move:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		_animator.animate_locomotion(delta, 0.0, is_on_floor(), false, false, celebrating)
		return

	_coyote_timer = maxf(0.0, _coyote_timer - delta)
	_jump_buffer = maxf(0.0, _jump_buffer - delta)
	_dive_timer = maxf(0.0, _dive_timer - delta)
	_dive_recover_timer = maxf(0.0, _dive_recover_timer - delta)
	_stumble_timer = maxf(0.0, _stumble_timer - delta)
	_grab_timer = maxf(0.0, _grab_timer - delta)

	if is_on_floor():
		_coyote_timer = 0.14
		if not _was_on_floor:
			_visual_root.scale = Vector3(1.20, 0.76, 1.20)
			_dust.restart()
	_was_on_floor = is_on_floor()

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = 0.14

	var in_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var cam_basis := Basis(Vector3.UP, deg_to_rad(_yaw))
	var move_dir := (cam_basis * Vector3(in_vec.x, 0.0, in_vec.y))
	if move_dir.length() > 1.0:
		move_dir = move_dir.normalized()

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2

	# Jump
	if _jump_buffer > 0.0 and _coyote_timer > 0.0 and _stumble_timer <= 0.0 and _dive_timer <= 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0
		_jump_buffer = 0.0
		_visual_root.scale = Vector3(0.80, 1.26, 0.80)
		_dust.restart()
		AudioManager.play("jump")

	# Dive
	if Input.is_action_just_pressed("dive") and _dive_timer <= 0.0 and _dive_recover_timer <= 0.0 and _stumble_timer <= 0.0:
		var dive_dir := move_dir.normalized() if move_dir.length() > 0.1 else -_visual_root.global_basis.z
		dive_dir.y = 0.0
		dive_dir = dive_dir.normalized()
		velocity.x = dive_dir.x * dive_speed
		velocity.z = dive_dir.z * dive_speed
		velocity.y = maxf(velocity.y, dive_up)
		_visual_root.rotation.y = atan2(-dive_dir.x, -dive_dir.z)
		_dive_timer = 0.42
		_dive_recover_timer = 0.62
		_dust.restart()
		AudioManager.play("dive")

	# Grab / Push
	if Input.is_action_just_pressed("grab") and _grab_timer <= 0.0:
		_grab_timer = 0.35
		_try_push_nearby_beans()

	# Horizontal Movement
	if _stumble_timer <= 0.0 and _dive_timer <= 0.0:
		var ctrl := 1.0 if is_on_floor() else air_control
		var target_vx := move_dir.x * max_speed
		var target_vz := move_dir.z * max_speed
		var rate := accel * ctrl if move_dir.length() > 0.08 else friction * ctrl
		velocity.x = move_toward(velocity.x, target_vx, rate * delta)
		velocity.z = move_toward(velocity.z, target_vz, rate * delta)

		if move_dir.length() > 0.08:
			var target_yaw := atan2(-move_dir.x, -move_dir.z)
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, 12.0 * delta)
	elif _dive_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 5.2 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 5.2 * delta)

	move_and_slide()

	# Bean crowd collisions & Soccer Ball kicks!
	for idx in range(get_slide_collision_count()):
		var col := get_slide_collision(idx)
		var collider := col.get_collider()
		if collider is BotBean:
			var bot := collider as BotBean
			var push_dir: Vector3 = bot.global_position - global_position
			push_dir.y = 0
			if push_dir.length() > 0.05:
				bot.velocity += push_dir.normalized() * 3.8
		elif collider is RigidBody3D:
			var rb := collider as RigidBody3D
			var kick_dir: Vector3 = (rb.global_position - global_position)
			kick_dir.y = 0.25
			if kick_dir.length() > 0.05:
				var strength := 14.0 if _dive_timer > 0.0 else 8.5
				rb.apply_central_impulse(kick_dir.normalized() * strength)

	# Visual squash/stretch + real limb animation!
	_visual_root.scale = _visual_root.scale.lerp(Vector3.ONE, 12.0 * delta)
	var h_speed := Vector2(velocity.x, velocity.z).length()

	if _stumble_timer > 0.0:
		_model_holder.rotation.x = lerp_angle(_model_holder.rotation.x, deg_to_rad(-65.0), 14.0 * delta)
		_model_holder.rotation.z += 11.0 * delta
		_model_holder.position.y = 0.25
	elif _dive_timer > 0.0:
		_model_holder.rotation.x = lerp_angle(_model_holder.rotation.x, deg_to_rad(-72.0), 16.0 * delta)
		_model_holder.rotation.z = lerp_angle(_model_holder.rotation.z, 0.0, 10.0 * delta)
		_model_holder.position.y = 0.34
	else:
		_model_holder.rotation.x = lerp_angle(_model_holder.rotation.x, 0.0, 12.0 * delta)
		_model_holder.rotation.z = lerp_angle(_model_holder.rotation.z, 0.0, 12.0 * delta)
		_model_holder.position.y = 0.0

	_animator.animate_locomotion(delta, h_speed, is_on_floor(), _dive_timer > 0.0, _stumble_timer > 0.0, celebrating)

	if global_position.y < slime_limit_y:
		AudioManager.play("slime_splash")
		fell_in_slime.emit()


func _try_push_nearby_beans() -> void:
	var forward := -_visual_root.global_basis.z
	_visual_root.scale = Vector3(1.18, 0.90, 1.18)
	for node in get_tree().get_nodes_in_group("beans"):
		if node == self or not (node is Node3D):
			continue
		var diff: Vector3 = node.global_position - global_position
		if diff.length() < 2.1 and diff.normalized().dot(forward) > 0.1:
			if node.has_method("apply_knockback"):
				node.apply_knockback(forward * 11.5 + Vector3(0, 5.0, 0))
	for ball in get_tree().get_nodes_in_group("soccer_balls"):
		if ball is RigidBody3D:
			var diff: Vector3 = ball.global_position - global_position
			if diff.length() < 3.4:
				ball.apply_central_impulse(forward * 18.0 + Vector3(0, 6.0, 0))
				AudioManager.play("bonk")


func apply_knockback(impulse: Vector3) -> void:
	if _stumble_timer > 0.25:
		return
	velocity.x = impulse.x
	velocity.z = impulse.z
	velocity.y = maxf(velocity.y, impulse.y)
	_stumble_timer = 0.55
	_dust.restart()
	AudioManager.play("bonk")


func respawn_at_checkpoint() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	_stumble_timer = 0.0
	_dive_timer = 0.0
