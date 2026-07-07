shader_type canvas_item;

// Aplique este shader como Material do Label "GAME OVER".
// Ele cria um degradê vertical (amarelo em cima -> vermelho embaixo),
// igual ao efeito "fogo" do texto na imagem de referência.

uniform vec4 color_top : source_color = vec4(1.0, 0.92, 0.25, 1.0);    // amarelo
uniform vec4 color_bottom : source_color = vec4(0.85, 0.08, 0.02, 1.0); // vermelho
uniform float text_height : hint_range(10.0, 400.0) = 120.0; // ajuste pra altura real do texto em px

varying float v_y;

void vertex() {
	v_y = VERTEX.y;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float t = clamp(v_y / text_height, 0.0, 1.0);
	vec3 grad = mix(color_top.rgb, color_bottom.rgb, t);
	COLOR = vec4(grad, tex.a);
}
