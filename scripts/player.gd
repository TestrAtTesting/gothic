extends CharacterBody2D

class_name Player

@export var speed := 150.0
@export var jump_velocity := 300.0
@export var jump_velocity_ledge := Vector2(300.0, -300.0)
@export var jump_velocity_x_delta := 7.5
@export var jump_acceleration_speed := 2.0
@export var jump_acceleration_max := 600.0
@export var jump_acceleration_min := 400.0
@export var item_icons: Texture2D

enum State{
	IDLE,
	WALK,
	WALK_STAIRS,
	RUN,
	RUN_STAIRS,
	JUMP,
	FALL,
	LAND,
	SLIDE,
	LEDGE_BLOCK,
	LEDGE_BLOCK_UNCLIMB,
	LEDGE_LINE,
	LEDGE_LADDER,
	INVENTORY,
	PHYSICAL
}
enum Ledge{
	FLOOR,
	LINE,
	LADDER,
	STAIR,
	SLIDE,
	LEDGE_UNCLIMB
}

@onready var climb_raycast = $RayCast2D
@onready var ground_raycast = $RayCast2D2
@onready var wall_raycast = $RayCast2D3
@onready var line_raycast = $RayCast2D4
@onready var pointer = get_node("VirtualPointer")
@onready var action_timer = $Timer
@onready var interaction_collider = $Area2D
@onready var ui = $InventoryUI/SubViewport
@onready var sprite = $Sprite2D
@onready var area = $Area2D

var state:= State.IDLE
var jump_pressed := false
var action_available := true
var jump_direction: int
var look_direction: int

var inventory: Array = []
var selected:= 0

func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			control_idle()
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
		State.WALK:
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
			control_walk()
		State.WALK_STAIRS:
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
			control_walk_stairs()
		State.RUN:
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
			control_run()
		State.RUN_STAIRS:
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
			control_run_stairs()
		State.JUMP:
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
			control_jump(delta)
		State.FALL:
			control_fall(delta)
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
		State.LAND:
			control_land()
			set_collision_mask_value(1, true)
			set_collision_layer_value(1, true)
			set_collision_mask_value(4, false)
			set_collision_layer_value(4, false)
		State.LEDGE_BLOCK:
			set_collision_mask_value(1, false)
			set_collision_layer_value(1, false)
			set_collision_mask_value(4, true)
			set_collision_layer_value(4, true)
			control_ledge_block()
		State.LEDGE_BLOCK_UNCLIMB:
			set_collision_mask_value(1, false)
			set_collision_layer_value(1, false)
			set_collision_mask_value(4, true)
			set_collision_layer_value(4, true)
			control_ledge_block_unclimb()
		State.LEDGE_LINE:
			set_collision_mask_value(1, false)
			set_collision_layer_value(1, false)
			set_collision_mask_value(4, true)
			set_collision_layer_value(4, true)
			control_ledge_line()
		State.LEDGE_LADDER:
			set_collision_mask_value(1, false)
			set_collision_layer_value(1, false)
			set_collision_mask_value(4, true)
			set_collision_layer_value(4, true)
			control_ledge_ladder()
		State.INVENTORY:
			control_inventory()
		State.PHYSICAL:
			control_physical()
	
	move_and_slide()


func control_idle() -> void:	
	velocity.x = lerp(velocity.x, 0.0, 0.2)
	
	if Input.is_action_pressed("left") || Input.is_action_pressed("right"):
		state = State.WALK
		return

	if Input.is_action_just_pressed("jump"):
		jump_pressed = true
		velocity.y = -jump_velocity
		state = State.JUMP
		return
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if Input.is_action_pressed("inventory"):
		ui.get_parent().show()
		action_timer.wait_time = 0.5
		state = State.INVENTORY
		return
	if Input.is_action_just_pressed("mouse_button"):
		pointer.global_position = global_position
		create_physical_object()
		pointer.speed_multiplier = 0.25
		state = State.PHYSICAL
	if !is_on_floor():
		state = State.FALL


func control_walk() -> void:
	var direction := Input.get_axis("left", "right")
	
	velocity.x = lerp(velocity.x, direction * speed, 0.1)
	
	apply_facing()
	
	if ground_raycast.is_colliding():
		var tile = owner.tilemap.get_cell_tile_data(get_tile_location(ground_raycast))
		if tile.get_custom_data("type") == 3:
			jump_direction = tile.get_custom_data("side").x
			print(jump_direction)
			state = State.WALK_STAIRS
	
	if Input.is_action_pressed("jump"):
		jump_pressed = true
		velocity.y = -jump_velocity
		state = State.JUMP
		return
	if Input.is_action_pressed("run"):
		state = State.RUN
		return
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if !(Input.is_action_pressed("left") || Input.is_action_pressed("right")):
		state = State.IDLE
		return
	if !is_on_floor():
		state = State.FALL


func control_run() -> void:
	var direction := Input.get_axis("left", "right")
	
	velocity.x = lerp(velocity.x, direction * speed * 4, 0.015)
	
	if ground_raycast.is_colliding():
		var tile = owner.tilemap.get_cell_tile_data(get_tile_location(ground_raycast))
		if tile.get_custom_data("type") == 3:
			jump_direction = tile.get_custom_data("side").x
			state = State.WALK_STAIRS
	
	apply_facing()
	
	if Input.is_action_pressed("jump"):
		jump_pressed = true
		velocity.y = -jump_velocity
		state = State.JUMP
		return
	if !(Input.is_action_pressed("run")):
		state = State.WALK
		return
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if !(Input.is_action_pressed("left") || Input.is_action_pressed("right")):
		state = State.IDLE
		return
	if !is_on_floor():
		state = State.FALL


func control_jump(delta: float) -> void:
	var direction := Input.get_axis("left", "right")
	
	velocity.x += direction
	velocity.y += get_gravity().y * delta
	
	apply_facing()
	
	if jump_pressed:
		velocity.y -= 7.5
	if Input.is_action_just_released("jump"):
		jump_pressed = false
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if velocity.y > 0.0:
		jump_pressed = false
		state = State.FALL
	
	## make additional jump height until button is not pressed
	## move to fall when velocity.y is positive


func control_fall(delta: float) -> void:
	var direction := Input.get_axis("left", "right")
	
	velocity.x += direction
	velocity.y += get_gravity().y * delta
	
	apply_facing()
	
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if ground_raycast.is_colliding():
		state = State.LAND
	##same as jump but no additional height + player's falling
	##trigger land state on landing


func control_land() -> void:
	state = State.IDLE
	##basically just walk with animation depending on speed
	##y > x -> rollover/landing on knees
	##else -> safe x speed and continue on walking/running


func control_ledge_block() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	if Input.is_action_just_pressed("jump"):
		match direction:
			Vector2.UP:
				var tween = get_tree().create_tween()
				jump_pressed = true
				await tween.tween_property(
					self,
					"global_position",
					Vector2(64 * -jump_direction, -140) + global_position,
					0.75
				).set_ease(Tween.EASE_IN_OUT).finished
				jump_pressed = false
				state = State.IDLE
			Vector2.DOWN:
				state = State.FALL
			Vector2.RIGHT:
				if jump_direction == 1:
					velocity = jump_velocity_ledge
					state = State.JUMP
			Vector2.LEFT:
				if jump_direction == -1:
					velocity = jump_velocity_ledge * Vector2(-1, 1)
					state = State.JUMP


func control_ledge_block_unclimb() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	if Input.is_action_just_pressed("jump"):
		match direction:
			Vector2.UP:
				pass
			Vector2.DOWN:
				state = State.FALL
			Vector2.RIGHT:
				if jump_direction == 1:
					jump_pressed = true
					velocity = jump_velocity_ledge
					state = State.JUMP
			Vector2.LEFT:
				if jump_direction == -1:
					jump_pressed = true
					velocity = jump_velocity_ledge * Vector2(-1, 1)
					state = State.JUMP


func control_ledge_line() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	
	apply_facing()
	
	match direction:
		Vector2.RIGHT:
			velocity.x = speed
		Vector2.LEFT:
			velocity.x = -speed
		Vector2.UP:
			if Input.is_action_just_pressed("jump"):
				velocity = Vector2.UP * jump_velocity
				state = State.JUMP
		Vector2.DOWN:
			if Input.is_action_just_pressed("jump"):
				state = State.FALL
		_: velocity.x = 0.0


func control_ledge_ladder() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction:
		match direction:
			Vector2.UP:
				velocity.y = -speed
			Vector2.DOWN:
				velocity.y = speed
			Vector2.LEFT:
				if Input.is_action_just_pressed("jump"):
					velocity = jump_velocity_ledge * Vector2(-1, 1)# * Vector2.LEFT
					set_collision_mask_value(1, true)
					set_collision_layer_value(1, true)
					set_collision_mask_value(4, false)
					set_collision_layer_value(4, false)
					state = State.JUMP
			Vector2.RIGHT:
				if Input.is_action_just_pressed("jump"):
					set_collision_mask_value(1, true)
					set_collision_layer_value(1, true)
					set_collision_mask_value(4, false)
					set_collision_layer_value(4, false)
					velocity = jump_velocity_ledge
					state = State.JUMP
	else:
		velocity = Vector2.ZERO


func control_inventory() -> void:
	velocity.x = lerp(velocity.x, 0.0, 0.2)
	
	if action_available:
		if Input.is_action_just_pressed("inventory_left"):
			selected -=1
			animate_ui(1)
			action_available = false
			action_timer.start()
			return
		if Input.is_action_just_pressed("inventory_right"):
			selected +=1
			animate_ui(-1)
			action_available = false
			action_timer.start()
			return
	
	if Input.is_action_just_released("inventory"):
		ui.get_parent().hide()
		state = State.IDLE


func control_physical() -> void:
	var _radius = 100
	var offset = pointer.global_position - global_position
	pointer.global_position = global_position + offset.limit_length(_radius)
	
	if Input.is_action_just_released("mouse_button"):
		pointer.speed_multiplier = 1.0
		state = State.IDLE


func control_walk_stairs():
	var direction := Input.get_axis("left", "right")
	var tile = owner.tilemap.get_cell_tile_data(get_tile_location(ground_raycast))
	
	velocity.x = lerp(velocity.x, direction * speed* 0.5, 0.1)
	velocity.y = velocity.x * jump_direction
	
	apply_facing()
	
	if ground_raycast.is_colliding() and tile != null:
		if tile.get_custom_data("type") == 0:
			jump_direction = tile.get_custom_data("side").x
			print(jump_direction)
			state = State.WALK
	
	if Input.is_action_pressed("jump"):
		jump_pressed = true
		velocity.y = -jump_velocity
		state = State.JUMP
		return
	if Input.is_action_pressed("run"):
		state = State.RUN_STAIRS
		return
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if !(Input.is_action_pressed("left") || Input.is_action_pressed("right")):
		state = State.IDLE
		return


func control_run_stairs():
	var direction := Input.get_axis("left", "right")
	var tile = owner.tilemap.get_cell_tile_data(get_tile_location(ground_raycast))
	
	velocity.x = lerp(velocity.x, direction * speed * 0.75, 0.1)
	velocity.y = velocity.x * jump_direction
	
	apply_facing()
		
	if ground_raycast.is_colliding() and tile != null:
		if tile.get_custom_data("type") == 0:
			jump_direction = tile.get_custom_data("side").x
			print(jump_direction)
			state = State.RUN
	
	if Input.is_action_pressed("jump"):
		jump_pressed = true
		velocity.y = -jump_velocity
		state = State.JUMP
		return
	if !(Input.is_action_pressed("run")):
		state = State.WALK_STAIRS
		return
	if Input.is_action_pressed("interact"):
		ledge_behavior()
	if !(Input.is_action_pressed("left") || Input.is_action_pressed("right")):
		state = State.IDLE
		return


func ledge_behavior():
	var destination: Vector2
	var tween = get_tree().create_tween()
	if climb_raycast.is_colliding():
		var cell = get_tile_location(climb_raycast)
		var tile = climb_raycast.get_collider().get_cell_tile_data(cell)
		var type = tile.get_custom_data("type")
		match type:
			Ledge.FLOOR:
				velocity = Vector2.ZERO
				var tile_global: Vector2 = owner.tilemap.to_global(owner.tilemap.map_to_local(cell))
				jump_direction = tile.get_custom_data("side").x
				destination = tile_global - Vector2(20 * -jump_direction, -25)
				state = State.LEDGE_BLOCK
			Ledge.LEDGE_UNCLIMB:
				velocity = Vector2.ZERO
				var tile_global: Vector2 = owner.tilemap.to_global(owner.tilemap.map_to_local(cell))
				jump_direction = tile.get_custom_data("side").x
				destination = tile_global - Vector2(20* -jump_direction, -25)
				state = State.LEDGE_BLOCK_UNCLIMB
			
	if line_raycast.is_colliding():
		var cell = get_tile_location(climb_raycast)
		var tile = climb_raycast.get_collider().get_cell_tile_data(cell)
		var type = tile.get_custom_data("type")
		if type == Ledge.LINE:
			velocity = Vector2.ZERO
			destination = climb_raycast.get_collision_point() - Vector2(0, -64) + Vector2(velocity.x*0.5, 0)
			action_timer.wait_time = 1.0
			state = State.LEDGE_LINE
	if area.has_overlapping_areas():
		if area.get_overlapping_areas()[0].is_in_group("ladder"):
			velocity = Vector2.ZERO
			destination.y = global_position.y
			destination.x = area.get_overlapping_areas()[0].global_position.x + 10
			print(area.get_overlapping_areas()[0])
			action_timer.wait_time = 0.5
			state = State.LEDGE_LADDER
	if destination != Vector2.ZERO:
		tween.tween_property(
			self,
			"global_position",
			destination,
			0.25
		)


func animate_ui(side: int):
	for node in ui.get_children():
		var tween = get_tree().create_tween()
		tween.tween_property(
			node,
			"position",
			Vector2(node.position.x + 60.0 * side, node.position.y),
			0.25
		)
	await get_tree().create_timer(0.27).timeout
	for node in ui.get_children():
		node.position.x -= 60 * side
		update_data()


func update_data() -> void:
	pass

func _item_icon(item) -> Texture2D:
	if item == null:
		return null
	if item is Texture2D:
		return item
	if item is Dictionary:
		return item.get("icon")
	if item is String:
		return item_icons.get(item)
	return null


func create_physical_object():
	var phys_object = PhysicalObject.new(global_position)
	phys_object.global_position = global_position
	get_tree().root.add_child(phys_object)


func _on_timer_timeout() -> void:
	action_available = true


func _on_area_2d_area_entered(area: Area2D) -> void:
	print(area)


func get_tile_location(collider: RayCast2D):
	return collider.get_collider().get_coords_for_body_rid(collider.get_collider_rid())


func apply_facing():
	if velocity.x > 0:
		sprite.flip_h = false
		climb_raycast.position.x = 32
		climb_raycast.scale.x = 1
		look_direction = 1
		return
	if velocity.x < 0:
		sprite.flip_h = true
		climb_raycast.position.x = -32
		climb_raycast.scale.x = -1
		look_direction = -1
