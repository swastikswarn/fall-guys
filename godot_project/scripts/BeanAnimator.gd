class_name BeanAnimator
extends RefCounted

var root_inst: Node3D
var body_piv: Node3D
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var _phase: float = 0.0


func bind(model_instance: Node3D) -> void:
	root_inst = model_instance
	body_piv = _find_node(model_instance, "BodyPivot")
	leg_l = _find_node(model_instance, "LegL_Pivot")
	leg_r = _find_node(model_instance, "LegR_Pivot")
	arm_l = _find_node(model_instance, "ArmL_Pivot")
	arm_r = _find_node(model_instance, "ArmR_Pivot")


func _find_node(node: Node, target_name: String) -> Node3D:
	if node.name == target_name and node is Node3D:
		return node as Node3D
	for child in node.get_children():
		var found := _find_node(child, target_name)
		if found != null:
			return found
	return null


func animate_locomotion(delta: float, horiz_speed: float, on_floor: bool, diving: bool, stumbling: bool, celebrating: bool = false) -> void:
	if not is_instance_valid(root_inst):
		return

	var d10 := minf(10.0 * delta, 1.0)
	var d12 := minf(12.0 * delta, 1.0)
	var d14 := minf(14.0 * delta, 1.0)
	var d16 := minf(16.0 * delta, 1.0)

	if celebrating:
		_phase += 10.0 * delta
		if leg_l: leg_l.rotation.x = lerp_angle(leg_l.rotation.x, sin(_phase) * 0.35, d14)
		if leg_r: leg_r.rotation.x = lerp_angle(leg_r.rotation.x, -sin(_phase) * 0.35, d14)
		if arm_l:
			arm_l.rotation.z = lerp_angle(arm_l.rotation.z, -2.0 + sin(_phase) * 0.25, d14)
			arm_l.rotation.x = lerp_angle(arm_l.rotation.x, 0.0, d12)
		if arm_r:
			arm_r.rotation.z = lerp_angle(arm_r.rotation.z, 2.0 - sin(_phase) * 0.25, d14)
			arm_r.rotation.x = lerp_angle(arm_r.rotation.x, 0.0, d12)
		if body_piv:
			body_piv.position.y = abs(sin(_phase)) * 0.22
			body_piv.rotation.x = lerp_angle(body_piv.rotation.x, 0.0, d12)
			body_piv.rotation.z = lerp_angle(body_piv.rotation.z, sin(_phase * 0.5) * 0.12, d12)
		return

	if stumbling:
		_phase += 22.0 * delta
		if leg_l: leg_l.rotation.x = sin(_phase) * 1.15
		if leg_r: leg_r.rotation.x = -sin(_phase) * 1.15
		if arm_l:
			arm_l.rotation.z = -1.7 + sin(_phase) * 0.5
			arm_l.rotation.x = cos(_phase) * 0.8
		if arm_r:
			arm_r.rotation.z = 1.7 - sin(_phase) * 0.5
			arm_r.rotation.x = -cos(_phase) * 0.8
		return

	if diving:
		if leg_l: leg_l.rotation.x = lerp_angle(leg_l.rotation.x, 0.65, d16)
		if leg_r: leg_r.rotation.x = lerp_angle(leg_r.rotation.x, 0.45, d16)
		if arm_l:
			arm_l.rotation.x = lerp_angle(arm_l.rotation.x, -1.65, d16)
			arm_l.rotation.z = lerp_angle(arm_l.rotation.z, -0.35, d16)
		if arm_r:
			arm_r.rotation.x = lerp_angle(arm_r.rotation.x, -1.65, d16)
			arm_r.rotation.z = lerp_angle(arm_r.rotation.z, 0.35, d16)
		return

	if not on_floor:
		# Iconic Fall Guys mid-air leg kick & arm flail!
		_phase += 16.0 * delta
		if leg_l: leg_l.rotation.x = lerp_angle(leg_l.rotation.x, sin(_phase) * 0.72 - 0.18, d16)
		if leg_r: leg_r.rotation.x = lerp_angle(leg_r.rotation.x, -sin(_phase) * 0.72 - 0.18, d16)
		if arm_l:
			arm_l.rotation.z = lerp_angle(arm_l.rotation.z, -1.55 + sin(_phase * 1.3) * 0.35, d14)
			arm_l.rotation.x = lerp_angle(arm_l.rotation.x, cos(_phase) * 0.4, d14)
		if arm_r:
			arm_r.rotation.z = lerp_angle(arm_r.rotation.z, 1.55 - sin(_phase * 1.3) * 0.35, d14)
			arm_r.rotation.x = lerp_angle(arm_r.rotation.x, -cos(_phase) * 0.4, d14)
		if body_piv:
			body_piv.rotation.x = lerp_angle(body_piv.rotation.x, 0.08, d10)
			body_piv.rotation.z = lerp_angle(body_piv.rotation.z, 0.0, d10)
			body_piv.position.y = lerp(body_piv.position.y, 0.0, d10)
		return

	if horiz_speed > 0.55:
		# Crisp Fall Guys Sprint Waddle!
		var stride_rate := clampf(horiz_speed * 2.15, 6.0, 22.0)
		_phase += stride_rate * delta
		var s := sin(_phase)
		var leg_amp := clampf(horiz_speed / 9.0, 0.4, 1.0) * 0.92
		var arm_amp := leg_amp * 0.85

		if leg_l: leg_l.rotation.x = s * leg_amp
		if leg_r: leg_r.rotation.x = -s * leg_amp
		if arm_l:
			arm_l.rotation.x = -s * arm_amp
			arm_l.rotation.z = lerp_angle(arm_l.rotation.z, -0.32, d12)
		if arm_r:
			arm_r.rotation.x = s * arm_amp
			arm_r.rotation.z = lerp_angle(arm_r.rotation.z, 0.32, d12)
		if body_piv:
			body_piv.position.y = abs(s) * 0.13
			body_piv.rotation.x = lerp_angle(body_piv.rotation.x, 0.15, d12)
			body_piv.rotation.z = s * 0.09
	else:
		# Lively Idle Breathing & Sway
		_phase += 3.2 * delta
		if leg_l: leg_l.rotation.x = lerp_angle(leg_l.rotation.x, 0.0, d12)
		if leg_r: leg_r.rotation.x = lerp_angle(leg_r.rotation.x, 0.0, d12)
		if arm_l:
			arm_l.rotation.x = lerp_angle(arm_l.rotation.x, sin(_phase) * 0.08, d10)
			arm_l.rotation.z = lerp_angle(arm_l.rotation.z, -0.08 + sin(_phase * 0.7) * 0.04, d10)
		if arm_r:
			arm_r.rotation.x = lerp_angle(arm_r.rotation.x, -sin(_phase) * 0.08, d10)
			arm_r.rotation.z = lerp_angle(arm_r.rotation.z, 0.08 - sin(_phase * 0.7) * 0.04, d10)
		if body_piv:
			body_piv.position.y = sin(_phase) * 0.03
			body_piv.rotation.x = lerp_angle(body_piv.rotation.x, 0.0, d10)
			body_piv.rotation.z = lerp_angle(body_piv.rotation.z, sin(_phase * 0.5) * 0.03, d10)
