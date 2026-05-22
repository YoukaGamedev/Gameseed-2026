extends Control

@onready var hud: Control = $".."
@onready var pause: Control = $PauseScreen
@onready var settings: Control = $SettingScreen
@onready var keyconfig: Control = $KeyConfigScreen
@onready var video_settings: Control = $VideoSettings
@onready var real_time: Label = $PauseScreen/Pause/RealTime
@onready var resumeButton: Button = $PauseScreen/Pause/VBoxContainer/Resume
@onready var settingsButton: Button = $PauseScreen/Pause/VBoxContainer/Settings
@onready var main_menuButton: Button = $PauseScreen/Pause/VBoxContainer/MainMenu
@onready var exit_gameButton: Button = $PauseScreen/Pause/VBoxContainer/ExitGame

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	var w = get_viewport_rect().size.x
	var h = get_viewport_rect().size.y
	
	settings.visible = true
	keyconfig.visible = true
	video_settings.visible = true
	
	# posisi awal
	settings.position = Vector2(w, 0)
	keyconfig.position = Vector2(0, h)
	video_settings.position = Vector2(0, h)

func _process(delta):
	update_real_time()

func update_real_time():
	var time = Time.get_time_dict_from_system()
	
	var hour = str(time.hour).pad_zeros(2)
	var minute = str(time.minute).pad_zeros(2)
	
	real_time.text = hour + ":" + minute

func _input(event):
	if event.is_action_pressed("ui_cancel"): # ESC default
		
		if get_tree().paused:
			resume_game()
		else:
			pause_game()

func pause_game():
	get_tree().paused = true
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	pause.visible = true
	
	var w = get_viewport_rect().size.x
	
	pause.position = Vector2(w, 0)
	pause.scale = Vector2(0.8, 0.8)
	pause.modulate.a = 0
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	t.tween_property(pause, "position:x", 0, 0.4)
	t.parallel().tween_property(pause, "modulate:a", 1, 0.4)
	t.parallel().tween_property(pause, "scale", Vector2(1,1), 0.4)

func resume_game():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	# slide keluar + fade out
	t.tween_property(pause, "position:x", w, 0.3)
	t.parallel().tween_property(pause, "modulate:a", 0, 0.3)
	
	await t.finished
	
	pause.visible = false
	get_tree().paused = false
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

# =========================
# ⚙️ SETTINGS
# =========================
func open_settings():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(pause, "position:x", -w, 0.4)
	t.parallel().tween_property(settings, "position:x", 0, 0.4)

func open_video_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings naik ke atas
	t.tween_property(settings, "position:y", -h, 0.4)
	
	# video settings naik dari bawah
	t.parallel().tween_property(video_settings, "position:y", 0, 0.4)

func open_keyconfig():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings naik ke atas
	t.tween_property(settings, "position:y", -h, 0.4)
	
	# keyconfig naik dari bawah ke tengah
	t.parallel().tween_property(keyconfig, "position:y", 0, 0.4)

func back_to_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings turun dari atas ke tengah
	t.tween_property(settings, "position:y", 0, 0.4)
	
	# keyconfig turun ke bawah
	t.parallel().tween_property(keyconfig, "position:y", h, 0.4)

func back_from_video_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings turun dari atas ke tengah
	t.tween_property(settings, "position:y", 0, 0.4)
	
	# video settings turun ke bawah
	t.parallel().tween_property(video_settings, "position:y", h, 0.4)

func back_to_pause():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(pause, "position:x", 0, 0.4)
	t.parallel().tween_property(settings, "position:x", w, 0.4)

func exit_game():
	hud.fade_in(0.5)
	
	await get_tree().create_timer(0.5).timeout
	
	get_tree().quit()

func _on_resume_pressed() -> void:
	resume_game()

func _on_settings_pressed() -> void:
	open_settings()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	hud.fade_in(0.5)
	await get_tree().create_timer(0.5).timeout
	LoadingManager.start_loading("res://scenes/mainmenu/main_menu_ui.tscn")

func _on_exit_game_pressed() -> void:
	exit_game()

func _on_back_to_menu_pressed() -> void:
	back_to_pause()

func _on_back_to_settings_pressed() -> void:
	back_to_settings()


func _on_key_config_pressed() -> void:
	open_keyconfig()


func _on_video_settings_pressed() -> void:
	open_video_settings()


func _on_back_to_settings_1_pressed() -> void:
	back_from_video_settings()
