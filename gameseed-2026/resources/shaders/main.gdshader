shader_type sky;

group_uniforms Sky;
uniform vec4 sky_day : source_color = vec4(0.25, 0.55, 1.0, 1.0);
uniform vec4 horizon_day : source_color = vec4(0.7, 0.85, 1.0, 1.0);

uniform float horizon_exponent = 2.0;

// TAMBAH INI
uniform float shader_time = 0.0;

group_uniforms Clouds;
uniform sampler2D cloud_tex_01;
uniform sampler2D cloud_tex_02;

uniform vec4 cloud_color : source_color = vec4(1.0);

uniform vec2 cloud_tiling = vec2(1.0);
uniform vec2 wind_speed = vec2(0.3);

uniform float cloud_density = 0.6;
uniform float cloud_depth = 2.0;
uniform float cloud_shape_exponent = 2.0;

group_uniforms Sun;
uniform float sun_scale = 0.04;
uniform float sun_strength = 10.0;
uniform vec4 sun_color : source_color = vec4(1.0,0.95,0.8,1.0);

float plane_intersection(vec3 origin, vec3 normal, vec3 ray_start, vec3 ray_dir){
	return dot(origin-ray_start,normal)/dot(ray_dir,normal);
}

float get_cloud_height(sampler2D tex, vec2 uv){
	float height = texture(tex, uv).r;
	height = clamp((height-(1.0-cloud_density))/cloud_density,0.0,1.0);
	return pow(height, cloud_shape_exponent);
}

void sky(){

	float t = plane_intersection(
		vec3(0.0,1.0,0.0),
		vec3(0.0,-1.0,0.0),
		vec3(0.0),
		EYEDIR
	);

	vec3 sky =
	mix(
		sky_day.rgb,
		horizon_day.rgb,
		pow(1.0-abs(EYEDIR.y), horizon_exponent)
	);

	float cloud_value = 0.0;

	if(t >= 0.0){

		// GANTI TIME → shader_time
		vec3 wind =
		vec3(
			wind_speed.x,
			0.0,
			wind_speed.y
		) * shader_time * 0.1;

		vec3 tiling =
		vec3(
			cloud_tiling.x,
			1.0,
			cloud_tiling.y
		) * 0.2;

		vec3 cloud_pos1 = EYEDIR*t*tiling + wind;
		vec3 cloud_pos2 = EYEDIR*t*tiling + wind*0.5;

		float height1 =
		get_cloud_height(cloud_tex_01, cloud_pos1.xz);

		float height2 =
		get_cloud_height(cloud_tex_02, cloud_pos2.xz);

		cloud_pos1 += EYEDIR*height1*cloud_depth*0.1;
		cloud_pos2 += EYEDIR*height2*cloud_depth*0.1;

		height1 =
		get_cloud_height(cloud_tex_01, cloud_pos1.xz);

		height2 =
		get_cloud_height(cloud_tex_02, cloud_pos2.xz);

		cloud_value =
		min(height1, height1*height2);

		cloud_value *=
		smoothstep(0.0,0.2,EYEDIR.y);
	}

	sky =
	mix(
		sky,
		cloud_color.rgb,
		pow(cloud_value,0.8)
	);

	float sun_distance =
	clamp(
		1.0-distance(EYEDIR, LIGHT0_DIRECTION),
		0.0,
		1.0
	);

	float sun_disc =
	smoothstep(
		1.0-sun_scale,
		1.0,
		sun_distance
	);

	float sun_glow =
	pow(sun_distance,8.0)*0.5;

	sky +=
	sun_color.rgb *
	sun_strength *
	max(sun_disc,sun_glow);

	COLOR = sky;
}