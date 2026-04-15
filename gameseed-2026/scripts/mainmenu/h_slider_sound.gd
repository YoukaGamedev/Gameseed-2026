extends HSlider

func _ready():
	# signal saat nilai berubah
	value_changed.connect(_on_value_changed)

func _on_value_changed(value):
	# play suara setiap digeser
	AudioManager.play("slide", "UI")
