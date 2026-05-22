extends Area3D

@export var dialogue_id: String
@export var use_interact: bool = true # kalau false = auto trigger

var player_inside = false

func _on_body_entered(body):
	if body.name == "Player":
		player_inside = true
		
		if not use_interact:
			start_dialogue()

func _on_body_exited(body):
	if body.name == "Player":
		player_inside = false

func _process(delta):
	if player_inside and use_interact:
		if Input.is_action_just_pressed("interact"):
			start_dialogue()

func start_dialogue():
	if dialogue_id == "":
		print("Dialogue ID kosong!")
		return
	
	DialogueManager.start(dialogue_id)
	queue_free()
