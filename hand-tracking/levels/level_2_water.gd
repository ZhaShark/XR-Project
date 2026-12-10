extends Node3D
# Level 2 - Water: write 水, the water ball hits the water tank, the wheel turns, the bridge drops.

@onready var drawing = $"../HandDrawing"
@onready var cam = $"../XROrigin3D/XRCamera3D"
@onready var ui = $"../UIAnchor"
@onready var bridge = $BridgePivot/Bridge
@onready var door = $Exit/Door

var started = false  # player has come through the doorway
var solved = false
var wheel_on = false
var done = false


func _ready():
	bridge.collision_layer = 0  
	$Waterfall.hide()
	$Water.hide()
	$BridgeHint.hide()
	$WaterTop/WaterTarget.hit.connect(water_hit)
	drawing.character_recognized.connect(_on_drawn)


func _process(delta):
	if not started and cam.global_position.z < -14:
		started = true
		ui.global_transform = $UISpot.global_transform 

	if wheel_on:
		$WaterWheel.rotate_x(-1.2 * delta)

	if wheel_on and not done and cam.global_position.distance_to($ExitArea.global_position) < 3:
		done = true
		$BridgeHint.hide()
		create_tween().tween_property(door, "position:y", door.position.y - 2.4, 1.5)
		print("Level 2 complete")


func _on_drawn(character, pos):
	if not started or solved or character != "水":
		return
	solved = true

	var ball = preload("res://WaterEffects.tscn").instantiate()
	if ball.get_script() == null:
		ball.set_script(preload("res://WaterEffects.gd"))
	var dir = ($WaterTop/WaterTarget.global_position - pos).normalized()
	ball.position = pos + dir * 0.5
	add_child(ball)
	ball.launch(pos + dir * 0.5, dir)

	get_tree().create_timer(4.0).timeout.connect(water_hit)  


func water_hit():
	if wheel_on or not solved:
		return
	wheel_on = true
	$Water.show()
	$Waterfall.show()
	var t = create_tween()
	t.tween_interval(1.0)
	t.tween_property($BridgePivot, "rotation:x", 0.0, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		bridge.collision_layer = 1
		$BridgeHint.show()
	)
