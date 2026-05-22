extends Node3D

@onready var puzzle_animation: AnimationPlayer = $PuzzleAnimation
@onready var lever = $Lever
@onready var lever_2 = $Lever2
@onready var lever_3 = $Lever3
@onready var lever_submit = $Lever4

var is_solved := false

func _ready():
	if lever_submit.has_signal("interacted"):
		lever_submit.interacted.connect(_on_submit_pressed)


# ========================
# SUBMIT CHECK
# ========================

func _on_submit_pressed():
	if is_solved:
		return # ❌ sudah selesai, tidak bisa diapa2in
	
	var l1 = lever.is_on
	var l2 = lever_2.is_on
	var l3 = lever_3.is_on

	if l1 and not l2 and l3:
		_correct()
	else:
		_wrong()


# ========================
# RESULT
# ========================

func _correct():
	print("Puzzle BENAR")
	is_solved = true
	
	puzzle_animation.play("open")

	# 🔒 matikan semua lever
	_disable_all_levers()


func _wrong():
	print("Puzzle SALAH")
	
	await get_tree().create_timer(1).timeout
	
	if lever_submit.has_method("force_off"):
		lever_submit.force_off()


# ========================
# LOCK LEVERS
# ========================

func _disable_all_levers():
	var levers = [lever, lever_2, lever_3, lever_submit]
	
	for l in levers:
		if l.has_method("set_disabled"):
			l.set_disabled(true)
