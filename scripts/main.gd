extends Node3D

# Protótipo inicial: mundo procedural leve para validar controles e colisões.

const WORLD_SIZE := 400.0
const GRID_STEPS := 80
const GRID_SPACING := WORLD_SIZE / GRID_STEPS
const TREE_COUNT := 115

var truck: CharacterBody3D
var camera: Camera3D
var speed_label: Label
var vehicle_speed := 0.0
var yaw := 0.0

func _ready() -> void:
	_setup_input()
	_create_environment()
	_create_terrain()
	_create_roads()
	_create_farm()
	_create_trees()
	_create_truck()
	_create_camera()
	_create_hud()

func _setup_input() -> void:
	for action in ["accelerate", "brake", "left", "right"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var keys := {"accelerate": [KEY_W, KEY_UP], "brake": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT]}
	for action in keys:
		for keycode in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)

func _create_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.82)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _height(x: float, z: float) -> float:
	return 1.5 * sin(x * 0.018) * cos(z * 0.014) + 0.65 * sin((x + z) * 0.035)

func _create_terrain() -> void:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	for z in range(GRID_STEPS + 1):
		for x in range(GRID_STEPS + 1):
			var px := -WORLD_SIZE * 0.5 + float(x) * GRID_SPACING
			var pz := -WORLD_SIZE * 0.5 + float(z) * GRID_SPACING
			vertices.append(Vector3(px, _height(px, pz), pz))
	for z in range(GRID_STEPS):
		for x in range(GRID_STEPS):
			var a := z * (GRID_STEPS + 1) + x
			var b := a + 1
			var c := a + GRID_STEPS + 1
			var d := c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.32, 0.43, 0.22)
	material.roughness = 1.0
	mesh.surface_set_material(0, material)
	var terrain := MeshInstance3D.new()
	terrain.mesh = mesh
	add_child(terrain)
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := ConcavePolygonShape3D.new()
	var faces := PackedVector3Array()
	for index in indices:
		faces.append(vertices[index])
	shape.set_faces(faces)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _make_box(parent: Node, item_name: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = item_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	item.material_override = mat
	item.position = pos
	parent.add_child(item)
	return item

func _create_roads() -> void:
	_make_box(self, "BR174_Prototype", Vector3(13, 0.18, WORLD_SIZE), Vector3(0, 0.12, 0), Color(0.16, 0.17, 0.18))
	_make_box(self, "Road_Markings", Vector3(0.22, 0.03, WORLD_SIZE), Vector3(0, 0.23, 0), Color(0.9, 0.83, 0.55))
	var side_road := _make_box(self, "RuralRoad", Vector3(WORLD_SIZE * 0.72, 0.16, 7), Vector3(35, 0.13, 62), Color(0.42, 0.31, 0.2))
	side_road.rotation.y = deg_to_rad(-18)
	var farm_track := _make_box(self, "FarmTrack", Vector3(6, 0.14, 100), Vector3(75, 0.12, -75), Color(0.48, 0.35, 0.21))
	farm_track.rotation.y = deg_to_rad(24)

func _create_farm() -> void:
	var farm := Node3D.new()
	farm.name = "FazendaDemo"
	farm.position = Vector3(75, _height(75, -70), -70)
	add_child(farm)
	_make_box(farm, "Galpao", Vector3(18, 7, 13), Vector3(0, 3.5, 0), Color(0.62, 0.58, 0.48))
	_make_box(farm, "Telhado", Vector3(20, 1, 15), Vector3(0, 7.5, 0), Color(0.35, 0.16, 0.12))
	_make_box(farm, "Silo", Vector3(5, 13, 5), Vector3(15, 6.5, -12), Color(0.68, 0.7, 0.69))
	_make_box(farm, "Pasto", Vector3(48, 0.12, 35), Vector3(-22, 0.08, 22), Color(0.25, 0.39, 0.18))

func _create_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23023
	for i in range(TREE_COUNT):
		var x := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
		var z := rng.randf_range(-WORLD_SIZE * 0.46, WORLD_SIZE * 0.46)
		if absf(x) < 12.0 or (absf(z - 62.0) < 8.0 and x > -100.0 and x < 150.0):
			continue
		var tree := StaticBody3D.new()
		tree.name = "ArvoreColisao"
		tree.position = Vector3(x, _height(x, z), z)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.22
		trunk_mesh.bottom_radius = 0.34
		trunk_mesh.height = 2.8
		trunk.mesh = trunk_mesh
		trunk.position.y = 1.4
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.27, 0.17, 0.1)
		trunk.material_override = bark
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = rng.randf_range(1.4, 2.1)
		crown_mesh.height = crown_mesh.radius * 1.8
		crown.mesh = crown_mesh
		crown.position.y = 3.3
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.12, rng.randf_range(0.25, 0.38), 0.13)
		crown.material_override = leaves
		tree.add_child(crown)
		var collision := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.65
		capsule.height = 3.2
		collision.shape = capsule
		collision.position.y = 1.6
		tree.add_child(collision)

func _create_truck() -> void:
	truck = CharacterBody3D.new()
	truck.name = "PickupBrasileira"
	truck.position = Vector3(3, _height(3, 18), 18)
	add_child(truck)
	var body_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.1, 1.3, 4.3)
	body_shape.shape = box
	body_shape.position.y = 0.65
	truck.add_child(body_shape)
	_make_box(truck, "Chassi", Vector3(2.0, 0.55, 4.2), Vector3(0, 0.85, 0), Color(0.12, 0.24, 0.48))
	_make_box(truck, "Cabine", Vector3(1.85, 1.05, 1.8), Vector3(0, 1.65, -0.55), Color(0.1, 0.32, 0.62))
	_make_box(truck, "Capota", Vector3(1.9, 0.12, 1.95), Vector3(0, 2.23, -0.55), Color(0.08, 0.1, 0.13))
	_make_box(truck, "Cacamba", Vector3(1.85, 0.45, 1.55), Vector3(0, 1.28, 1.35), Color(0.1, 0.27, 0.52))
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.4]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.48
			cylinder.bottom_radius = 0.48
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.58, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.035, 0.035, 0.035)
			wheel.material_override = rubber
			truck.add_child(wheel)

func _create_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.position = Vector3(0, 6, 10)
	add_child(camera)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(280, 58)
	layer.add_child(panel)
	speed_label = Label.new()
	speed_label.text = "COMODORO MT  |  0 km/h"
	speed_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(speed_label)
	var hint := Label.new()
	hint.text = "WASD / setas ou controles na tela"
	hint.position = Vector2(18, 82)
	layer.add_child(hint)
	_add_touch_button(layer, "▲", "accelerate", Vector2(-112, -190))
	_add_touch_button(layer, "▼", "brake", Vector2(-112, -105))
	_add_touch_button(layer, "◀", "left", Vector2(22, -105))
	_add_touch_button(layer, "▶", "right", Vector2(156, -105))

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, offset: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(86, 76)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 28)
	layer.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.mouse_exited.connect(func():
		if Input.is_action_pressed(action):
			Input.action_release(action)
	)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(truck):
		return
	var forward_input := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	var steer_input := Input.get_action_strength("right") - Input.get_action_strength("left")
	vehicle_speed = move_toward(vehicle_speed, forward_input * 19.0, (8.0 if forward_input != 0.0 else 5.5) * delta)
	yaw -= steer_input * delta * clampf(absf(vehicle_speed) / 5.0, 0.15, 1.0) * signf(vehicle_speed if vehicle_speed != 0.0 else 1.0)
	truck.rotation.y = yaw
	var forward := -truck.global_transform.basis.z
	truck.velocity.x = forward.x * vehicle_speed
	truck.velocity.z = forward.z * vehicle_speed
	truck.velocity.y -= 9.8 * delta
	truck.move_and_slide()
	var ground := _height(truck.position.x, truck.position.z)
	if truck.position.y < ground:
		truck.position.y = ground
		truck.velocity.y = 0.0
	camera.global_position = camera.global_position.lerp(truck.global_position + truck.global_transform.basis * Vector3(0, 5.5, 10), delta * 4.0)
	camera.look_at(truck.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	if speed_label:
		speed_label.text = "COMODORO MT  |  %d km/h" % int(absf(vehicle_speed) * 3.6)
