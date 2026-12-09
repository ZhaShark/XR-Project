
extends Node3D

@export var xr_origin: XROrigin3D
@export var teleport_marker: MeshInstance3D

@export var max_distance: float = 5.0
@export var floor_collision_mask: int = 1
@export var pinch_distance: float = 0.025

# Marker smoothing
@export var marker_smoothness: float = 12.0

var teleport_position: Vector3
var can_teleport: bool = false
var was_pinching: bool = false


func _ready():
	if teleport_marker:
		teleport_marker.hide()


func _process(_delta):
	if xr_origin == null or teleport_marker == null:
		return

	# LEFT HAND: Pointing
	var left_tracker = XRServer.get_tracker(
		"/user/hand_tracker/left"
	) as XRHandTracker

	# RIGHT HAND: Teleport pinch
	var right_tracker = XRServer.get_tracker(
		"/user/hand_tracker/right"
	) as XRHandTracker

	if left_tracker == null or not left_tracker.has_tracking_data:
		teleport_marker.hide()
		can_teleport = false
		was_pinching = false
		return

	# Get left index finger joints
	var index_tip = left_tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP
	)

	var index_base = left_tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_INDEX_FINGER_METACARPAL
	)

	# Convert to world positions
	var finger_position = xr_origin.to_global(index_tip.origin)
	var base_position = xr_origin.to_global(index_base.origin)

	# Calculate pointing direction
	var direction = (finger_position - base_position).normalized()

	# Raycast from left index finger
	var ray_end = finger_position + direction * max_distance

	var query = PhysicsRayQueryParameters3D.create(
		finger_position,
		ray_end
	)

	query.collision_mask = floor_collision_mask

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	# Check floor collision
	if result.is_empty():
		teleport_marker.hide()
		can_teleport = false

	elif result.normal.dot(Vector3.UP) < 0.7:
		teleport_marker.hide()
		can_teleport = false

	else:
		can_teleport = true
		teleport_position = result.position

		# Smooth marker movement
		teleport_marker.show()

		var target_position = teleport_position + Vector3.UP * 0.01

		var smooth_amount = 1.0 - exp(
			-marker_smoothness * get_process_delta_time()
		)

		teleport_marker.global_position = teleport_marker.global_position.lerp(
			target_position,
			smooth_amount
		)

	# RIGHT HAND: Thumb + middle finger pinch
	if right_tracker == null or not right_tracker.has_tracking_data:
		was_pinching = false
		return

	var thumb = right_tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_THUMB_TIP
	)

	var middle = right_tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_TIP
	)

	var thumb_position = xr_origin.to_global(thumb.origin)
	var middle_position = xr_origin.to_global(middle.origin)

	var distance = thumb_position.distance_to(middle_position)
	var pinching = distance < pinch_distance

	# Teleport when pinch starts
	if pinching and not was_pinching:
		if can_teleport:
			teleport()

	was_pinching = pinching


func teleport():
	if not can_teleport:
		return

	var camera = xr_origin.get_node_or_null("XRCamera3D")

	if camera == null:
		print("XR Camera not found")
		return

	# Preserve camera horizontal position
	var camera_offset = camera.global_position - xr_origin.global_position

	xr_origin.global_position = (
		teleport_position
		- Vector3(camera_offset.x, 0, camera_offset.z)
	)

	print("Teleported to: ", teleport_position)

	teleport_marker.hide()
	can_teleport = false
