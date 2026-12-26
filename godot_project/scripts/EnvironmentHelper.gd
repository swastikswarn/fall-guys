class_name EnvironmentHelper
extends RefCounted

static var _tex_cache: Dictionary = {}


static func setup_candy_world(parent: Node, slime_y: float = -3.5) -> MeshInstance3D:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.64, 1.0)
	sky_mat.sky_horizon_color = Color(0.70, 0.92, 1.0)
	sky_mat.ground_bottom_color = Color(0.98, 0.30, 0.68)
	sky_mat.ground_horizon_color = Color(0.98, 0.66, 0.88)
	sky_mat.sun_angle_max = 22.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.18
	env.ssao_enabled = true
	env.ssao_intensity = 1.2
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18

	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.48
	sun.light_color = Color(1.0, 0.98, 0.94)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_max_distance = 180.0
	sun.rotation_degrees = Vector3(-48.0, -34.0, 0.0)
	parent.add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.48
	fill.light_color = Color(0.76, 0.88, 1.0)
	fill.rotation_degrees = Vector3(36.0, 145.0, 0.0)
	parent.add_child(fill)

	# Animated Caustic Pink Slime Ocean!
	var slime := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(460.0, 460.0)
	plane.subdivide_width = 24
	plane.subdivide_depth = 24
	slime.mesh = plane
	slime.position = Vector3(0.0, slime_y, -80.0)
	slime.material_override = make_slime_shader_mat()
	parent.add_child(slime)
	return slime


static func make_slime_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode specular_schlick_ggx;

void vertex() {
	float w = sin(VERTEX.x * 0.25 + TIME * 1.8) * cos(VERTEX.z * 0.25 + TIME * 1.4);
	VERTEX.y += w * 0.18;
}

void fragment() {
	vec2 uv = UV * 36.0;
	float wave1 = sin(uv.x + TIME * 1.6) * cos(uv.y - TIME * 1.2);
	float wave2 = sin(uv.x * 1.7 - TIME * 1.1 + uv.y * 1.3);
	float caustic = smoothstep(0.35, 0.95, 0.5 + 0.25 * (wave1 + wave2));
	vec3 base_pink = vec3(0.98, 0.18, 0.58);
	vec3 highlight = vec3(1.0, 0.62, 0.84);
	ALBEDO = mix(base_pink, highlight, caustic * 0.48);
	ROUGHNESS = 0.12;
	CLEARCOAT = 0.9;
	EMISSION = mix(vec3(0.55, 0.08, 0.35), vec3(0.95, 0.32, 0.68), caustic) * 0.42;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


static func make_vinyl_mat(col: Color, rough: float = 0.28, coat: float = 0.48,
		emit_col: Color = Color.BLACK, emit_energy: float = 0.0, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.clearcoat = coat
	m.clearcoat_roughness = 0.15
	if tex != null:
		m.albedo_texture = tex
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit_col
		m.emission_energy_multiplier = emit_energy
	return m


static func get_grid_texture(c1: Color, c2: Color, line_col: Color) -> Texture2D:
	var key := "grid_%s_%s" % [c1.to_html(), c2.to_html()]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var border := x < 4 or y < 4 or x > 123 or y > 123
			var checker := ((x / 64) + (y / 64)) % 2 == 0
			img.set_pixel(x, y, line_col if border else (c1 if checker else c2))
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex


static func get_stripe_texture(c1: Color, c2: Color) -> Texture2D:
	var key := "stripe_%s_%s" % [c1.to_html(), c2.to_html()]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var band := ((x + y) / 32) % 2 == 0
			img.set_pixel(x, y, c1 if band else c2)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex


static func get_checker_texture() -> Texture2D:
	return get_grid_texture(Color.WHITE, Color(0.14, 0.16, 0.26), Color(0.14, 0.16, 0.26))


static func spawn_clouds(parent: Node, positions: Array) -> void:
	var cmat := make_vinyl_mat(Color(0.99, 0.99, 1.0), 0.65, 0.05, Color.WHITE, 0.15)
	for pos in positions:
		var root := Node3D.new()
		root.position = pos
		var puffs := [
			[Vector3(0, 0, 0), 2.1],
			[Vector3(-1.6, -0.2, 0.1), 1.45],
			[Vector3(1.6, -0.15, -0.1), 1.5],
			[Vector3(-0.6, 0.1, 1.0), 1.25],
		]
		for p in puffs:
			var mi := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = p[1]
			sp.height = p[1] * 1.35
			mi.mesh = sp
			mi.position = p[0]
			mi.material_override = cmat
			root.add_child(mi)
		parent.add_child(root)


static func spawn_stadium_decor(parent: Node, z_positions: Array, width: float = 24.0) -> void:
	var ring_cols := [Color(0.08, 0.82, 0.96), Color(0.98, 0.22, 0.56), Color(1.0, 0.82, 0.12)]
	for i in range(z_positions.size()):
		var z: float = z_positions[i]
		var col: Color = ring_cols[i % ring_cols.size()]
		var tor := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = width * 0.68
		tm.outer_radius = width * 0.72
		tor.mesh = tm
		tor.position = Vector3(0, 1.5, z)
		tor.rotation_degrees = Vector3(90, 0, 0)
		tor.material_override = make_vinyl_mat(col, 0.22, 0.6, col, 0.25)
		parent.add_child(tor)

		for side in [-1.0, 1.0]:
			var bal := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 2.2
			sp.height = 4.8
			bal.mesh = sp
			bal.position = Vector3(side * (width * 0.9), 9.0 + (i % 2) * 2.5, z)
			bal.material_override = make_vinyl_mat(ring_cols[(i + 1) % 3], 0.22, 0.65)
			parent.add_child(bal)

	# Distant Candy-Striped Pastel Mountains (like Fall Guys Hit Parade horizon!)
	var m_spots := [
		[Vector3(-75, -4, -30), 28.0, 48.0, Color(0.98, 0.56, 0.76)],
		[Vector3(80, -4, -45), 32.0, 54.0, Color(0.45, 0.88, 0.80)],
		[Vector3(-85, -4, -120), 34.0, 58.0, Color(0.55, 0.84, 0.98)],
		[Vector3(82, -4, -140), 30.0, 52.0, Color(0.98, 0.64, 0.82)],
		[Vector3(-45, -4, -245), 36.0, 62.0, Color(0.45, 0.88, 0.80)],
		[Vector3(48, -4, -255), 38.0, 66.0, Color(0.98, 0.56, 0.76)],
	]
	for m in m_spots:
		var m_root := Node3D.new()
		m_root.position = m[0]
		var body := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = m[1] * 0.22
		cm.bottom_radius = m[1]
		cm.height = m[2]
		cm.radial_segments = 24
		body.mesh = cm
		body.position.y = m[2] * 0.5
		var tex := get_stripe_texture(m[3], Color.WHITE)
		var mat := make_vinyl_mat(Color.WHITE, 0.45, 0.25, Color.BLACK, 0.0, tex)
		mat.uv1_scale = Vector3(1.0, 3.0, 1.0)
		body.material_override = mat
		m_root.add_child(body)

		var cap := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = m[1] * 0.28
		sp.height = m[1] * 0.36
		cap.mesh = sp
		cap.position.y = m[2]
		cap.material_override = make_vinyl_mat(Color(0.98, 0.99, 1.0), 0.4, 0.2)
		m_root.add_child(cap)
		parent.add_child(m_root)


static func add_safety_fence(parent: Node, pos: Vector3, length: float, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var fence := StaticBody3D.new()
	fence.position = pos
	fence.rotation_degrees = rot_deg

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.45, 1.6, length)
	col.shape = bs
	col.position.y = 0.8
	fence.add_child(col)

	var post_mat := make_vinyl_mat(Color(1.0, 0.62, 0.12), 0.26, 0.5)
	var rail_mat := make_vinyl_mat(Color(0.08, 0.82, 0.96), 0.26, 0.5)
	var count := maxi(2, int(length / 3.5))
	for i in range(count + 1):
		var pz := -length * 0.5 + i * (length / count)
		var p := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.16
		pm.bottom_radius = 0.18
		pm.height = 1.6
		p.mesh = pm
		p.position = Vector3(0, 0.8, pz)
		p.material_override = post_mat
		fence.add_child(p)

	for ry in [0.55, 1.15, 1.55]:
		var r := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.08
		rm.bottom_radius = 0.08
		rm.height = length
		r.mesh = rm
		r.rotation_degrees = Vector3(90, 0, 0)
		r.position = Vector3(0, ry, 0)
		r.material_override = rail_mat if ry < 1.4 else post_mat
		fence.add_child(r)

	parent.add_child(fence)


static func add_donut_bumper(parent: Node, pos: Vector3, col: Color) -> void:
	var area := Area3D.new()
	area.position = pos
	area.collision_mask = 2

	var body := StaticBody3D.new()
	area.add_child(body)
	var bcol := CollisionShape3D.new()
	var bcs := CylinderShape3D.new()
	bcs.radius = 0.95
	bcs.height = 3.2
	bcol.shape = bcs
	bcol.position.y = 1.6
	body.add_child(bcol)

	var acol := CollisionShape3D.new()
	var acs := CylinderShape3D.new()
	acs.radius = 1.15
	acs.height = 3.2
	acol.shape = acs
	acol.position.y = 1.6
	area.add_child(acol)

	# 4 Stacked Glossy Inflatable Donut Rings (matching Hit Parade reference!)
	var d_mat := make_vinyl_mat(col, 0.18, 0.72)
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.25
	pm.bottom_radius = 0.55
	pm.height = 3.2
	pole.mesh = pm
	pole.position.y = 1.6
	pole.material_override = make_vinyl_mat(Color(0.92, 0.94, 0.98), 0.25, 0.5)
	area.add_child(pole)

	for i in range(4):
		var tor := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.34
		tm.outer_radius = 1.02
		tor.mesh = tm
		tor.position.y = 0.55 + i * 0.72
		tor.scale = Vector3(1.0, 1.35, 1.0)
		tor.material_override = d_mat
		area.add_child(tor)

	area.body_entered.connect(func(hit_body: Node3D) -> void:
		if hit_body.has_method("apply_knockback"):
			var push := (hit_body.global_position - pos)
			push.y = 0
			hit_body.apply_knockback(push.normalized() * 12.5 + Vector3(0, 6.2, 0))
	)
	parent.add_child(area)


static func add_styled_deck(parent: Node, pos: Vector3, size: Vector3, top_col: Color,
		trim_col: Color = Color.WHITE, with_rails: bool = true, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = rot_deg
	var col_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	col_shape.shape = box_shape
	body.add_child(col_shape)

	# Glossy patterned top deck
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var tex := get_grid_texture(top_col, top_col.lightened(0.12), trim_col)
	var mat := make_vinyl_mat(Color.WHITE, 0.26, 0.52, Color.BLACK, 0.0, tex)
	mat.uv1_scale = Vector3(maxf(1.0, size.x * 0.25), maxf(1.0, size.z * 0.25), 1.0)
	mi.material_override = mat
	body.add_child(mi)

	# Thick contrasting under-chassis rim (gives toy inflatable depth!)
	var rim := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(size.x + 0.35, size.y * 0.55, size.z + 0.35)
	rim.mesh = rm
	rim.position.y = -size.y * 0.24
	rim.material_override = make_vinyl_mat(Color(0.32, 0.16, 0.68), 0.32, 0.4)
	body.add_child(rim)

	# Optional rounded inflatable side bolsters!
	if with_rails:
		var rail_mat := make_vinyl_mat(trim_col, 0.24, 0.55)
		for sx in [-size.x * 0.5, size.x * 0.5]:
			var rail := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			cap.radius = 0.34
			cap.height = size.z + 0.4
			rail.mesh = cap
			rail.rotation_degrees = Vector3(90, 0, 0)
			rail.position = Vector3(sx, size.y * 0.5 + 0.18, 0)
			rail.material_override = rail_mat
			body.add_child(rail)

			var rcol := CollisionShape3D.new()
			var rbs := BoxShape3D.new()
			rbs.size = Vector3(0.68, 0.68, size.z)
			rcol.shape = rbs
			rcol.position = Vector3(sx, size.y * 0.5 + 0.18, 0)
			body.add_child(rcol)

	parent.add_child(body)
	return body


static func add_box_platform(parent: Node, pos: Vector3, size: Vector3, color: Color,
		rot_deg: Vector3 = Vector3.ZERO, tex: Texture2D = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = rot_deg
	var col_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	col_shape.shape = box_shape
	body.add_child(col_shape)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var mat := make_vinyl_mat(Color.WHITE if tex != null else color, 0.28, 0.5, Color.BLACK, 0.0, tex)
	if tex != null:
		mat.uv1_scale = Vector3(maxf(1.0, size.x * 0.4), maxf(1.0, size.z * 0.4), 1.0)
	mi.material_override = mat
	body.add_child(mi)
	parent.add_child(body)
	return body


static func add_cylinder_platform(parent: Node, pos: Vector3, radius: float, height: float,
		color: Color, sides: int = 32) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var col_shape := CollisionShape3D.new()
	var cyl_shape := CylinderShape3D.new()
	cyl_shape.radius = radius
	cyl_shape.height = height
	col_shape.shape = cyl_shape
	body.add_child(col_shape)

	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = sides
	mi.mesh = cm
	mi.material_override = make_vinyl_mat(color)
	body.add_child(mi)
	parent.add_child(body)
	return body
