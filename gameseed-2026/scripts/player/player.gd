extends CharacterBody3D

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var raycast: RayCast3D = $CameraPivot/Raycast
@onready var crosshair = get_tree().get_first_node_in_group("crosshair")

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const SPRINT = 8.0

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var rot_x := 0.0
var bob_time := 0.0
var mouse_sens := 0.002
var can_interact := true

func _ready():
	add_to_group("player")
	$MeshInstance3D.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sens)

		rot_x -= event.relative.y * mouse_sens
		rot_x = clamp(rot_x, deg_to_rad(-80), deg_to_rad(80))
		pivot.rotation.x = rot_x

func _physics_process(delta):
	# gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# jump
	if not DialogueManager.is_active:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

	# sprint
	var speed = SPEED
	if Input.is_action_pressed("sprint"):
		speed = SPRINT

	# movement
	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# movement normal di bawah
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	if DialogueManager.is_active:
		velocity = Vector3.ZERO
		return
		
	# head bob
	if velocity.length() > 0.1 and is_on_floor():
		bob_time += delta * 10.0
		pivot.position.y = sin(bob_time) * 0.05
	else:
		pivot.position.y = lerp(pivot.position.y, 0.0, 0.1)

	move_and_slide()
	_process_interaction()

func set_sensitivity(value: float):
	mouse_sens = value

# =========================
# 🎯 INTERACTION SYSTEM
# =========================
func _process_interaction():
	if not raycast.is_colliding():
		crosshair.show_default()
		return

	var collider = raycast.get_collider()

	var obj = collider
	while obj and not obj.is_in_group("interactable"):
		obj = obj.get_parent()

	if not obj:
		crosshair.show_default()
		return

	var dist = global_position.distance_to(obj.global_position)

	if dist < 4.0:
		
		# 🔥 PRIORITAS LEVER
		if obj.is_in_group("lever"):
			crosshair.show_lever(obj.is_on)
		
		elif obj.has_method("get_interact_text"):
			crosshair.show_interact(obj.get_interact_text())
		
		else:
			crosshair.show_interact("Press E")

		if Input.is_action_just_pressed("interact"):
			obj.interact()
			if crosshair:
				crosshair.play_click()
	else:
		crosshair.show_default()
