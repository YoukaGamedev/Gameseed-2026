extends Node

# === SETTINGS ===
@export var target_fps := 60
@export var min_scale := 0.90
@export var max_scale := 1.10
@export var scale_step := 0.01        # Lebih halus agar transisi tidak terasa
@export var render_distance := 10.0    # ✅ Dikecilkan ke 10 meter dari player
@export var fade_distance := 2.0       # Zona fade sebelum batas render (8-10m)
@export var use_lod := true            # Aktifkan LOD otomatis

var current_scale := 1.0
var frame_times := []
var max_samples := 60                  # Lebih banyak sample = lebih stabil
var _scale_cooldown := 0.0
var _scale_cooldown_time := 0.5        # Jeda antar perubahan scale (detik)

@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	Engine.max_fps = target_fps
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	_apply_texture_quality_settings()

func _process(delta):
	_update_fps(delta)
	_scale_cooldown = max(0.0, _scale_cooldown - delta)
	if _scale_cooldown <= 0.0:
		_adjust_resolution()
	_update_render_distance()

# =============================================
# 🎨 TEXTURE QUALITY — Cegah Tekstur Burik
# =============================================
func _apply_texture_quality_settings():

	var vp := get_viewport()

	# Gunakan FSR2 (lebih tajam dibanding bilinear)
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2

	# Render native (tajam)
	vp.scaling_3d_scale = 1.0

	# Anti alias
	vp.msaa_3d = Viewport.MSAA_4X

	current_scale = 1.0

	# Tambahan global
	ProjectSettings.set_setting(
		"rendering/textures/default_filters/anisotropic_filtering_level",
		4 # 16x
	)

	ProjectSettings.set_setting(
		"rendering/textures/default_filters/use_nearest_mipmap_filter",
		false
	)

# =============================================
# 📊 FPS TRACKER
# =============================================
func _update_fps(delta):
	frame_times.append(delta)
	if frame_times.size() > max_samples:
		frame_times.pop_front()

func _get_avg_fps() -> float:
	if frame_times.is_empty():
		return float(target_fps)
	var avg := 0.0
	for t in frame_times:
		avg += t
	avg /= frame_times.size()
	return 1.0 / avg

# =============================================
# 🖥️ DYNAMIC RESOLUTION — Tanpa Bikin Burik
# =============================================
func _adjust_resolution():
	var fps := _get_avg_fps()
	var changed := false

	if fps < target_fps - 8:
		current_scale = max(min_scale, current_scale - scale_step)
		changed = true
	elif fps > target_fps + 5 and current_scale < max_scale:
		current_scale = min(max_scale, current_scale + scale_step)
		changed = true

	if changed:
		_apply_scale()
		_scale_cooldown = _scale_cooldown_time

func _apply_scale():

	var vp = get_viewport()

	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2

	if current_scale < 0.95:
		vp.scaling_3d_scale = 0.95
	else:
		vp.scaling_3d_scale = current_scale

# =============================================
# 🔥 RENDER DISTANCE — Radius 10m dari Player
# =============================================
func _update_render_distance():
	if player == null:
		return

	var player_pos: Vector3 = player.global_position
	var objects := get_tree().get_nodes_in_group("renderable")

	for obj in objects:
		if not obj is Node3D:
			continue

		var dist: float = player_pos.distance_to(obj.global_position)

		# Sembunyikan objek di luar render distance
		if dist > render_distance:
			if obj.visible:
				obj.visible = false
			continue

		# Tampilkan objek dalam jangkauan
		if not obj.visible:
			obj.visible = true

		# Optional: LOD berdasarkan jarak
		if use_lod:
			_apply_lod(obj, dist)

# =============================================
# 🧩 LOD (Level of Detail) Otomatis
# =============================================
func _apply_lod(obj: Node3D, dist: float):
	# Cari MeshInstance3D pada objek atau child-nya
	var mesh_instance: MeshInstance3D = null

	if obj is MeshInstance3D:
		mesh_instance = obj
	else:
		mesh_instance = obj.find_child("*", true, false) as MeshInstance3D

	if mesh_instance == null:
		return

	# Atur LOD bias berdasarkan jarak:
	# Dekat (0-4m)  → kualitas penuh
	# Sedang (4-7m) → LOD ringan
	# Jauh (7-10m)  → LOD agresif
	if dist < 4.0:
		mesh_instance.lod_bias = 1.0
	elif dist < 7.0:
		mesh_instance.lod_bias = 0.6
	else:
		mesh_instance.lod_bias = 0.3

# =============================================
# 🛠️ DEBUG (opsional, aktifkan saat develop)
# =============================================
func get_debug_info() -> Dictionary:
	return {
		"avg_fps": snapped(_get_avg_fps(), 0.1),
		"current_scale": snapped(current_scale, 0.01),
		"render_distance": render_distance,
		"scale_range": "%s – %s" % [min_scale, max_scale],
	}
