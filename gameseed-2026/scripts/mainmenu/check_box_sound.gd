extends CheckBox

func _ready():
	# connect signal toggle
	toggled.connect(_on_toggled)

func _on_toggled(button_pressed):
	AudioManager.play("check", "UI")
