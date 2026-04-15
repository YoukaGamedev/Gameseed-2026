extends Control

@onready var progress: ProgressBar = %ProgressBar
@onready var fade: ColorRect = %FadeLayer
@onready var text: Label = %Text

var target_scene: String
var load_progress := []
var tween: Tween

var tips = [
	"Gunakan cover saat menyerang musuh.",
	"Jangan lupa upgrade equipment.",
	"Perhatikan stamina saat bertarung.",
	"Jelajahi map untuk menemukan item tersembunyi.",
	"Gunakan strategi, jangan asal serang!"
]

func start_loading(scene_path: String):
	target_scene = scene_path
	reset_ui()
	await get_tree().create_timer(1.0).timeout # ⏳ delay sebelum loading
	ResourceLoader.load_threaded_request(scene_path)

func _ready():
	randomize()
	text.text = tips[randi() % tips.size()]
	progress.value = 0
	
	fade.modulate.a = 1.0
	fade.visible = true
	fade_in()

func _process(delta):
	if target_scene == "":
		return

	var status = ResourceLoader.load_threaded_get_status(target_scene, load_progress)

	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		update_progress(load_progress[0] * 100)

	elif status == ResourceLoader.THREAD_LOAD_LOADED:
		update_progress(100)
		await get_tree().create_timer(1.0).timeout # ⏳ delay setelah loading
		var scene = ResourceLoader.load_threaded_get(target_scene)
		fade_out()
		await tween.finished
		get_tree().change_scene_to_packed(scene)
		await get_tree().create_timer(0.3).timeout
		queue_free()

func update_progress(value):
	if tween:
		tween.kill()

	tween = create_tween()
	tween.tween_property(progress, "value", value, 0.3)

func reset_ui():
	progress.value = 0
	fade.modulate.a = 1.0
	fade.visible = true
	
	randomize()
	text.text = tips[randi() % tips.size()]

func fade_in():
	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 0.0, 0.3)

func fade_out():
	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 0.3)
