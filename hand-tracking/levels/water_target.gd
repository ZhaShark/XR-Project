extends Area3D

signal hit


func destroy_by_water():
	hit.emit()
