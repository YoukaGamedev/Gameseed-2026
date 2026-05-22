extends WorldEnvironment

var shader_time := 0.0

func _process(delta):

	if !get_tree().paused:
		shader_time += delta

	environment.sky.sky_material.set_shader_parameter(
		"shader_time",
		shader_time
	)
