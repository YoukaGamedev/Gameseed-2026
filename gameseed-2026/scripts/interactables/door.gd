extends Node3D

@onready var door_animation: AnimationPlayer = $DoorAnimation

var is_open := false

func _ready():
	add_to_group("interactable")

func interact():
	if is_open:
		door_animation.play("close")
		is_open = false
	else:
		door_animation.play("open")
		is_open = true

func get_interact_text():
	if is_open:
		return "Close The Door"
	else:
		return "Open The Door"
