extends Control

@onready var shader_mat: ShaderMaterial = BlendingScreen.get_node("ColorRect").material

@onready var mode: OptionButton = $Panel/Mode/OptionButton
@onready var vsync: CheckBox = $Panel/VSync/CheckBox
@onready var borderless: CheckBox = $Panel/Borderless/CheckBox
@onready var brightness: HSlider = $Panel/Brightness/HSlider
@onready var contrast: HSlider = $Panel/Contrast/HSlider
@onready var apply_screen: Button = $Panel/ApplyScreen

# simpan sementara sebelum apply
var selected_mode := 0
var selected_vsync := false
var selected_borderless := false
var selected_brightness := 1.0
var selected_contrast := 1.0
var brightness_tween: Tween

func _ready():
	# isi option mode
	mode.clear()
	mode.add_item("Windowed", 0)
	mode.add_item("Minimized", 1)
	mode.add_item("Maximized", 2)
	mode.add_item("Fullscreen", 3)
	mode.add_item("Exclusive Fullscreen", 4)

	# connect signal
	mode.item_selected.connect(_on_mode_selected)
	vsync.toggled.connect(_on_vsync_toggled)
	borderless.toggled.connect(_on_borderless_toggled)
	brightness.value_changed.connect(_on_brightness_changed)
	contrast.value_changed.connect(_on_contrast_changed)
	apply_screen.pressed.connect(_on_apply_pressed)

	# default
	selected_mode = 3
	selected_vsync = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	selected_borderless = DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)
	selected_brightness = 50
	selected_contrast = 70
	brightness.value = 50
	contrast.value = 70


# ========================
# HANDLE INPUT
# ========================

func _on_mode_selected(index):
	selected_mode = index

func _on_vsync_toggled(button_pressed):
	selected_vsync = button_pressed

func _on_borderless_toggled(button_pressed):
	selected_borderless = button_pressed

func _on_brightness_changed(value):
	selected_brightness = value
	_apply_brightness(value) # langsung preview

func _on_contrast_changed(value: float) -> void:
	selected_contrast = value
	_apply_contrast(value) # langsung preview

# ========================
# APPLY BUTTON
# ========================

func _on_apply_pressed():
	_apply_mode()
	_apply_vsync()
	_apply_borderless()
	_apply_brightness(selected_brightness)
	_apply_contrast(selected_contrast)


# ========================
# APPLY FUNCTIONS
# ========================

func _apply_mode():
	match selected_mode:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		3:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		4:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)


func _apply_vsync():
	if selected_vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _apply_borderless():
	DisplayServer.window_set_flag(
		DisplayServer.WINDOW_FLAG_BORDERLESS,
		selected_borderless
	)


# ========================
# BRIGHTNESS (CUSTOM)
# ========================

func _apply_brightness(value):
	if shader_mat == null:
		return
	
	var normalized = clamp(value / 100.0, 0.0, 1.0)
	var brightness_val = lerp(0.8, 1.2, normalized)
	
	shader_mat.set_shader_parameter("brightness", brightness_val)

func _apply_contrast(value):
	if shader_mat == null:
		return
	
	var normalized = clamp(value / 100.0, 0.0, 1.0)
	var contrast_val = lerp(0.9, 1.3, normalized)
	
	shader_mat.set_shader_parameter("contrast", contrast_val)
