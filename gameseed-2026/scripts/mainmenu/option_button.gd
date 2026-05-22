extends OptionButton

func _ready():
	_apply_popup_style()
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# =========================
# 📜 STYLE DROPDOWN (POPUP)
# =========================
func _apply_popup_style():
	var popup = get_popup()

	# background dropdown
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color(0.755, 0.449, 0.0, 1.0)
	panel.corner_radius_top_left = 6
	panel.corner_radius_top_right = 6
	panel.corner_radius_bottom_left = 6
	panel.corner_radius_bottom_right = 6

	popup.add_theme_stylebox_override("panel", panel)

	# warna text item
	popup.add_theme_color_override("font_color", Color.WHITE)
	popup.add_theme_color_override("font_hover_color", Color(0.4, 0.8, 1))
	popup.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5))

	# highlight background saat hover item
	var hover_item = StyleBoxFlat.new()
	hover_item.bg_color = Color(0.2, 0.25, 0.3)

	popup.add_theme_stylebox_override("hover", hover_item)

	# separator color
	popup.add_theme_color_override("separator", Color(0.3, 0.3, 0.3))

func _on_mouse_entered():
	var t = create_tween()
	t.tween_property(self, "scale", Vector2(1.05, 1.05), 0.15)

func _on_mouse_exited():
	var t = create_tween()
	t.tween_property(self, "scale", Vector2(1, 1), 0.15)
