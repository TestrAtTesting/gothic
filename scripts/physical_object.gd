extends RigidBody2D

class_name PhysicalObject

@export var grabbed := true
var mouse_velocity := Vector2.ZERO
var mouse_position : Vector2
var anchor : Vector2
var velocity_buffer := []


func _init(spawn_position: Vector2 = Vector2.ZERO) -> void:
	var collision = CollisionShape2D.new()
	var collision2 = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	var shape2 = RectangleShape2D.new()
	var sprite = Sprite2D.new()
	var area = Area2D.new()
	
	contact_monitor = true
	shape.size = Vector2(50, 50)
	shape2.size = Vector2(50, 50)
	sprite.texture = load("res://icon.svg")
	sprite.scale *= 0.39
	collision.shape = shape
	collision2.shape = shape2
	area.set_collision_layer_value(4, true)
	area.set_collision_mask_value(4, true)
	
	area.add_child(collision2)
	
	set_collision_layer_value(3, true)
	set_collision_layer_value(1, false)
	set_collision_mask_value(3, true)
	set_collision_mask_value(1, false)
	
	add_child(collision)
	add_child(sprite)
	add_child(area)
	
	
	gravity_scale = 0
	lock_rotation = true
	anchor = spawn_position
	mouse_position = spawn_position


func _process(delta: float) -> void:
	if velocity_buffer.size() < 5:
		velocity_buffer.append(mouse_velocity.length())
		return
	velocity_buffer.push_front(mouse_velocity.length())
	velocity_buffer.pop_back()
	linear_velocity = to_local(mouse_position) / delta / 2

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_position = anchor + (mouse_position + event.relative * 0.25 - anchor).limit_length(100)
		mouse_velocity = event.relative * 0.25
	if event.is_action_released("mouse_button") and grabbed:
		grabbed = false
		set_process(false)
		gravity_scale = 1
		freeze = false
		linear_velocity = velocity_buffer.max() * mouse_velocity.normalized() * 30
