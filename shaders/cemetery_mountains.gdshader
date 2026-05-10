shader_type canvas_item;

uniform vec4 dark_color  : source_color = vec4(0.18, 0.16, 0.11, 1.0); // #2e291c
uniform vec4 mid_color   : source_color = vec4(0.43, 0.43, 0.30, 1.0); // #6e6e4c
uniform vec4 light_color : source_color = vec4(0.72, 0.70, 0.50, 1.0); // #b8b380

uniform float tint_strength : hint_range(0.0, 1.0) = 1.0;
uniform float contrast      : hint_range(0.5, 2.0) = 1.1;
uniform float brightness    : hint_range(-0.5, 0.5) = -0.02;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	// яркость исходного пикселя
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));

	// немного подкрутить контраст/яркость
	luma = (luma - 0.5) * contrast + 0.5 + brightness;
	luma = clamp(luma, 0.0, 1.0);

	// 3-точечный градиент палитры
	vec3 graded;
	if (luma < 0.5) {
		float t = luma / 0.5;
		graded = mix(dark_color.rgb, mid_color.rgb, t);
	} else {
		float t = (luma - 0.5) / 0.5;
		graded = mix(mid_color.rgb, light_color.rgb, t);
	}

	// смешиваем с исходной текстурой
	vec3 final_rgb = mix(tex.rgb, graded, tint_strength);

	COLOR = vec4(final_rgb, tex.a);
}