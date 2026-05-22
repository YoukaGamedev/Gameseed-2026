extends Node3D

@onready var dot = $Dot
@onready var text = $Text

var target_dot_alpha := 1.0
var target_text_alpha := 0.0
var player: Node3D
var is_in_range := false


func _ready():
	add_to_group("markers")
	player = get_tree().get_first_node_in_group("player")

func _process(delta):
	if player:
		var dist = global_position.distance_to(player.global_position)
		
		is_in_range = dist < 4.0
		
		if not is_in_range:
			show_dot()

	# fade animasi
	dot.modulate.a = lerp(dot.modulate.a, target_dot_alpha, delta * 8.0)
	text.modulate.a = lerp(text.modulate.a, target_text_alpha, delta * 8.0)

# fade outline juga
	var outline_color = text.outline_modulate
	outline_color.a = text.modulate.a
	text.outline_modulate = outline_color

func show_dot():
	target_dot_alpha = 1.0
	target_text_alpha = 0.0

func show_text(txt := "Press E"):
	target_dot_alpha = 0.0
	target_text_alpha = 1.0
	text.text = txt
