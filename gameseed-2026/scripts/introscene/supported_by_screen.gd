extends Control

@onready var fade: ColorRect = $Fade

func _ready():
	play_intro()


func play_intro():
	# mulai dari hitam
	fade.modulate.a = 1.0
	
	var tween = create_tween()
	
	# fade in (hitam → transparan)
	tween.tween_property(fade, "modulate:a", 0.0, 1.5)
	tween.tween_interval(4.0) # tahan sebentar
	
	# fade out lagi (opsional)
	tween.tween_property(fade, "modulate:a", 1.0, 1.5)
	
	# selesai → bisa pindah scene / lanjut
	tween.tween_callback(_on_intro_finished)

func _input(event):
	if event.is_pressed():
		_on_intro_finished()

func _on_intro_finished():
	print("Intro selesai")
	# contoh:
	get_tree().change_scene_to_file("res://scenes/mainmenu/main_menu_ui.tscn")
