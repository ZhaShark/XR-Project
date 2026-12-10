extends Area3D

@export var speed: float = 5.0
@export var lifetime: float = 3.0
@export var collision_delay: float = 0.15

var direction: Vector3 = Vector3.FORWARD
var timer: float = 0.0
var collision_timer: float = 0.0


func _ready():

	# Fireball material
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.25, 0.0)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.15, 0.0)
	material.emission_energy_multiplier = 2.0

	$FireShape.material_override = material

	# Fire particles
	var particles = $FireEffects
	particles.amount = 20
	particles.lifetime = 0.4
	particles.emitting = true
	particles.local_coords = false

	var particle_material = ParticleProcessMaterial.new()
	particle_material.direction = Vector3(0, 0, 1)
	particle_material.spread = 30.0
	particle_material.initial_velocity_min = 0.2
	particle_material.initial_velocity_max = 0.7
	particle_material.gravity = Vector3.ZERO

	particles.process_material = particle_material

	var particle_mesh = SphereMesh.new()
	particle_mesh.radius = 0.025
	particle_mesh.height = 0.05

	var particle_colour = StandardMaterial3D.new()
	particle_colour.albedo_color = Color(1.0, 0.4, 0.05)
	particle_colour.emission_enabled = true
	particle_colour.emission = Color(1.0, 0.2, 0.0)
	particle_colour.emission_energy_multiplier = 2.0
	
	particle_mesh.material = particle_colour
	particles.draw_pass_1 = particle_mesh

	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func launch(start_position: Vector3, aim_direction: Vector3):

	global_position = start_position
	direction = aim_direction.normalized()

	timer = 0.0
	collision_timer = 0.0


func _physics_process(delta):

	global_position += direction * speed * delta

	timer += delta
	collision_timer += delta

	if timer >= lifetime:
		queue_free()


func _on_body_entered(body: Node3D):

	if collision_timer < collision_delay:
		return

	if body.is_in_group("fire_target"):
		body.emit_signal("hit")
		queue_free()


func _on_area_entered(area: Area3D):

	if collision_timer < collision_delay:
		return

	if area.is_in_group("fire_target"):
		area.emit_signal("hit")
		queue_free()
