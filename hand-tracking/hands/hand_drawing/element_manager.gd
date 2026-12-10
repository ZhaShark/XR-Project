
extends Node3D

@export var xr_camera: XRCamera3D
@export var xr_origin: XROrigin3D
@export var hand_drawing: Node3D
@export var water_ball_scene: PackedScene
@export var fire_ball_scene: PackedScene

@export var spawn_distance: float = 1.2
@export var open_hand_ratio_threshold: float = 0.80
@export var shoot_cooldown: float = 0.5

var current_element: Node3D
var current_character: String = ""

var float_time: float = 0.0
var base_position: Vector3

var was_hand_open: bool = false
var shoot_cooldown_timer: float = 0.0


func _ready():

	if hand_drawing != null:

		hand_drawing.connect(
			"character_recognized",
			spawn_element
		)

		hand_drawing.connect(
			"drawing_cleared",
			clear_element
		)


func _process(delta):

	if is_instance_valid(current_element):

		float_time += delta

		current_element.rotate_y(delta * 0.8)

		current_element.global_position = (
			base_position
			+ Vector3(
				0,
				sin(float_time * 2.0) * 0.04,
				0
			)
		)

	if shoot_cooldown_timer > 0.0:
		shoot_cooldown_timer -= delta

	check_left_hand_open()


func finger_extension_ratio(
	tracker: XRHandTracker,
	base_joint: int,
	proximal_joint: int,
	intermediate_joint: int,
	distal_joint: int,
	tip_joint: int
) -> float:

	var p0 = tracker.get_hand_joint_transform(base_joint).origin
	var p1 = tracker.get_hand_joint_transform(proximal_joint).origin
	var p2 = tracker.get_hand_joint_transform(intermediate_joint).origin
	var p3 = tracker.get_hand_joint_transform(distal_joint).origin
	var p4 = tracker.get_hand_joint_transform(tip_joint).origin

	var total_length = (
		p0.distance_to(p1)
		+ p1.distance_to(p2)
		+ p2.distance_to(p3)
		+ p3.distance_to(p4)
	)

	if total_length <= 0.0001:
		return 0.0

	return p0.distance_to(p4) / total_length


func check_left_hand_open():

	var tracker = XRServer.get_tracker(
		"/user/hand_tracker/left"
	) as XRHandTracker

	if tracker == null or not tracker.has_tracking_data:
		was_hand_open = false
		return

	var index_ratio = finger_extension_ratio(
		tracker,
		XRHandTracker.HAND_JOINT_INDEX_FINGER_METACARPAL,
		XRHandTracker.HAND_JOINT_INDEX_FINGER_PHALANX_PROXIMAL,
		XRHandTracker.HAND_JOINT_INDEX_FINGER_PHALANX_INTERMEDIATE,
		XRHandTracker.HAND_JOINT_INDEX_FINGER_PHALANX_DISTAL,
		XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP
	)

	var middle_ratio = finger_extension_ratio(
		tracker,
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_METACARPAL,
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_PHALANX_PROXIMAL,
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_PHALANX_INTERMEDIATE,
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_PHALANX_DISTAL,
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_TIP
	)

	var ring_ratio = finger_extension_ratio(
		tracker,
		XRHandTracker.HAND_JOINT_RING_FINGER_METACARPAL,
		XRHandTracker.HAND_JOINT_RING_FINGER_PHALANX_PROXIMAL,
		XRHandTracker.HAND_JOINT_RING_FINGER_PHALANX_INTERMEDIATE,
		XRHandTracker.HAND_JOINT_RING_FINGER_PHALANX_DISTAL,
		XRHandTracker.HAND_JOINT_RING_FINGER_TIP
	)

	var pinky_ratio = finger_extension_ratio(
		tracker,
		XRHandTracker.HAND_JOINT_PINKY_FINGER_METACARPAL,
		XRHandTracker.HAND_JOINT_PINKY_FINGER_PHALANX_PROXIMAL,
		XRHandTracker.HAND_JOINT_PINKY_FINGER_PHALANX_INTERMEDIATE,
		XRHandTracker.HAND_JOINT_PINKY_FINGER_PHALANX_DISTAL,
		XRHandTracker.HAND_JOINT_PINKY_FINGER_TIP
	)

	var extended_fingers = 0

	if index_ratio > open_hand_ratio_threshold:
		extended_fingers += 1

	if middle_ratio > open_hand_ratio_threshold:
		extended_fingers += 1

	if ring_ratio > open_hand_ratio_threshold:
		extended_fingers += 1

	if pinky_ratio > open_hand_ratio_threshold:
		extended_fingers += 1

	var is_open = extended_fingers >= 3

	if is_open and not was_hand_open:

		print("LEFT HAND OPEN")
		print("Extended fingers: ", extended_fingers)
		print("Current element: ", current_character)

		if current_character == "水" or current_character == "火":

			if shoot_cooldown_timer <= 0.0:

				var palm = tracker.get_hand_joint_transform(
					XRHandTracker.HAND_JOINT_PALM
				).origin

				var palm_position = xr_origin.to_global(palm)

				if current_character == "水":
					shoot_water_ball(palm_position)

				elif current_character == "火":
					shoot_fire_ball(palm_position)

				shoot_cooldown_timer = shoot_cooldown

	was_hand_open = is_open


func shoot_water_ball(hand_position: Vector3):

	if water_ball_scene == null:
		print("WaterBall scene is not assigned!")
		return

	if xr_camera == null:
		return

	var direction = (
		-xr_camera.global_transform.basis.z
	).normalized()

	var water_ball = water_ball_scene.instantiate() as Area3D

	if water_ball == null:
		return

	add_child(water_ball)

	water_ball.call(
		"launch",
		hand_position + direction * 0.12,
		direction
	)

	print("WATER BALL SHOT!")


func shoot_fire_ball(hand_position: Vector3):

	if fire_ball_scene == null:
		print("FireEffects scene is not assigned!")
		return

	if xr_camera == null:
		return

	var direction = (
		-xr_camera.global_transform.basis.z
	).normalized()

	var fire_ball = fire_ball_scene.instantiate() as Area3D

	if fire_ball == null:
		return

	add_child(fire_ball)

	fire_ball.call(
		"launch",
		hand_position + direction * 0.12,
		direction
	)

	print("FIRE BALL SHOT!")


func spawn_element(
	character: String,
	spawn_position: Vector3
):

	if xr_camera == null:
		return

	current_character = character
	was_hand_open = false

	if is_instance_valid(current_element):
		current_element.queue_free()

	current_element = Node3D.new()
	add_child(current_element)

	current_element.global_position = spawn_position

	match character:

		"金":
			create_metal()

		"木":
			create_wood()

		"水":
			create_water()

		"火":
			create_fire()

		"土":
			create_earth()

	base_position = current_element.global_position
	float_time = 0.0

	play_spawn_animation()

	print("Element spawned: ", character)


func add_mesh(
	mesh: Mesh,
	color: Color,
	pos: Vector3,
	metallic: float = 0.0
):

	var instance = MeshInstance3D.new()
	instance.mesh = mesh

	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.35

	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.3

	instance.material_override = material

	current_element.add_child(instance)
	instance.position = pos

	return instance


func create_metal():

	for i in range(5):

		var mesh = CylinderMesh.new()

		mesh.top_radius = 0.0
		mesh.bottom_radius = 0.045
		mesh.height = 0.22
		mesh.radial_segments = 6

		var angle = i * TAU / 5.0

		var crystal = add_visual_mesh(
			mesh,
			Vector3(
				cos(angle) * 0.055,
				0.0,
				sin(angle) * 0.055
			),
			Vector3.ONE,
			Color.GOLD,
			0.85,
			0.25,
			0.3
		)

		crystal.rotation.z = sin(angle) * 0.4
		crystal.rotation.x = cos(angle) * 0.4

	create_particles(
		Color.GOLD, 40, 1.5,
		Vector3.UP, Vector3.ZERO,
		180.0, 0.12, 0.006
	)


func create_wood():

	var trunk = CylinderMesh.new()
	trunk.top_radius = 0.018
	trunk.bottom_radius = 0.035
	trunk.height = 0.18
	trunk.radial_segments = 8

	add_visual_mesh(
		trunk,
		Vector3(0, -0.07, 0),
		Vector3.ONE,
		Color("#79502B")
	)

	var leaf_colors = [
		Color("#15803D"),
		Color("#22C55E"),
		Color("#4ADE80")
	]

	for i in range(7):

		var leaves = SphereMesh.new()

		leaves.radius = 0.075
		leaves.height = 0.15
		leaves.radial_segments = 8
		leaves.rings = 4

		var angle = i * TAU / 7.0

		add_visual_mesh(
			leaves,
			Vector3(
				cos(angle) * 0.055,
				0.055 + (i % 3) * 0.025,
				sin(angle) * 0.055
			),
			Vector3.ONE,
			leaf_colors[i % 3]
		)

	create_particles(
		Color.LIME_GREEN, 35, 2.0,
		Vector3.UP, Vector3(0, -0.08, 0),
		120.0, 0.15, 0.008
	)


func create_water():

	var sphere = SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22

	var water = add_visual_mesh(
		sphere,
		Vector3.ZERO,
		Vector3.ONE,
		Color("#159FE8"),
		0.15,
		0.1,
		0.2
	)

	var material = water.material_override as StandardMaterial3D

	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.08, 0.65, 1.0, 0.65)

	for i in range(8):

		var droplet = SphereMesh.new()
		droplet.radius = 0.018
		droplet.height = 0.036

		var angle = i * TAU / 8.0

		add_visual_mesh(
			droplet,
			Vector3(
				cos(angle) * 0.17,
				sin(angle * 2.0) * 0.06,
				sin(angle) * 0.17
			),
			Vector3(0.8, 1.3, 0.8),
			Color.DEEP_SKY_BLUE,
			0.1, 0.15, 0.3
		)

	create_particles(
		Color.DEEP_SKY_BLUE, 50, 1.5,
		Vector3.UP, Vector3(0, -0.15, 0),
		180.0, 0.2, 0.007
	)


func create_fire():

	var colors = [
		Color.ORANGE_RED,
		Color.ORANGE,
		Color.YELLOW
	]

	for i in range(3):

		var flame = SphereMesh.new()

		flame.radius = 0.075 - i * 0.018
		flame.height = flame.radius * 2.0
		flame.radial_segments = 8
		flame.rings = 5

		add_visual_mesh(
			flame,
			Vector3(0, -i * 0.035, 0),
			Vector3(1.0, 2.2, 1.0),
			colors[i],
			0.0, 0.5, 1.5
		)

	create_particles(
		Color.ORANGE_RED, 80, 0.8,
		Vector3.UP, Vector3(0, 0.4, 0),
		25.0, 0.3, 0.009
	)

	create_particles(
		Color.YELLOW, 35, 1.0,
		Vector3.UP, Vector3(0, 0.25, 0),
		35.0, 0.2, 0.005
	)


func create_earth():

	var rock = SphereMesh.new()

	rock.radius = 0.11
	rock.height = 0.22
	rock.radial_segments = 5
	rock.rings = 3

	add_visual_mesh(
		rock,
		Vector3.ZERO,
		Vector3(1.2, 0.85, 1.0),
		Color("#795548"),
		0.0, 0.95
	)

	for i in range(6):

		var fragment = SphereMesh.new()

		fragment.radius = 0.035
		fragment.height = 0.07
		fragment.radial_segments = 5
		fragment.rings = 2

		var angle = i * TAU / 6.0

		var piece = add_visual_mesh(
			fragment,
			Vector3(
				cos(angle) * 0.17,
				sin(angle * 2.0) * 0.06,
				sin(angle) * 0.17
			),
			Vector3(1.2, 0.7, 0.9),
			Color("#A1887F"),
			0.0, 0.9
		)

		piece.rotation = Vector3(
			angle, angle * 0.5, angle
		)

	create_particles(
		Color.SANDY_BROWN, 30, 2.0,
		Vector3.UP, Vector3(0, -0.12, 0),
		180.0, 0.1, 0.012
	)


func play_spawn_animation():

	current_element.scale = Vector3.ONE * 0.01

	var tween = create_tween()

	tween.tween_property(
		current_element,
		"scale",
		Vector3.ONE,
		0.8
	).set_trans(
		Tween.TRANS_BACK
	).set_ease(
		Tween.EASE_OUT
	)


func clear_element():

	current_character = ""
	was_hand_open = false

	if is_instance_valid(current_element):
		current_element.queue_free()
		current_element = null


func create_particles(
	color: Color,
	amount: int,
	lifetime: float,
	direction: Vector3,
	gravity: Vector3,
	spread: float,
	speed: float,
	particle_size: float
):

	var particles = GPUParticles3D.new()

	particles.amount = amount
	particles.lifetime = lifetime
	particles.one_shot = false
	particles.local_coords = true

	var process_material = ParticleProcessMaterial.new()

	process_material.direction = direction
	process_material.gravity = gravity
	process_material.spread = spread

	process_material.initial_velocity_min = speed * 0.5
	process_material.initial_velocity_max = speed

	process_material.scale_min = 0.4
	process_material.scale_max = 1.0

	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process_material.emission_sphere_radius = 0.1

	particles.process_material = process_material

	var mesh = SphereMesh.new()
	mesh.radius = particle_size
	mesh.height = particle_size * 2.0
	mesh.radial_segments = 8
	mesh.rings = 4

	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.5

	mesh.material = material

	particles.draw_pass_1 = mesh

	current_element.add_child(particles)

	particles.emitting = true


func add_visual_mesh(
	mesh: Mesh,
	pos: Vector3,
	mesh_scale: Vector3,
	color: Color,
	metallic: float = 0.0,
	roughness: float = 0.5,
	emission_strength: float = 0.0
) -> MeshInstance3D:

	var instance = MeshInstance3D.new()
	instance.mesh = mesh

	var material = StandardMaterial3D.new()

	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness

	if emission_strength > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_strength

	instance.material_override = material

	instance.position = pos
	instance.scale = mesh_scale

	current_element.add_child(instance)

	return instance
