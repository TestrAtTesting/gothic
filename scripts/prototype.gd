extends Node2D

@onready var tilemap = $TileMapLayerPhysical
@onready var character = $CharacterBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _process(delta: float) -> void:
	pass


func _on_area_2d_area_entered(area: Area2D) -> void:
	area.owner.global_position = Vector2.ZERO
	area.owner.velocity = Vector2.ZERO
	print(1)


func _on_button_collided() -> void:
	tilemap.set_cell(Vector2(103, -22), -1, Vector2(1,1))
	tilemap.set_cell(Vector2(103, -21), -1, Vector2(1,1))
	tilemap.set_cell(Vector2(103, -20), -1, Vector2(1,1))
	tilemap.set_cell(Vector2(103, -19), -1, Vector2(1,1))
