extends Control

@onready var names: Label = $BG/Box/Names
@onready var names_shadow: Label = $BG/Box/Names/NamesShadow
@onready var text: Label = $BG/Box/Text
@onready var text_shadow: Label = $BG/Box/Text/TextShadow
@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

var index = 0
var typing = false
var full_text = ""
var current_char = 0
var current_dialogue = []


func _ready():
	DialogueManager.register_ui(self)
	hide()

func start_dialogue(data):
	current_dialogue = data
	index = 0
	show()
	show_dialogue()

func show_dialogue():
	if index >= current_dialogue.size():
		hide()
		DialogueManager.stop()
		return
	
	var data = current_dialogue[index]
	var name = data["name"]

	names.text = name + " :"
	names_shadow.text = name + " :"
	names.modulate = get_name_color(name)
	
	full_text = data["text"]
	text.text = ""
	text_shadow.text = ""
	current_char = 0
	
	start_typing()

func get_name_color(name: String) -> Color:
	match name:
		"NPC":
			return Color.ORANGE
		"Player":
			return Color.CYAN
		"Boss":
			return Color.RED
		_:
			return Color.WHITE

func start_typing():
	typing = true
	type_text()

func type_text():
	if current_char < full_text.length():
		var char = full_text[current_char]

		text.text += char
		text_shadow.text += char
		
		# 🔊 suara per huruf (lebih smooth)
		if not audio.playing:
			audio.pitch_scale = randf_range(0.9, 1.1)
			audio.play()
		
		current_char += 1
		
		await get_tree().create_timer(0.03).timeout
		
		if typing:
			type_text()
	else:
		typing = false

func _input(event):
	if event.is_action_pressed("ui_accept"):
		
		if typing:
			text.text = full_text
			text_shadow.text = full_text
			typing = false
		else:
			index += 1
			show_dialogue()
