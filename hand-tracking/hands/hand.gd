extends XRNode3D

var gesture:String


func _on_hand_pose_detector_pose_started(p_name: String) -> void:
	if has_node("label"):
		$label.text = "gesture"
	pass # Replace with function body.


func _on_hand_pose_detector_pose_ended(p_name: String) -> void:
	if has_node("label"):
		$label.text = "none"
	pass # Replace with function body.
