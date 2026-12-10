extends Node3D

@onready var drawing = $"../HandDrawing"
@onready var effects = $"../ElementManager"
@onready var cam = $"../XROrigin3D/XRCamera3D"
@onready var ui = $"../UIAnchor"
@onready var pillar = $EarthPillar
@onready var door = $Exit/Door
@onready var hint = $TeleportHint

var solved = false
var done = false


func _ready():
	pillar.collision_layer = 0  
	hint.hide()
	ui.global_transform = $UISpot.global_transform  
	drawing.character_recognized.connect(_on_drawn)


func _process(_delta):
	if solved and not done and cam.global_position.distance_to($ExitArea.global_position) < 3:
		done = true
		hint.hide()
		create_tween().tween_property(door, "position:y", door.position.y - 2.4, 1.5)
		print("Level 1 complete")


func _on_drawn(character, _pos):
	push_effect_right()
	if solved or character != "土":
		return
	solved = true
	$EarthPillar/StoneSound.pitch_scale = 0.58
	$EarthPillar/StoneSound.play()
	var t = create_tween()
	t.tween_property(pillar, "position:y", 3.0, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		pillar.collision_layer = 1
		hint.show()
	)


func push_effect_right():
	if is_instance_valid(effects.current_element):
		var right = cam.global_basis.x
		right.y = 0
		effects.base_position += right.normalized() * 0.35
		effects.current_element.global_position = effects.base_position
