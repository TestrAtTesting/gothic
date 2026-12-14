extends Node2D

signal collided

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _on_area_2d_area_entered(area: Area2D) -> void:
	emit_signal("collided")
	print(true)
	scale.y = 0.2
	##change texture
