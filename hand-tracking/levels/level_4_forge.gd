extends Node3D
# Level 4 - The Forge: write 火 to light the forge, then 金 to forge a key that opens the gate.

@export var fireball_hit_audio: AudioStream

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
	for torch in $Torches.get_children():
		torch.get_node("Flame").hide()

	key.hide()
	$TheEnd.hide()
	if fireball_hit_audio == null:
		fireball_hit_audio = preload("res://Audio/CastAudio.mp3")

	drawing.character_recognized.connect(_on_drawn)
	$Forge/FireTarget.hit.connect(light_forge)
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node):
	if node.scene_file_path == "res://FireEffect.tscn":
		fireball_sounds.call_deferred(node)


func fireball_sounds(ball):
	if not is_instance_valid(ball):
		return
	var whoosh = AudioStreamPlayer3D.new()
	whoosh.stream = preload("res://Audio/Fireball.mp3")
	whoosh.unit_size = 15
	ball.add_child(whoosh)
	whoosh.play()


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

	elif character == "金" and lit and not opened:
		opened = true
		forge_key()


func light_forge():
	var hit_sound = AudioStreamPlayer3D.new()
	hit_sound.stream = fireball_hit_audio
	hit_sound.unit_size = 15
	add_child(hit_sound)

	hit_sound.global_position = $Forge.global_position
	hit_sound.play()
	hit_sound.finished.connect(hit_sound.queue_free)

	$Sign.text = "LEVEL 4 · THE FORGE\nWrite 金 to forge a key"

	var t = create_tween()

	for torch in $Torches.get_children():
		t.tween_interval(0.4)
		t.tween_callback(torch.get_node("Flame").show)

func forge_key():
	key.global_position = $Forge.global_position
	key.show()

	var t = create_tween()

	t.tween_property(
		key,
		"global_position",
		$Gate/Lock.global_position + Vector3(0, 0, 0.2),
		2.0
	).set_trans(Tween.TRANS_SINE)

	t.tween_property(key, "rotation:z", PI / 2, 0.5)
	t.tween_callback(key.hide)

	t.tween_property(
		gate,
		"position:y",
		gate.position.y + 3.5,
		2.0
	).set_trans(Tween.TRANS_SINE)

	t.tween_callback(func():
		$Sign.text = "The gate is open!"
	)
