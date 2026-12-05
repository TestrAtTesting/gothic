extends CharacterBody2D

class_name Player

@export var speed := 300.0
@export var jump_velocity := 200.0
@export var jump_acceleration_speed := 2.0
@export var jump_acceleration_max := 600.0
@export var jump_acceleration_min := 400.0

var interpolated_speed := 0.0
var inventory: Array = []
var selected:= 0
var jump_buffer := -jump_acceleration_min
var is_grounded := true
var ledged := false
var ledget_true := false
var ledged_area: Area2D
@onready var interaction_collider = $Area2D
@onready var ground_raycast = $RayCast2D
@onready var ui = $InventoryUI/SubViewport


func _physics_process(delta: float) -> void:
	if not is_on_floor() && !ledget_true:
		velocity += get_gravity() * delta
		
	if Input.is_action_pressed("jump"):
		jump_buffer = max(jump_buffer-jump_acceleration_speed, -jump_acceleration_max)
		
	if Input.is_action_just_released("jump") and is_on_floor():
		velocity.y = jump_buffer 
		jump_buffer = -jump_acceleration_min

	if Input.is_action_pressed("inventory") and is_on_floor():
		ui.get_parent().show()
		if Input.is_action_just_pressed("inventory_left"):
			selected -=1
			animate_ui(1)
		if Input.is_action_just_pressed("inventory_right"):
			selected +=1
			animate_ui(-1)
			print(1)
		return
		
	if Input.is_action_just_released("inventory"):
		ui.get_parent().hide()
		
	if Input.is_action_just_pressed("mouse_button"):
		create_physical_object()
		
	if Input.is_action_just_pressed("interact") && ledged:
		set_ledged(ledged_area)

	var direction := Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * interpolated_speed
		interpolated_speed = lerp(interpolated_speed, speed, 0.1)
		if Input.is_action_pressed("run"):
			interpolated_speed = lerp(interpolated_speed, speed * 4, 0.015)
	else:
		velocity.x = move_toward(velocity.x, 0, speed / 9)
		interpolated_speed = 0
	#print(interaction_collider.get_overlapping_bodies())
	move_and_slide()


func animate_ui(side: int):
	for node in ui.get_children():
		var tween = get_tree().create_tween()
		tween.tween_property(node, "position", Vector2(node.position.x + 60.0 * side, node.position.y), 0.25)
	await get_tree().create_timer(0.27).timeout
	for node in ui.get_children():
		node.position.x -= 60 * side
		update_data()


func update_data():
	pass##реализовать обновление текстур и размета стаков(стаки добавить)


func create_physical_object():
	var phys_object = PhysicalObject.new()
	phys_object.position = get_global_mouse_position()
	get_tree().root.add_child(phys_object)


func set_mouse_speed(speed: int):
	OS.execute('powershell.exe', ['set-itemProperty',  'hkcu:/Control Panel/Mouse', '-name MouseSensitivity', '-value '+(speed as String)])


func set_ledged(area: Area2D):
	ledged = true
	jump_buffer = 0
	velocity = Vector2.ZERO
	ledget_true = true
	position = area.position


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group('ledge'):
		ledged = true
		ledged_area = area
		print(1)


func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.is_in_group('ledge'):
		ledged = false
		print(0)
