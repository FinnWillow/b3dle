shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

void fragment() {
	vec3 tex = texture(screen_tex, SCREEN_UV).rgb;
    vec3 col = COLOR.rgb - tex;
    if (distance(col, tex) < 0.3) {
        col = fract(tex + 0.5);
    }

	COLOR = vec4(col, 1.0);
}