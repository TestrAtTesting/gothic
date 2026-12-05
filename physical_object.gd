extends RigidBody2D

class_name PhysicalObject

@export var grabbed := true
var saved_velocity := Vector2.ZERO
var mouse_velocity := Vector2.ZERO

func _init(grab: bool = true) -> void:
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	var sprite = Sprite2D.new()
	
	shape.size = Vector2(50, 50)
	sprite.texture = load("res://icon.svg")
	sprite.scale *= 0.39
	collision.shape = shape
	add_child(collision)
	add_child(sprite)
	#freeze = true
	gravity_scale = 0
	freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	grabbed = grab
	if !grabbed:
		set_process(false)
		freeze = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position += mouse_velocity


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_velocity = event.relative
	if event.is_action_released("mouse_button") and grabbed:
		grabbed = false
		set_process(false)
		gravity_scale = 1
		freeze = false
		linear_velocity = mouse_velocity * 10
