extends AnimationTree

var inventory:=false
var walk:=true
var run:=false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		inventory = !inventory
	if event.is_action_pressed("left") or event.is_action_pressed("right"):
		walk = true
	else:
		walk = false
	if event.is_action_pressed("run"):
		run = true
	else:
		run = false
