extends Node3D

@export var hand_drawing: Node3D
@export var platform: Node3D
@export var raised_position: Node3D
@export var door: Node3D
@export var rise_time: float = 3.0
@export var effect_offset_right: float = 0.35

var solved: bool = false
var last_platform_position: Vector3
@onready var element_manager = $ElementManager


func _ready():
	var xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().use_xr = true
		$StonePlatform/XROrigin3D/XRCamera3D.make_current()

	if hand_drawing:
		hand_drawing.character_recognized.connect(_on_character_recognized)

	last_platform_position = platform.global_position


func _process(_delta):
	var moved = platform.global_position - last_platform_position
	last_platform_position = platform.global_position
	if element_manager and is_instance_valid(element_manager.current_element):
		element_manager.base_position += moved


func _on_character_recognized(character: String, _spawn_position: Vector3):
	_move_effect_to_the_right()
	if solved or character != "土":
		return
	solved = true

	var tween = create_tween()
	tween.tween_property(platform, "global_position", raised_position.global_position, rise_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(0.5)
	tween.tween_property(door, "position:y", door.position.y - 2.2, 1.5)
	tween.tween_callback(func(): print("Level 1 complete"))


func _move_effect_to_the_right():
	if not element_manager or not is_instance_valid(element_manager.current_element):
		return
	var camera: Node3D = $StonePlatform/XROrigin3D/XRCamera3D
	var right: Vector3 = camera.global_basis.x
	right.y = 0
	right = right.normalized()
	element_manager.base_position += right * effect_offset_right
	element_manager.current_element.global_position = element_manager.base_position
