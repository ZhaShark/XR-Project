
extends Node3D
#Write  水, the ball hits the water, wheel spins, and drawbridge goes down

@onready var drawing = $"../HandDrawing"
@onready var cam = $"../XROrigin3D/XRCamera3D"
@onready var ui = $"../UIAnchor"
@onready var bridge = $BridgePivot/Bridge
@onready var door = $Exit/Door

var started = false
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


func water_hit():
	if wheel_on or not solved:
		return

	wheel_on = true
	$WaterWheel/WheelSound.play()
	$Water.show()
	$Waterfall.show()

	var t = create_tween()
	t.tween_interval(1.0)
	t.tween_property($BridgePivot, "rotation:x", 0.0, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		bridge.collision_layer = 1
		$BridgeHint.show()
	)
