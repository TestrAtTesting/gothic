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
