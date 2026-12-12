extends TextureRect

@export var speed_multiplier := 1.0

func _ready() -> void:
	await get_tree().process_frame
	global_position = get_global_mouse_position()
	get_viewport().size_changed.connect(_clamp_to_window)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		global_position += event.relative * speed_multiplier
		_clamp_to_window()

func _clamp_to_window() -> void:
	var vp := get_viewport()
	var inv := vp.get_canvas_transform().affine_inverse()
	var screen := vp.get_visible_rect()
	var tl := inv * screen.position
	var br := inv * screen.end
	
	var max_pos := (br).max(tl)
	global_position = global_position.clamp(tl, max_pos)
