extends Control

@onready var icon: TextureRect = $Icon
@onready var text: Label = $Text

var default_icon: Texture2D
var interact_icon: Texture2D
var click_icon: Texture2D
var leveron_icon: Texture2D
var leveroff_icon: Texture2D

var icon_tween: Tween
var text_tween: Tween

var is_clicking := false

func _ready():
	add_to_group("crosshair")
	
	default_icon = preload("res://assets/ui/hslidergrabwhite.png")
	
	interact_icon = preload("res://assets/ui/handcrosshairwhite.png")
	click_icon = preload("res://assets/ui/handgrabcrosshairwhite.png")
	
	leveron_icon = preload("res://assets/ui/leveronwhite.png")
	leveroff_icon = preload("res://assets/ui/leveroffwhite.png")
	
	icon.texture = default_icon
	icon.scale = Vector2(1,1)
	
	text.modulate.a = 0


# =========================
# 🎯 DEFAULT
# =========================
func show_default():
	icon.texture = default_icon
	
	if icon_tween:
		icon_tween.kill()
	icon_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	icon_tween.tween_property(icon, "scale", Vector2(1,1), 0.2)

	_animate_text(false)


# =========================
# 🎯 INTERACT
# =========================
func show_interact(txt: String):
	if is_clicking:
		return
		
	icon.texture = interact_icon
	text.text = txt
	
	if icon_tween:
		icon_tween.kill()
	icon_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	icon.scale = Vector2(0.8, 0.8)
	icon_tween.tween_property(icon, "scale", Vector2(1.4,1.4), 0.15)
	icon_tween.tween_property(icon, "scale", Vector2(1.2,1.2), 0.12)

	_animate_text(true)

func show_lever(is_on: bool):
	if is_clicking:
		return
	
	# pilih icon berdasarkan state lever
	if is_on:
		icon.texture = leveron_icon
		text.text = "Turn OFF"
	else:
		icon.texture = leveroff_icon
		text.text = "Turn ON"
	
	if icon_tween:
		icon_tween.kill()
	
	icon_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	icon.scale = Vector2(0.8, 0.8)
	icon_tween.tween_property(icon, "scale", Vector2(1.4,1.4), 0.15)
	icon_tween.tween_property(icon, "scale", Vector2(1.2,1.2), 0.12)

	_animate_text(true)

# =========================
# 🖱️ CLICK (TEKAN E)
# =========================
func play_click():
	if is_clicking:
		return
	
	is_clicking = true
	icon.texture = click_icon
	
	if icon_tween:
		icon_tween.kill()
	icon_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	icon_tween.tween_property(icon, "scale", Vector2(1.6,1.6), 0.1)
	icon_tween.tween_property(icon, "scale", Vector2(1.2,1.2), 0.15)

	await get_tree().create_timer(0.4).timeout
	
	is_clicking = false


# =========================
# ✨ TEXT ANIMATION
# =========================
func _animate_text(show: bool):
	if text_tween:
		text_tween.kill()
	
	text_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	var target_alpha = 1.0 if show else 0.0
	var target_y = 50 if show else 30
	
	text_tween.tween_property(text, "modulate:a", target_alpha, 0.25)
	text_tween.parallel().tween_property(text, "position:y", target_y, 0.25)
