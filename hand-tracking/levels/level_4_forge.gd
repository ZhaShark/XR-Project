extends Node3D
# Level 4 - The Forge: write 火 to light the forge, then 金 to forge the key that opens the gate.

@onready var drawing = $"../HandDrawing"
@onready var cam = $"../XROrigin3D/XRCamera3D"
@onready var ui = $"../UIAnchor"
@onready var gate = $Gate
@onready var key = $Key 

var started = false
var lit = false
var opened = false
var done = false


func _ready():
	$Forge/Fire.hide()
	for torch in $Torches.get_children():
		torch.get_node("Flame").hide()
	key.hide()
	$TheEnd.hide()
	drawing.character_recognized.connect(_on_drawn)


func _process(_delta):
	if not started and cam.global_position.z < -56:
		started = true
		ui.global_transform = $UISpot.global_transform

	if opened and not done and cam.global_position.distance_to($ExitArea.global_position) < 3:
		done = true
		$TheEnd.show()
		print("Game complete")


func _on_drawn(character, pos):
	if not started:
		return
	if character == "火" and not lit:
		lit = true
		shoot_fireball(pos)
	elif character == "金" and lit and not opened:
		opened = true
		forge_key()


func shoot_fireball(from):
	var cast = AudioStreamPlayer3D.new()
	cast.stream = preload("res://Audio/CastAudio.mp3")
	add_child(cast)
	cast.global_position = from
	cast.play()
	cast.finished.connect(cast.queue_free)

	var ball = MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = 0.15
	ball.mesh.height = 0.3
	ball.material_override = $Forge/Fire.material
	add_child(ball)
	ball.global_position = from

	var whoosh = AudioStreamPlayer3D.new()
	whoosh.stream = preload("res://Audio/Fireball.mp3")
	whoosh.unit_size = 15
	ball.add_child(whoosh)
	whoosh.play()
	whoosh.finished.connect(ball.queue_free)

	var t = create_tween()
	t.tween_property(ball, "global_position", $Forge/Fire.global_position, 0.8)
	t.tween_callback(ball.hide)
	t.tween_callback(light_forge)


func light_forge():
	$Forge/Fire.show()
	$Sign.text = "LEVEL 4 · THE FORGE\nWrite 金 to forge a key"
	var t = create_tween()
	for torch in $Torches.get_children():
		t.tween_interval(0.4)
		t.tween_callback(torch.get_node("Flame").show)


func forge_key():
	key.global_position = $Forge/Fire.global_position
	key.show()
	var t = create_tween()
	t.tween_property(key, "global_position", $Gate/Lock.global_position + Vector3(0, 0, 0.2), 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(key, "rotation:z", PI / 2, 0.5)
	t.tween_callback(key.hide)
	t.tween_property(gate, "position:y", gate.position.y + 3.5, 2.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): $Sign.text = "The gate is open!")
