shader_type canvas_item;

// 2D 全身角色透明抠图 + 绿边消色 + 脚稳胸动活体呼吸动画 + 剪影受击白闪着色器（Godot 4.3 Compatibility / WebGL2 全兼容）

uniform float breathe_speed : hint_range(0.5, 6.0) = 2.4;
uniform float breathe_phase : hint_range(0.0, 6.283) = 0.0;
uniform float breathe_strength : hint_range(0.0, 0.04) = 0.018;

uniform float key_threshold : hint_range(0.05, 0.45) = 0.11;
uniform float key_softness : hint_range(0.02, 0.25) = 0.10;

uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform float target_tint : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;

	// h = 0.0 在脚底（稳稳锁死贴地），h = 1.0 在头顶
	float h = clamp(1.0 - uv.y, 0.0, 1.0);
	float breathe = sin(TIME * breathe_speed + breathe_phase);

	// 1. 胸腔与肩膀自然起伏呼吸（脚底纹丝不动）
	float upper_mask = smoothstep(0.06, 0.72, h);
	uv.y += breathe * breathe_strength * upper_mask;

	// 2. 吸气时胸膛微微鼓起（正弦包络集中在腰胸区，头脚自然过渡）
	float chest_mask = sin(h * 3.14159265) * smoothstep(0.05, 0.28, h);
	uv.x = 0.5 + (uv.x - 0.5) * (1.0 - breathe * (breathe_strength * 1.25) * chest_mask);

	// 3. 斗篷与上半身极轻微随风律动
	float sway = sin(TIME * (breathe_speed * 0.58) + h * 2.4 + breathe_phase);
	uv.x += sway * (breathe_strength * 0.30) * smoothstep(0.22, 0.92, h);

	// 防止形变采样越界产生边缘拉丝
	if (uv.x < 0.01 || uv.x > 0.99 || uv.y < 0.01 || uv.y > 0.99) {
		COLOR = vec4(0.0);
	} else {
		vec4 tex = texture(TEXTURE, uv);
		float max_rb = max(tex.r, tex.b);
		float green_excess = tex.g - max_rb;

		// 精准绿幕抠图（亮绿背景平滑变透明）
		float green_key = smoothstep(key_threshold, key_threshold + key_softness, green_excess)
				* smoothstep(0.22, 0.42, tex.g);
		float alpha = clamp(1.0 - green_key, 0.0, 1.0) * tex.a;

		// 绿边溢色抑制（Despill），彻底清除亮剑光边缘可能带出的绿晕
		vec3 rgb = tex.rgb;
		float despill_amt = smoothstep(0.015, 0.12, green_excess);
		rgb.g = mix(rgb.g, min(rgb.g, max_rb + 0.012), despill_amt);

		// 被敌人瞄准锁定时微微泛起炽红警告光泽
		rgb = mix(rgb, rgb * vec3(1.18, 0.92, 0.92) + vec3(0.08, 0.0, 0.0), target_tint);

		// 受击瞬间贴合角色轮廓纯白/猩红闪光
		rgb = mix(rgb, flash_color.rgb, hit_flash);

		COLOR = vec4(rgb, alpha) * COLOR;
	}
}
