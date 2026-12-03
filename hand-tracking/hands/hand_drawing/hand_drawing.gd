
extends Node3D

@export var xr_origin: XROrigin3D

@export var pinch_start_distance: float = 0.02
@export var pinch_end_distance: float = 0.03
@export var min_point_distance: float = 0.003
@export var stroke_radius: float = 0.003
@export var smoothing_strength: float = 0.45

var smoothed_point: Vector3
var has_smoothed_point: bool = false

@export var recognition_label: Label3D
@export var tutorial_label: Label3D
@export var stroke_guide: Node3D

signal character_recognized(
	character: String,
	spawn_position: Vector3
)
signal drawing_cleared

var element_names: Dictionary = {
	"金": "METAL",
	"木": "WOOD",
	"水": "WATER",
	"火": "FIRE",
	"土": "EARTH"
}

var marker: MeshInstance3D
var stroke_root: Node3D
var drawing: bool = false

var left_save_pressed: bool = false
var left_clear_pressed: bool = false

var strokes: Array = []
var current_stroke: Array = []

var ink_material: StandardMaterial3D

var recognizer = preload(
	"res://hands/hand_drawing/character_recognizer.gd"
).new()

@export var xr_camera: XRCamera3D

var writing_view: Transform3D


func _ready():
	ink_material = StandardMaterial3D.new()
	ink_material.albedo_color = Color.RED
	ink_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	marker = MeshInstance3D.new()

	var sphere = SphereMesh.new()
	sphere.radius = 0.008
	sphere.height = 0.016

	marker.mesh = sphere
	marker.material_override = ink_material
	add_child(marker)
	marker.hide()

	stroke_root = Node3D.new()
	stroke_root.name = "Strokes"
	add_child(stroke_root)


func _process(_delta):
	check_left_hand()
	
	var tracker = XRServer.get_tracker(
		"/user/hand_tracker/right"
	) as XRHandTracker

	if tracker == null or xr_origin == null:
		marker.hide()
		finish_stroke()
		return

	if not tracker.has_tracking_data:
		marker.hide()
		finish_stroke()
		return

	var index_transform = tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP
	)

	var thumb_transform = tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_THUMB_TIP
	)

	var index_pos = xr_origin.to_global(
		index_transform.origin
	)

	var thumb_pos = xr_origin.to_global(
		thumb_transform.origin
	)

	marker.show()
	marker.global_position = index_pos

	var pinch_distance = index_pos.distance_to(thumb_pos)

	if not drawing and pinch_distance < pinch_start_distance:
		start_stroke(index_pos)

	elif drawing and pinch_distance > pinch_end_distance:
		finish_stroke()

	if drawing:
		var filtered_point = smooth_point(index_pos)
		add_point(filtered_point)

func start_stroke(point: Vector3):

	if strokes.is_empty() and xr_camera != null:
		writing_view = xr_camera.global_transform

	has_smoothed_point = false
	point = smooth_point(point)

	drawing = true
	current_stroke = [point]

	if tutorial_label != null:
		tutorial_label.hide()

	print("Start drawing")



func finish_stroke():
	if not drawing:
		return

	drawing = false

	if current_stroke.size() >= 2:
		strokes.append(current_stroke.duplicate())
	else:
		print("Invalid stroke ignored")
		
	current_stroke = []
	print("End drawing. Strokes: ", strokes.size())


func add_point(point: Vector3):
	if current_stroke.is_empty():
		current_stroke.append(point)
		return

	var last_point: Vector3 = current_stroke.back()

	if last_point.distance_to(point) < min_point_distance:
		return

	create_segment(last_point, point)
	current_stroke.append(point)


func create_segment(a: Vector3, b: Vector3):
	var length = a.distance_to(b)

	if length < 0.0001:
		return

	var segment = MeshInstance3D.new()
	var cylinder = CylinderMesh.new()

	cylinder.top_radius = stroke_radius
	cylinder.bottom_radius = stroke_radius
	cylinder.height = length

	segment.mesh = cylinder
	segment.material_override = ink_material

	stroke_root.add_child(segment)
	segment.global_position = (a + b) / 2.0

	var direction = (b - a).normalized()

	segment.global_basis = Basis(
		Quaternion(Vector3.UP, direction)
	)


func clear_drawing():
	finish_stroke()
	if recognition_label != null:
		recognition_label.text = "Ready to write"
		recognition_label.modulate = Color.WHITE

	for child in stroke_root.get_children():
		child.queue_free()

	strokes.clear()
	current_stroke.clear()
	drawing_cleared.emit()
	
	if tutorial_label != null:
		tutorial_label.show()
			
	if stroke_guide != null:
		stroke_guide.show()

func save_drawing():
	finish_stroke()

	if strokes.is_empty():
		print("No strokes to save")
		return

	var json_strokes: Array = []

	for stroke in strokes:
		var points: Array = []

		for point in stroke:
			points.append({
				"x": point.x,
				"y": point.y,
				"z": point.z
			})

		json_strokes.append(points)

	var data = {
		"stroke_count": json_strokes.size(),
		"strokes": json_strokes
	}

	var file = FileAccess.open(
		"user://drawing.json",
		FileAccess.WRITE
	)

	if file == null:
		print("Failed to save drawing")
		return

	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	print("Drawing saved successfully")
	
	recognize_drawing()
	
	
func check_left_hand():
	var tracker = XRServer.get_tracker(
		"/user/hand_tracker/left"
	) as XRHandTracker

	if tracker == null or xr_origin == null:
		return

	if not tracker.has_tracking_data:
		return

	var thumb = tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_THUMB_TIP
	).origin

	var index = tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_INDEX_FINGER_TIP
	).origin

	var middle = tracker.get_hand_joint_transform(
		XRHandTracker.HAND_JOINT_MIDDLE_FINGER_TIP
	).origin

	var save_distance = thumb.distance_to(index)
	var clear_distance = thumb.distance_to(middle)

	# Save gesture
	if save_distance < 0.02 and not left_save_pressed:
		left_save_pressed = true
		if not drawing:
			save_drawing()

	elif save_distance > 0.03:
		left_save_pressed = false

	# Clear gesture
	if clear_distance < 0.02 and not left_clear_pressed:
		left_clear_pressed = true
		if not drawing and save_distance > 0.03:
			clear_drawing()
			print("Drawing cleared")

	elif clear_distance > 0.03:
		left_clear_pressed = false
		

func recognize_drawing():

	if strokes.is_empty():
		return

	if xr_camera == null:
		print("XR Camera is missing")
		return

	var strokes_2d = recognizer.project_to_2d(
		strokes,
		writing_view
	)

	var normalized = recognizer.normalize_strokes(
		strokes_2d
	)

	if normalized.is_empty():
		return

	var result = recognizer.recognize(normalized)
		

	print("========================")
	print("Stroke count: ", normalized.size())
	print("Recognized character: ", result["character"])
	print("Similarity: ", result["similarity"] * 100.0, "%")
	print("All scores: ", result["scores"])
	print("========================")
	
	show_recognition_result(result)

	if result["character"] != "Unknown":
		
		if stroke_guide != null:
			stroke_guide.hide()
		
		var center: Vector3 = get_drawing_center()

		character_recognized.emit(
			result["character"],
			center
		)
		
		fade_drawing()


func show_recognition_result(result: Dictionary):

	if recognition_label == null:
		return

	var character: String = result["character"]
	var similarity: float = result["similarity"] * 100.0

	if character == "Unknown":
		recognition_label.text = "Not recognized\nPlease try again"
		recognition_label.modulate = Color.ORANGE

	else:
		var element: String = element_names.get(character, "")

		recognition_label.text = (
			"Recognition Successful\n"
			+ character + " - " + element
			+ "\nSimilarity: %.1f%%" % similarity
		)

		recognition_label.modulate = Color.LIGHT_GREEN


func get_drawing_center() -> Vector3:

	var min_point = Vector3(INF, INF, INF)
	var max_point = Vector3(-INF, -INF, -INF)
	var point_count: int = 0

	for stroke in strokes:
		for point in stroke:

			min_point = min_point.min(point)
			max_point = max_point.max(point)

			point_count += 1

	if point_count == 0:
		return xr_camera.global_position \
			- xr_camera.global_transform.basis.z * 1.2

	return (min_point + max_point) / 2.0


func fade_drawing():

	for child in stroke_root.get_children():

		if child is MeshInstance3D:

			var mesh_instance = child as MeshInstance3D

			var tween = create_tween()

			tween.tween_property(
				mesh_instance,
				"transparency",
				1.0,
				0.6
			)

			tween.tween_callback(
				mesh_instance.queue_free
			)

	strokes.clear()
	current_stroke.clear()


func smooth_point(raw_point: Vector3) -> Vector3:

	if not has_smoothed_point:
		smoothed_point = raw_point
		has_smoothed_point = true
	else:
		smoothed_point = smoothed_point.lerp(
			raw_point,
			smoothing_strength
		)

	return smoothed_point
