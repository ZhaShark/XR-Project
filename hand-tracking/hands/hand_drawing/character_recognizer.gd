
extends RefCounted

class_name CharacterRecognizer


# Convert 3D strokes to 2D
func project_to_2d(
	strokes: Array,
	view_transform: Transform3D
) -> Array:

	var result: Array = []
	var inverse = view_transform.affine_inverse()

	for stroke in strokes:
		var points: Array = []

		for point in stroke:
			var local_point: Vector3 = inverse * point

			points.append(Vector2(
				local_point.x,
				-local_point.y
			))

		result.append(points)

	return result


# Normalize coordinates to 0 - 1
func normalize_strokes(strokes: Array) -> Array:

	var min_x: float = INF
	var min_y: float = INF
	var max_x: float = -INF
	var max_y: float = -INF

	for stroke in strokes:
		for point in stroke:
			min_x = minf(min_x, point.x)
			min_y = minf(min_y, point.y)
			max_x = maxf(max_x, point.x)
			max_y = maxf(max_y, point.y)

	if min_x == INF:
		return []

	var width = max_x - min_x
	var height = max_y - min_y
	var size = maxf(width, height)

	if size < 0.0001:
		return []

	var offset_x = (size - width) / 2.0
	var offset_y = (size - height) / 2.0

	var result: Array = []

	for stroke in strokes:
		var points: Array = []

		for point in stroke:
			points.append(Vector2(
				(point.x - min_x + offset_x) / size,
				(point.y - min_y + offset_y) / size
			))

		result.append(points)

	return result
	
	
func get_templates() -> Dictionary:

	return {
		"金": [
			[Vector2(0.5, 0.05), Vector2(0.3, 0.25), Vector2(0.05, 0.4)],
			[Vector2(0.5, 0.05), Vector2(0.7, 0.25), Vector2(0.95, 0.4)],
			[Vector2(0.28, 0.35), Vector2(0.72, 0.35)],
			[Vector2(0.15, 0.52), Vector2(0.85, 0.52)],
			[Vector2(0.5, 0.35), Vector2(0.5, 0.95)],
			[Vector2(0.23, 0.65), Vector2(0.35, 0.82)],
			[Vector2(0.77, 0.65), Vector2(0.65, 0.82)],
			[Vector2(0.05, 0.95), Vector2(0.95, 0.95)]
		],

		"木": [
			[Vector2(0.1, 0.35), Vector2(0.9, 0.35)],
			[Vector2(0.5, 0.05), Vector2(0.5, 0.95)],
			[Vector2(0.48, 0.38), Vector2(0.3, 0.65), Vector2(0.05, 0.85)],
			[Vector2(0.52, 0.38), Vector2(0.7, 0.65), Vector2(0.95, 0.85)]
		],

		"水": [
			[Vector2(0.5, 0.05), Vector2(0.5, 0.9), Vector2(0.35, 0.82)],
			[Vector2(0.08, 0.35), Vector2(0.35, 0.35), Vector2(0.25, 0.65), Vector2(0.05, 0.85)],
			[Vector2(0.88, 0.25), Vector2(0.58, 0.48)],
			[Vector2(0.52, 0.35), Vector2(0.7, 0.65), Vector2(0.95, 0.88)]
		],

		"火": [
			[Vector2(0.15, 0.25), Vector2(0.25, 0.48)],
			[Vector2(0.85, 0.22), Vector2(0.68, 0.45)],
			[Vector2(0.5, 0.05), Vector2(0.45, 0.55), Vector2(0.28, 0.78), Vector2(0.05, 0.95)],
			[Vector2(0.47, 0.48), Vector2(0.68, 0.78), Vector2(0.95, 0.95)]
		],

		"土": [
			[Vector2(0.2, 0.35), Vector2(0.8, 0.35)],
			[Vector2(0.5, 0.05), Vector2(0.5, 0.95)],
			[Vector2(0.05, 0.95), Vector2(0.95, 0.95)]
		]
	}
	
func resample_stroke(stroke: Array, count: int = 32) -> Array:

	if stroke.is_empty() or count < 2:
		return []

	var distances: Array = [0.0]
	var total_length: float = 0.0

	for i in range(1, stroke.size()):
		total_length += stroke[i - 1].distance_to(stroke[i])
		distances.append(total_length)

	var result: Array = []

	if total_length < 0.000001:
		for i in range(count):
			result.append(stroke[0])
		return result

	var segment: int = 1

	for i in range(count):

		var target: float = total_length * float(i) / float(count - 1)

		while segment < stroke.size() - 1 and distances[segment] < target:
			segment += 1

		var start_distance: float = distances[segment - 1]
		var end_distance: float = distances[segment]

		var t: float = 0.0

		if end_distance > start_distance:
			t = (target - start_distance) / (end_distance - start_distance)

		var point: Vector2 = stroke[segment - 1].lerp(
			stroke[segment], t
		)

		result.append(point)

	return result

func compare_strokes(a: Array, b: Array) -> float:

	var points_a = resample_stroke(a)
	var points_b = resample_stroke(b)

	if points_a.is_empty() or points_b.is_empty():
		return 1.0

	var distance: float = 0.0

	for i in range(points_a.size()):
		distance += points_a[i].distance_to(points_b[i])

	return distance / float(points_a.size())


func compare_characters(input: Array, template: Array) -> float:

	if input.size() != template.size():
		return INF

	if input.is_empty():
		return INF

	var total_distance: float = 0.0

	for i in range(input.size()):
		total_distance += compare_strokes(
			input[i],
			template[i]
		)

	return total_distance / float(input.size())


func recognize(input: Array) -> Dictionary:

	var templates = get_templates()

	var best_character: String = "Unknown"
	var best_distance: float = INF

	var scores: Dictionary = {}

	for character in templates:

		var template = normalize_strokes(
			templates[character]
		)

		var distance = compare_characters(
			input,
			template
		)

		var score: float = clampf(
			1.0 - distance,
			0.0,
			1.0
		)

		scores[character] = score

		if distance < best_distance:
			best_distance = distance
			best_character = character

	var similarity: float = clampf(
		1.0 - best_distance,
		0.0,
		1.0
	)

	if similarity < 0.75:
		best_character = "Unknown"

	return {
		"character": best_character,
		"similarity": similarity,
		"scores": scores
	}
