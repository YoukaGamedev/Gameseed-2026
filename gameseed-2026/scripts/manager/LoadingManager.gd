extends Node

var loading_scene = preload("res://scenes/loadingscreen/loading_screen.tscn")

func start_loading(path: String):
	var loading = loading_scene.instantiate()
	get_tree().root.add_child(loading)
	loading.start_loading(path)
