extends Node3D

signal interacted

@onready var lever_animation: AnimationPlayer = $LeverAnimation

var is_on := false
var is_disabled := false

func _ready():
	add_to_group("interactable")
	add_to_group("lever")

func interact():
	if is_disabled:
		return 
	
	if is_on:
		lever_animation.play("off") # animasi balik
		is_on = false
	else:
		lever_animation.play("on") # animasi tarik tuas
		is_on = true
	
	emit_signal("interacted")

func set_disabled(value: bool):
	is_disabled = value

func force_off():
	is_on = false
	lever_animation.play("off")

func get_interact_text():
	if is_on:
		return "Deactivate Lever"
	else:
		return "Activate Lever"
