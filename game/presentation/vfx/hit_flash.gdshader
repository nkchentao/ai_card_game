shader_type canvas_item;

// 通用受击闪白着色器（供所有 2D 立绘、Sprite2D / TextureRect 共用）
// 命中瞬间由 UnitCombatAnimator 将 flash_modifier 置为 1.0，并在 0.08s 内平滑渐隐至 0.0

uniform float flash_modifier : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.99, 0.96, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	vec3 out_rgb = mix(tex.rgb, flash_color.rgb, clamp(flash_modifier, 0.0, 1.0));
	COLOR = vec4(out_rgb, tex.a);
}
