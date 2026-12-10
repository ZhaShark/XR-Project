extends Node3D
#Teleport across the tree after writing the correct character

@onready var drawing = $"../HandDrawing"
@onready var cam = $"../XROrigin3D/XRCamera3D"
@onready var ui = $"../UIAnchor"
@onready var tree = $Tree
@onready var door = $Exit/Door

var started = false
var solved = false
var done = false


func _ready():
	tree.scale = Vector3.ONE * 0.05
	$Tree/Leaf.collision_layer = 0
	$Tree/Leaf2.collision_layer = 0
	$Tree/Leaf3.collision_layer = 0
	$Hint.hide()
	drawing.character_recognized.connect(_on_drawn)


func _process(_delta):
	if not started and cam.global_position.z < -33:
		started = true
		ui.global_transform = $UISpot.global_transform

	if solved and not done and cam.global_position.distance_to($ExitArea.global_position) < 3:
		done = true
		$Hint.hide()
		create_tween().tween_property(door, "position:y", door.position.y - 2.4, 1.5)
		print("Level 3 complete")


func _on_drawn(character, _pos):
	if not started or solved or character != "木":
		return
	solved = true
	$TreeSound.play()
	var t = create_tween()
	t.tween_property(tree, "scale", Vector3.ONE, 4.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func():
		$Tree/Leaf.collision_layer = 1
		$Tree/Leaf2.collision_layer = 1
		$Tree/Leaf3.collision_layer = 1
		$Hint.show()
	)
