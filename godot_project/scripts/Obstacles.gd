class_name Obstacles
extends RefCounted


class SpinTurntable extends StaticBody3D:
	var spin_speed: float = 1.4
	var _visual: Node3D

	static func create(pos: Vector3, radius: float, color: Color, speed: float) -> SpinTurntable:
		var t := SpinTurntable.new()
		t.position = pos
		t.spin_speed = speed
		t.constant_angular_velocity = Vector3(0.0, speed, 0.0)

		var col := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = radius
		cyl.height = 0.45
		col.shape = cyl
		t.add_child(col)

		t._visual = Node3D.new()
		t.add_child(t._visual)

		var disc := MeshInstance3D.new()
		var dm := CylinderMesh.new()
		dm.top_radius = radius
		dm.bottom_radius = radius
		dm.height = 0.45
		dm.radial_segments = 40
		disc.mesh = dm
		disc.material_override = EnvironmentHelper.make_vinyl_mat(color)
		t._visual.add_child(disc)

		var hub := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.7
		hm.bottom_radius = 0.7
		hm.height = 0.65
		hub.mesh = hm
		hub.position.y = 0.25
		hub.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE)
		t._visual.add_child(hub)

		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.45, 0.08, radius * 0.72)
		stripe.mesh = sm
		stripe.position = Vector3(0, 0.24, -radius * 0.42)
		stripe.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE)
		t._visual.add_child(stripe)
		return t

	func _physics_process(delta: float) -> void:
		if _visual:
			_visual.rotate_y(spin_speed * delta)


class SwingHammer extends Node3D:
	var swing_speed: float = 2.4
	var max_angle: float = 0.78
	var phase: float = 0.0
	var _pivot: Node3D
	var _prev_angle: float = 0.0

	static func create(pos: Vector3, speed: float = 2.4, start_phase: float = 0.0) -> SwingHammer:
		var h := SwingHammer.new()
		h.position = pos
		h.swing_speed = speed
		h.phase = start_phase

		var mat_purple := EnvironmentHelper.make_vinyl_mat(Color(0.50, 0.22, 0.92))
		var mat_yellow := EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.10))
		var mat_pink := EnvironmentHelper.make_vinyl_mat(Color(0.98, 0.20, 0.56))
		var mat_white := EnvironmentHelper.make_vinyl_mat(Color.WHITE)

		for sx in [-2.6, 2.6]:
			var post := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.28
			pm.bottom_radius = 0.28
			pm.height = 5.4
			post.mesh = pm
			post.position = Vector3(sx, 2.7, 0)
			post.material_override = mat_purple
			h.add_child(post)

		var beam := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(5.8, 0.65, 0.65)
		beam.mesh = bm
		beam.position = Vector3(0, 5.4, 0)
		beam.material_override = mat_yellow
		h.add_child(beam)

		h._pivot = Node3D.new()
		h._pivot.position = Vector3(0, 5.2, 0)
		h.add_child(h._pivot)

		var shaft := MeshInstance3D.new()
		var shm := CylinderMesh.new()
		shm.top_radius = 0.18
		shm.bottom_radius = 0.18
		shm.height = 3.7
		shaft.mesh = shm
		shaft.position = Vector3(0, -1.85, 0)
		shaft.material_override = mat_white
		h._pivot.add_child(shaft)

		var area := Area3D.new()
		area.position = Vector3(0, -3.7, 0)
		area.collision_mask = 2
		h._pivot.add_child(area)

		var head_mesh := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.72
		hm.bottom_radius = 0.72
		hm.height = 2.0
		head_mesh.mesh = hm
		head_mesh.rotation_degrees = Vector3(90, 0, 0)
		head_mesh.material_override = mat_pink
		area.add_child(head_mesh)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 0.80
		cs.height = 2.1
		col.shape = cs
		col.rotation_degrees = Vector3(90, 0, 0)
		area.add_child(col)

		area.body_entered.connect(func(body: Node3D) -> void:
			if body.has_method("apply_knockback"):
				var ang_vel := cos(h.phase) * h.max_angle * h.swing_speed
				var dir_x := 1.0 if ang_vel >= 0.0 else -1.0
				body.apply_knockback(Vector3(dir_x * 13.0, 6.5, randf_range(-3.0, 3.0)))
		)
		return h

	func _physics_process(delta: float) -> void:
		phase += swing_speed * delta
		var ang := sin(phase) * max_angle
		_pivot.rotation.z = ang


class BounceDrum extends Area3D:
	var launch_y: float = 15.8
	var _top_mesh: MeshInstance3D

	static func create(pos: Vector3, radius: float = 1.45) -> BounceDrum:
		var d := BounceDrum.new()
		d.position = pos
		d.collision_mask = 2

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = radius
		cs.height = 0.9
		col.shape = cs
		col.position.y = 0.45
		d.add_child(col)

		var base := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = radius
		bm.bottom_radius = radius * 1.08
		bm.height = 0.65
		base.mesh = bm
		base.position.y = 0.325
		base.material_override = EnvironmentHelper.make_vinyl_mat(Color(0.50, 0.22, 0.92))
		d.add_child(base)

		d._top_mesh = MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = radius * 0.92
		tm.bottom_radius = radius * 0.92
		tm.height = 0.24
		d._top_mesh.mesh = tm
		d._top_mesh.position.y = 0.75
		d._top_mesh.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.10))
		d.add_child(d._top_mesh)

		d.body_entered.connect(func(body: Node3D) -> void:
			if body is CharacterBody3D:
				body.velocity.y = d.launch_y
				d._top_mesh.scale = Vector3(1.2, 0.7, 1.2)
				if body.is_in_group("player"):
					AudioManager.play("bounce")
		)
		return d

	func _process(delta: float) -> void:
		if _top_mesh:
			_top_mesh.scale = _top_mesh.scale.lerp(Vector3.ONE, 10.0 * delta)


class BreakableDoor extends Node3D:
	var is_breakable: bool = false
	var broken: bool = false
	var _panel: Node3D
	var _solid_body: StaticBody3D

	static func create(pos: Vector3, breakable: bool, panel_color: Color) -> BreakableDoor:
		var d := BreakableDoor.new()
		d.position = pos
		d.is_breakable = breakable

		d._panel = Node3D.new()
		d.add_child(d._panel)

		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.35, 3.6, 0.32)
		mesh.mesh = bm
		mesh.position.y = 1.8
		mesh.material_override = EnvironmentHelper.make_vinyl_mat(panel_color)
		d._panel.add_child(mesh)

		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(1.6, 0.55, 0.38)
		stripe.mesh = sm
		stripe.position.y = 1.8
		stripe.material_override = EnvironmentHelper.make_vinyl_mat(Color.WHITE)
		d._panel.add_child(stripe)

		if breakable:
			var area := Area3D.new()
			area.collision_mask = 2
			d._panel.add_child(area)
			var col := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(2.35, 3.6, 0.75)
			col.shape = bs
			col.position.y = 1.8
			area.add_child(col)
			area.body_entered.connect(func(_body: Node3D) -> void:
				if not d.broken:
					d.broken = true
					AudioManager.play("door_break")
			)
		else:
			d._solid_body = StaticBody3D.new()
			d._panel.add_child(d._solid_body)
			var col := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(2.35, 3.6, 0.36)
			col.shape = bs
			col.position.y = 1.8
			d._solid_body.add_child(col)
		return d

	func _process(delta: float) -> void:
		if broken and _panel:
			_panel.rotation.x = lerp(_panel.rotation.x, deg_to_rad(-86.0), 10.0 * delta)


class HexTile extends StaticBody3D:
	var triggered: bool = false
	var timer: float = 0.0
	var base_color: Color
	var _mesh: MeshInstance3D
	var _mat: StandardMaterial3D

	static func create(pos: Vector3, radius: float, color: Color) -> HexTile:
		var h := HexTile.new()
		h.position = pos
		h.base_color = color

		var col := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = radius * 0.92
		cyl.height = 0.48
		col.shape = cyl
		h.add_child(col)

		h._mesh = MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = radius * 0.94
		cm.bottom_radius = radius * 0.94
		cm.height = 0.48
		cm.radial_segments = 6
		h._mesh.mesh = cm
		h._mat = EnvironmentHelper.make_vinyl_mat(color)
		h._mesh.material_override = h._mat
		h.add_child(h._mesh)

		var area := Area3D.new()
		area.collision_mask = 2
		h.add_child(area)
		var acol := CollisionShape3D.new()
		var acs := CylinderShape3D.new()
		acs.radius = radius * 0.85
		acs.height = 0.3
		acol.shape = acs
		acol.position.y = 0.32
		area.add_child(acol)
		area.body_entered.connect(func(_body: Node3D) -> void:
			if not h.triggered:
				h.triggered = true
				h.timer = 0.42
		)
		return h

	func _process(delta: float) -> void:
		if not triggered:
			return
		timer -= delta
		var flash := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.04)
		_mat.albedo_color = base_color.lerp(Color.WHITE, flash)
		_mesh.position.x = sin(Time.get_ticks_msec() * 0.08) * 0.04
		if timer <= 0.0:
			queue_free()


class SweeperArm extends Node3D:
	var rot_speed: float = 1.25
	var _pivot: Node3D

	static func create(pos: Vector3, length: float, height: float, color: Color, speed: float) -> SweeperArm:
		var s := SweeperArm.new()
		s.position = pos
		s.rot_speed = speed
		s._pivot = Node3D.new()
		s.add_child(s._pivot)

		var area := Area3D.new()
		area.position.y = height
		area.collision_mask = 2
		s._pivot.add_child(area)

		var mesh := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.36
		cm.bottom_radius = 0.36
		cm.height = length
		mesh.mesh = cm
		mesh.rotation_degrees = Vector3(0, 0, 90)
		mesh.material_override = EnvironmentHelper.make_vinyl_mat(color)
		area.add_child(mesh)

		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 0.38
		cs.height = length
		col.shape = cs
		col.rotation_degrees = Vector3(0, 0, 90)
		area.add_child(col)

		area.body_entered.connect(func(body: Node3D) -> void:
			if body.has_method("apply_knockback"):
				var tang := s._pivot.global_basis.z * (12.0 if s.rot_speed > 0 else -12.0)
				var outward := (body.global_position - s.global_position)
				outward.y = 0
				outward = outward.normalized() * 5.0
				body.apply_knockback(tang + outward + Vector3(0, 6.0, 0))
		)
		return s

	func _physics_process(delta: float) -> void:
		if _pivot:
			_pivot.rotate_y(rot_speed * delta)


class ConveyorBelt extends StaticBody3D:
	var belt_dir: Vector3 = Vector3(0, 0, -1)
	var belt_speed: float = 4.5
	var _stripes: Array[MeshInstance3D] = []
	var _len: float = 14.0

	static func create(pos: Vector3, size: Vector3, speed: float, dir_z: float = -1.0, rot_deg: Vector3 = Vector3.ZERO, color: Color = Color(0.24, 0.26, 0.38)) -> ConveyorBelt:
		var c := ConveyorBelt.new()
		c.position = pos
		c.rotation_degrees = rot_deg
		c.belt_speed = speed
		c._len = size.z
		c.belt_dir = Vector3(0, 0, dir_z).normalized()
		var world_dir := (Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))) * c.belt_dir)
		c.constant_linear_velocity = world_dir * speed

		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		col.shape = bs
		c.add_child(col)

		var base := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		base.mesh = bm
		base.material_override = EnvironmentHelper.make_vinyl_mat(color)
		c.add_child(base)

		var num_stripes := maxi(3, int(size.z / 2.6))
		var smat := EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.14))
		for i in range(num_stripes):
			var st := MeshInstance3D.new()
			var sm := BoxMesh.new()
			sm.size = Vector3(size.x * 0.72, 0.06, 0.48)
			st.mesh = sm
			st.position = Vector3(0, size.y * 0.5 + 0.02, -size.z * 0.5 + (i + 0.5) * (size.z / num_stripes))
			st.material_override = smat
			c.add_child(st)
			c._stripes.append(st)
		return c

	func _process(delta: float) -> void:
		var half := _len * 0.5
		for st in _stripes:
			st.position.z += belt_dir.z * belt_speed * delta
			if st.position.z < -half:
				st.position.z += _len
			elif st.position.z > half:
				st.position.z -= _len


class PusherBlock extends AnimatableBody3D:
	var base_pos: Vector3
	var slide_axis: Vector3 = Vector3(0, 0, 1)
	var amplitude: float = 2.6
	var speed: float = 2.2
	var phase: float = 0.0

	static func create(pos: Vector3, size: Vector3, axis: Vector3, amp: float, spd: float, ph: float, color: Color = Color(0.98, 0.22, 0.56)) -> PusherBlock:
		var p := PusherBlock.new()
		p.position = pos
		p.base_pos = pos
		p.slide_axis = axis.normalized()
		p.amplitude = amp
		p.speed = spd
		p.phase = ph
		p.sync_to_physics = true

		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		col.shape = bs
		p.add_child(col)

		var mesh := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mesh.mesh = bm
		mesh.material_override = EnvironmentHelper.make_vinyl_mat(color)
		p.add_child(mesh)

		var stripe := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(size.x * 0.9, 0.35, size.z + 0.08)
		stripe.mesh = sm
		stripe.material_override = EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.84, 0.14))
		p.add_child(stripe)
		return p

	func _physics_process(delta: float) -> void:
		phase += speed * delta
		var offset := (0.5 + 0.5 * sin(phase)) * amplitude
		position = base_pos + slide_axis * offset


class BigFan extends Node3D:
	var spin_speed: float = 2.1
	var _hub: Node3D

	static func create(pos: Vector3, radius: float = 4.6, spd: float = 2.1) -> BigFan:
		var f := BigFan.new()
		f.position = pos
		f.spin_speed = spd

		var pillar := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.7
		pm.bottom_radius = 0.85
		pm.height = 1.6
		pillar.mesh = pm
		pillar.position.y = 0.8
		pillar.material_override = EnvironmentHelper.make_vinyl_mat(Color(0.50, 0.22, 0.92))
		f.add_child(pillar)

		f._hub = Node3D.new()
		f._hub.position.y = 1.05
		f.add_child(f._hub)

		var mat_blade := EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.12))
		for i in range(4):
			var arm := Node3D.new()
			arm.rotation.y = i * (PI * 0.5)
			f._hub.add_child(arm)

			var area := Area3D.new()
			area.position = Vector3(radius * 0.5, 0, 0)
			area.collision_mask = 2
			arm.add_child(area)

			var bmesh := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(radius, 0.72, 0.55)
			bmesh.mesh = bm
			bmesh.material_override = mat_blade
			area.add_child(bmesh)

			var col := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(radius, 0.8, 0.62)
			col.shape = bs
			area.add_child(col)

			area.body_entered.connect(func(body: Node3D) -> void:
				if body.has_method("apply_knockback"):
					var push_dir := (body.global_position - f.global_position)
					push_dir.y = 0
					push_dir = push_dir.normalized() * 11.5 + Vector3(0, 6.2, 0)
					body.apply_knockback(push_dir)
			)
		return f

	func _physics_process(delta: float) -> void:
		if _hub:
			_hub.rotate_y(spin_speed * delta)


class RollingBoulder extends RigidBody3D:
	var start_pos: Vector3
	var reset_y: float = -3.0

	static func create(pos: Vector3, radius: float = 1.15, color: Color = Color(0.98, 0.20, 0.56)) -> RollingBoulder:
		var b := RollingBoulder.new()
		b.position = pos
		b.start_pos = pos
		b.collision_layer = 4
		b.collision_mask = 1 | 2
		b.mass = 8.0
		b.continuous_cd = true

		var col := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = radius
		col.shape = sp
		b.add_child(col)

		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = radius
		sm.height = radius * 2.0
		mi.mesh = sm
		mi.material_override = EnvironmentHelper.make_vinyl_mat(color, 0.22, 0.6)
		b.add_child(mi)

		var area := Area3D.new()
		area.collision_mask = 2
		b.add_child(area)
		var acol := CollisionShape3D.new()
		var asp := SphereShape3D.new()
		asp.radius = radius * 1.1
		acol.shape = asp
		area.add_child(acol)
		area.body_entered.connect(func(body: Node3D) -> void:
			if body.has_method("apply_knockback"):
				var dir := (body.global_position - b.global_position)
				dir.y = 0
				dir = (dir.normalized() * 11.0 if dir.length() > 0.05 else Vector3(0, 0, 10.0)) + Vector3(0, 6.5, 0)
				body.apply_knockback(dir)
		)
		return b

	func _physics_process(_delta: float) -> void:
		if global_position.y < reset_y:
			global_position = start_pos
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO


class TipToeTile extends StaticBody3D:
	var is_real: bool = false
	var hints_wobble: bool = false
	var triggered: bool = false
	var _mesh: MeshInstance3D
	var _mat: StandardMaterial3D
	var _col: CollisionShape3D
	var _base_pos: Vector3

	static func create(pos: Vector3, size: Vector3, real: bool, near_real: bool, col_tint: Color) -> TipToeTile:
		var t := TipToeTile.new()
		t.position = pos
		t._base_pos = pos
		t.is_real = real
		t.hints_wobble = near_real

		t._col = CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		t._col.shape = bs
		t.add_child(t._col)

		t._mesh = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		t._mesh.mesh = bm
		t._mat = EnvironmentHelper.make_vinyl_mat(col_tint, 0.24, 0.55)
		t._mesh.material_override = t._mat
		t.add_child(t._mesh)

		var area := Area3D.new()
		area.collision_mask = 2
		t.add_child(area)
		var ac := CollisionShape3D.new()
		var abs_ := BoxShape3D.new()
		abs_.size = Vector3(size.x * 0.88, 0.45, size.z * 0.88)
		ac.shape = abs_
		ac.position.y = size.y * 0.5 + 0.15
		area.add_child(ac)

		area.body_entered.connect(func(_body: Node3D) -> void:
			if t.triggered:
				return
			t.triggered = true
			if t.is_real:
				t._mat.albedo_color = Color(0.24, 0.96, 0.58)
				t._mat.emission_enabled = true
				t._mat.emission = Color(0.24, 0.96, 0.58)
				t._mat.emission_energy_multiplier = 0.35
			else:
				AudioManager.play("door_break")
				t._col.set_deferred("disabled", true)
				var tw := t.create_tween()
				tw.tween_property(t, "position:y", pos.y - 6.0, 0.45)
				tw.parallel().tween_property(t, "rotation_degrees:x", 55.0, 0.45)
				tw.tween_callback(t.queue_free)
		)
		return t

	func _process(_delta: float) -> void:
		if not triggered and hints_wobble:
			var w := sin(Time.get_ticks_msec() * 0.015 + _base_pos.x * 2.0 + _base_pos.z)
			_mesh.position.y = w * 0.05


class MovingBlockWall extends AnimatableBody3D:
	var move_speed: float = 7.5
	var limit_z: float = 16.0

	static func create(pos: Vector3, speed: float, pattern_type: int) -> MovingBlockWall:
		var w := MovingBlockWall.new()
		w.position = pos
		w.move_speed = speed
		w.sync_to_physics = true

		var mat_pink := EnvironmentHelper.make_vinyl_mat(Color(0.98, 0.20, 0.56))
		var mat_yellow := EnvironmentHelper.make_vinyl_mat(Color(1.0, 0.82, 0.10))
		var mat_purple := EnvironmentHelper.make_vinyl_mat(Color(0.50, 0.22, 0.92))

		# Pattern 0: Left + Right Wall with Center Gap
		# Pattern 1: Center Pillar with Side Gaps
		# Pattern 2: Full Width Low Hurdle (Jump Over!)
		# Pattern 3: Alternating 3-Pillar Slalom
		var blocks: Array = []
		if pattern_type == 0:
			blocks = [[Vector3(-6.2, 1.3, 0), Vector3(7.6, 2.6, 1.6), mat_pink], [Vector3(6.2, 1.3, 0), Vector3(7.6, 2.6, 1.6), mat_pink]]
		elif pattern_type == 1:
			blocks = [[Vector3(0, 1.3, 0), Vector3(9.0, 2.6, 1.6), mat_purple]]
		elif pattern_type == 2:
			blocks = [[Vector3(0, 0.65, 0), Vector3(19.5, 1.25, 1.4), mat_yellow]]
		else:
			blocks = [[Vector3(-6.5, 1.3, 0), Vector3(4.5, 2.6, 1.6), mat_pink], [Vector3(0, 1.3, 0), Vector3(4.5, 2.6, 1.6), mat_yellow], [Vector3(6.5, 1.3, 0), Vector3(4.5, 2.6, 1.6), mat_pink]]

		for b in blocks:
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = b[1]
			cs.shape = bs
			cs.position = b[0]
			w.add_child(cs)

			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = b[1]
			mi.mesh = bm
			mi.position = b[0]
			mi.material_override = b[2]
			w.add_child(mi)
		return w

	func _physics_process(delta: float) -> void:
		position.z += move_speed * delta
		if position.z > limit_z:
			queue_free()


class RotatingDrumRoller extends AnimatableBody3D:
	var roll_speed: float = 0.48
	var active: bool = false

	static func create(pos: Vector3, radius: float, length: float, color: Color, speed: float, seed_idx: int) -> RotatingDrumRoller:
		var d := RotatingDrumRoller.new()
		d.position = pos
		d.roll_speed = speed
		d.sync_to_physics = true

		# 16 wide overlapping staves around drum; top spawn zone (i==4, 90 deg) is ALWAYS solid!
		var num_staves := 16
		var mat_main := EnvironmentHelper.make_vinyl_mat(color)
		var mat_alt := EnvironmentHelper.make_vinyl_mat(color.lightened(0.16))
		var stave_w := (TAU * radius / num_staves) * 1.18
		var rng := RandomNumberGenerator.new()
		rng.seed = 200 + seed_idx * 41

		for i in range(num_staves):
			var ang := i * (TAU / num_staves)
			var is_top_spawn := absf(sin(ang) - 1.0) < 0.28  # Wide safe top arc
			for seg_i in range(4):
				if not is_top_spawn and rng.randf() < 0.10:
					continue
				var seg_len := length / 4.0 + 0.08
				var z_pos := -length * 0.5 + (seg_i + 0.5) * (length / 4.0)
				var sx := cos(ang) * radius
				var sy := sin(ang) * radius

				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = Vector3(0.65, stave_w, seg_len)
				cs.shape = bs
				cs.position = Vector3(sx, sy, z_pos)
				cs.rotation.z = ang
				d.add_child(cs)

				var mi := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.65, stave_w, seg_len)
				mi.mesh = bm
				mi.position = Vector3(sx, sy, z_pos)
				mi.rotation.z = ang
				mi.material_override = mat_main if (i + seg_i) % 2 == 0 else mat_alt
				d.add_child(mi)
		return d

	func _physics_process(delta: float) -> void:
		if active:
			rotation.z += roll_speed * delta
