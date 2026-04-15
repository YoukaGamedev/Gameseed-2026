extends Button

func _ready():
	pivot_offset = size / 2
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_pressed)

# Hover → zoom dikit
func _on_mouse_entered():
	AudioManager.play("hover", "UI")
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)

func _on_mouse_exited():
	AudioManager.play("hover", "UI")
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1, 1), 0.1)

# Klik → pop up (zoom in lalu balik)
func _on_pressed():
	AudioManager.play("click", "UI")
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
	
	
