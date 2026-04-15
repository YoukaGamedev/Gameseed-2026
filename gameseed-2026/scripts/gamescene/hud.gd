extends Control

@onready var fade: ColorRect = $FadeLayer

func _ready():
	fade_out()
	#AudioManager.play_music("bgm")
	
	var w = get_viewport_rect().size.x
	var h = get_viewport_rect().size.y
	
	fade.visible = true

func fade_in(duration := 0.5):
	fade.visible = true
	fade.modulate.a = 0
	
	var t = create_tween()
	t.tween_property(fade, "modulate:a", 1, duration)

func fade_out(duration := 0.5):
	var t = create_tween()
	t.tween_property(fade, "modulate:a", 0, duration)
	
	t.tween_callback(func():
		fade.visible = false
	)
