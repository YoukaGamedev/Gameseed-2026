extends Control

@onready var menu = $MenuScreen
@onready var settings = $SettingScreen
@onready var credit = $CreditScreen
@onready var title = $TitleScreen
@onready var fade = $FadeLayer
@onready var keyconfig = $KeyConfigScreen
@onready var video_settings = $VideoSettings
@onready var version: Label = $Version

var started = false

func _ready():
	fade_out()
	AudioManager.play_music("bgm")
	
	var versions = ProjectSettings.get_setting("application/config/version")
	version.text = "Version " + str(versions)
	
	var w = get_viewport_rect().size.x
	var h = get_viewport_rect().size.y
	
	menu.visible = true
	settings.visible = true
	credit.visible = true
	title.visible = true
	fade.visible = true
	keyconfig.visible = true
	video_settings.visible = true
	
	# posisi awal
	menu.position = Vector2(0, 0)
	settings.position = Vector2(w, 0)
	credit.position = Vector2(-w, 0)
	keyconfig.position = Vector2(0, h)
	
	# 👉 PENTING: menu disembunyikan dulu
	menu.scale = Vector2(0.8, 0.8)
	menu.modulate.a = 0
	
	title.scale = Vector2(1, 1)
	title.modulate.a = 1
	
	video_settings.position = Vector2(0, h)

# =========================
# 🎬 PRESS ANY BUTTON
# =========================
func _input(event):
	if started:
		return
	
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		if event.pressed:
			started = true
			start_game_transition()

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

# =========================
# 🎬 TITLE → MENU (CINEMATIC)
# =========================
func start_game_transition():
	AudioManager.play("click", "UI")
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	
	# 🔹 TITLE: zoom ke depan + fade out
	t.tween_property(title, "scale", Vector2(2.2, 2.2), 0.5)
	t.parallel().tween_property(title, "modulate:a", 0, 0.5)
	
	# 🔹 MENU: muncul dari belakang
	t.parallel().tween_property(menu, "scale", Vector2(1, 1), 0.5)
	t.parallel().tween_property(menu, "modulate:a", 1, 0.5)
	
	await get_tree().create_timer(0.5).timeout
	title.visible = false
	

# =========================
# ⚙️ SETTINGS
# =========================
func open_settings():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(menu, "position:x", -w, 0.4)
	t.parallel().tween_property(settings, "position:x", 0, 0.4)

func back_to_menu():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(menu, "position:x", 0, 0.4)
	t.parallel().tween_property(settings, "position:x", w, 0.4)

func open_keyconfig():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings naik ke atas
	t.tween_property(settings, "position:y", -h, 0.4)
	
	# keyconfig naik dari bawah ke tengah
	t.parallel().tween_property(keyconfig, "position:y", 0, 0.4)

func open_video_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings naik ke atas
	t.tween_property(settings, "position:y", -h, 0.4)
	
	# video settings naik dari bawah
	t.parallel().tween_property(video_settings, "position:y", 0, 0.4)
	
# =========================
# 🎬 CREDIT
# =========================
func open_credit():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(menu, "position:x", w, 0.4)
	t.parallel().tween_property(credit, "position:x", 0, 0.4)

func back_from_credit():
	var w = get_viewport_rect().size.x
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	t.tween_property(menu, "position:x", 0, 0.4)
	t.parallel().tween_property(credit, "position:x", -w, 0.4)

func back_from_video_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings turun dari atas ke tengah
	t.tween_property(settings, "position:y", 0, 0.4)
	
	# video settings turun ke bawah
	t.parallel().tween_property(video_settings, "position:y", h, 0.4)

func back_to_settings():
	var h = get_viewport_rect().size.y
	
	var t = create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	# settings turun dari atas ke tengah
	t.tween_property(settings, "position:y", 0, 0.4)
	
	# keyconfig turun ke bawah
	t.parallel().tween_property(keyconfig, "position:y", h, 0.4)

# =========================
# 🎮 PLAY GAME (FADE)
# =========================
func play_game():
	fade_in(0.5)
	
	await get_tree().create_timer(0.5).timeout
	
	AudioManager.stop_music()
	LoadingManager.start_loading("res://scenes/gamescene/game_scene.tscn")

# =========================
# 🚪 EXIT GAME (FADE)
# =========================
func exit_game():
	fade_in(0.5)
	
	await get_tree().create_timer(0.5).timeout
	
	get_tree().quit()

# =========================
# 🔘 BUTTON CONNECT
# =========================
func _on_settings_pressed():
	open_settings()

func _on_back_to_menu_pressed():
	back_to_menu()

func _on_credit_pressed():
	open_credit()

func _on_back_from_credit_pressed():
	back_from_credit()

func _on_play_pressed():
	play_game()

func _on_exit_pressed():
	exit_game()

func _on_back_to_settings_pressed() -> void:
	back_to_settings()

func _on_back_to_settings_1_pressed() -> void:
	back_from_video_settings()

func _on_key_config_pressed() -> void:
	open_keyconfig()

func _on_video_settings_pressed() -> void:
	open_video_settings()
