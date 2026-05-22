extends Control


func _on_h_slider_value_changed(value: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		# mapping slider (misal 0–100 → 0.0005–0.005)
		var sens = lerp(0.0005, 0.005, value / 100.0)
		player.set_sensitivity(sens)
