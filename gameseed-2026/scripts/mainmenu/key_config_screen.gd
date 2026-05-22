extends Control

var current_action := ""
var waiting_for_input := false

@onready var buttons = {
	"move_forward": $VBoxContainer/Forward/Button,
	"move_left": $VBoxContainer/Left/Button,
	"move_right": $VBoxContainer/Right/Button,
	"move_backward": $VBoxContainer/Backward/Button,
	"jump": $VBoxContainer/Jump/Button,
	"sprint": $VBoxContainer/Sprint/Button,
	"interact": $VBoxContainer/Interact/Button,
}

func _ready():
	update_all_buttons()
	load_config()

	for action in buttons.keys():
		buttons[action].pressed.connect(func(): _on_button_pressed(action))


func _on_button_pressed(action_name):
	current_action = action_name
	waiting_for_input = true
	
	for btn in buttons.values():
		btn.modulate = Color.WHITE
	
	buttons[action_name].modulate = Color.YELLOW
	buttons[action_name].text = "Press key..."


func _unhandled_input(event):
	if waiting_for_input and event is InputEventKey and event.pressed:
		waiting_for_input = false
		
		# Hapus key lama
		InputMap.action_erase_events(current_action)
		
		# Assign key baru
		InputMap.action_add_event(current_action, event)
		
		update_button(current_action)
		save_config()

func save_config():
	var config = ConfigFile.new()
	
	for action in buttons.keys():
		var events = InputMap.action_get_events(action)
		if events.size() > 0:
			config.set_value("input", action, events[0].as_text())
	
	config.save("user://keybinds.cfg")

func load_config():
	var config = ConfigFile.new()
	
	if config.load("user://keybinds.cfg") != OK:
		return
	
	for action in buttons.keys():
		if config.has_section_key("input", action):
			var key_string = config.get_value("input", action)
			
			var event = InputEventKey.new()
			event.keycode = OS.find_keycode_from_string(key_string)
			
			InputMap.action_erase_events(action)
			InputMap.action_add_event(action, event)

	update_all_buttons()

func update_all_buttons():
	for action in buttons.keys():
		update_button(action)

func update_button(action):
	var events = InputMap.action_get_events(action)
	if events.size() > 0:
		var ev = events[0]
		buttons[action].text = ev.as_text()
	else:
		buttons[action].text = "None"
