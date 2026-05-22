extends Control

@onready var video = $VideoStreamPlayer

func _ready():
	video.play()
	
	# kalau video selesai → pindah scene
	video.finished.connect(_on_video_finished)

# =========================
# 🎬 VIDEO SELESAI
# =========================
func _on_video_finished():
	go_to_menu()

# =========================
# ⏭️ SKIP (OPSIONAL)
# =========================
func _input(event):
	if event.is_pressed():
		go_to_menu()

# =========================
# 🎮 PINDAH SCENE
# =========================
func go_to_menu():
	get_tree().change_scene_to_file("res://scenes/introscene/supported_by_screen.tscn")
