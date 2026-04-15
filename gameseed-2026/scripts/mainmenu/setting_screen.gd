extends Control

@onready var music_slider = $Options/Music/HSlider
@onready var sfx_slider = $Options/SFX/HSlider
@onready var ui_slider = $Options/UISound/HSlider
@onready var ambient_slider = $Options/Ambient/HSlider

@onready var fullscreen_toggle = $Options/Fullscreen/CheckBox

func _ready():
	# set range slider 0 - 100
	music_slider.min_value = 0
	music_slider.max_value = 100
	
	sfx_slider.min_value = 0
	sfx_slider.max_value = 100
	
	ui_slider.min_value = 0
	ui_slider.max_value = 100
	
	ambient_slider.min_value = 0
	ambient_slider.max_value = 100
	
	load_settings()
	
	# connect signal
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	ui_slider.value_changed.connect(_on_ui_changed)
	ambient_slider.value_changed.connect(_on_ambient_changed)
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)

# =========================
# 🔊 CONVERT 0-100 → dB
# =========================
func percent_to_db(value: float) -> float:
	if value <= 0:
		return -80 # mute total
	return linear_to_db(value / 100.0)

func set_bus_volume(bus_name: String, value: float):
	var db = percent_to_db(value)
	var bus_index = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus_index, db)

# =========================
# 🎵 AUDIO
# =========================
func _on_music_changed(value):
	set_bus_volume("Music", value)
	save_settings()

func _on_sfx_changed(value):
	set_bus_volume("SFX", value)
	save_settings()

func _on_ui_changed(value):
	set_bus_volume("UI", value)
	save_settings()

func _on_ambient_changed(value):
	set_bus_volume("Ambient", value)
	save_settings()

# =========================
# 🖥️ FULLSCREEN
# =========================
func _on_fullscreen_toggled(pressed):
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	save_settings()

# =========================
# 💾 SAVE
# =========================
func save_settings():
	var config = ConfigFile.new()
	
	config.set_value("audio", "music", music_slider.value)
	config.set_value("audio", "sfx", sfx_slider.value)
	config.set_value("audio", "ui", ui_slider.value)
	config.set_value("audio", "ambient", ambient_slider.value)
	config.set_value("video", "fullscreen", fullscreen_toggle.button_pressed)
	
	config.save("user://settings.cfg")

# =========================
# 📂 LOAD
# =========================
func load_settings():
	var config = ConfigFile.new()
	
	if config.load("user://settings.cfg") == OK:
		var music = config.get_value("audio", "music", 100)
		var sfx = config.get_value("audio", "sfx", 100)
		var ui = config.get_value("audio", "ui", 100)
		var ambient = config.get_value("audio", "ambient", 100)
		var fullscreen = config.get_value("video", "fullscreen", false)
		
		# apply ke UI
		music_slider.value = music
		sfx_slider.value = sfx
		ui_slider.value = ui
		ambient_slider.value = ambient
		fullscreen_toggle.button_pressed = fullscreen
		
		# apply ke audio
		set_bus_volume("Music", music)
		set_bus_volume("SFX", sfx)
		set_bus_volume("UI", ui)
		set_bus_volume("Ambient", ambient)
		
		# apply fullscreen
		if fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		# DEFAULT (kalau belum ada file)
		music_slider.value = 100
		sfx_slider.value = 100
		ui_slider.value = 100
		ambient_slider.value = 100
