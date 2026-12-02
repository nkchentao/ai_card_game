shader_type canvas_item;

// 2D 全身角色高精度绿幕羽化抠图 + 二次消绿溢色 + 柔和边缘轮廓光 + 脚稳胸动活体呼吸 + 剪影受击白闪着色器
// 严格兼容 Godot 4.3 Compatibility（GLES3 / WebGL2）

uniform float breathe_speed : hint_range(0.5, 6.0) = 2.4;
uniform float breathe_phase : hint_range(0.0, 6.283) = 0.0;
uniform float breathe_strength : hint_range(0.0, 0.04) = 0.017;

uniform float key_threshold : hint_range(0.05, 0.45) = 0.10;
uniform float key_softness : hint_range(0.02, 0.25) = 0.11;

uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform float target_tint : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(0.95, 0.92, 0.80, 1.0);
uniform float rim_strength : hint_range(0.0, 0.5) = 0.16;

float sample_key_alpha(sampler2D tex_sampler, vec2 sample_uv) {
	vec4 c = texture(tex_sampler, sample_uv);
	float max_rb = max(c.r, c.b);
	float g_ex = c.g - max_rb;
	float g_key = smoothstep(key_threshold, key_threshold + key_softness, g_ex)
			* smoothstep(0.20, 0.40, c.g);
	return clamp(1.0 - g_key, 0.0, 1.0) * c.a;
}

void fragment() {
	vec2 uv = UV;

	// h = 0.0 脚底稳贴地面，h = 1.0 头顶
	float h = clamp(1.0 - uv.y, 0.0, 1.0);
	float breathe = sin(TIME * breathe_speed + breathe_phase);

	// 1. 胸腔与肩膀自然起伏呼吸
	float upper_mask = smoothstep(0.06, 0.74, h);
	uv.y += breathe * breathe_strength * upper_mask;

	// 2. 吸气胸膛微张
	float chest_mask = sin(h * 3.14159265) * smoothstep(0.05, 0.28, h);
	uv.x = 0.5 + (uv.x - 0.5) * (1.0 - breathe * (breathe_strength * 1.2) * chest_mask);

	// 3. 斗篷/肩羽细微自然飘摆
	float sway = sin(TIME * (breathe_speed * 0.56) + h * 2.5 + breathe_phase);
	uv.x += sway * (breathe_strength * 0.28) * smoothstep(0.22, 0.94, h);

	if (uv.x < 0.01 || uv.x > 0.99 || uv.y < 0.01 || uv.y > 0.99) {
		COLOR = vec4(0.0);
	} else {
		vec4 tex = texture(TEXTURE, uv);
		float max_rb = max(tex.r, tex.b);
		float green_excess = tex.g - max_rb;

		float alpha = sample_key_alpha(TEXTURE, uv);

		// 亚像素边缘抗锯齿检测（平滑去毛刺 + 计算角色精细轮廓光）
		vec2 px = TEXTURE_PIXEL_SIZE * 1.35;
		float a_l = sample_key_alpha(TEXTURE, uv + vec2(-px.x, 0.0));
		float a_r = sample_key_alpha(TEXTURE, uv + vec2(px.x, 0.0));
		float a_u = sample_key_alpha(TEXTURE, uv + vec2(0.0, -px.y));
		float a_d = sample_key_alpha(TEXTURE, uv + vec2(0.0, px.y));
		float neighbor_min = min(min(a_l, a_r), min(a_u, a_d));
		float edge_factor = clamp(alpha - neighbor_min, 0.0, 1.0);

		// 边缘柔和收缩抑制绿幕残边
		alpha = smoothstep(0.06, 0.88, alpha);

		// 强力二次绿溢色消除（Despill）
		vec3 rgb = tex.rgb;
		float despill_amt = smoothstep(0.008, 0.10, green_excess);
		rgb.g = mix(rgb.g, min(rgb.g, max_rb + 0.006), despill_amt);
		// 对极细外沿像素进一步压制残留绿噪
		if (edge_factor > 0.15 && green_excess > 0.02) {
			rgb.g = min(rgb.g, max_rb);
		}

		// 顶部与轮廓边缘柔和环境天光 Rim Light（融入明亮尖塔大厅）
		float rim_mask = edge_factor * smoothstep(0.15, 0.90, h);
		rgb = mix(rgb, rim_color.rgb, rim_mask * rim_strength);

		// 被敌人瞄准锁定时泛起炽红警告光泽
		rgb = mix(rgb, rgb * vec3(1.18, 0.90, 0.90) + vec3(0.10, 0.01, 0.01), target_tint);

		// 受击瞬间贴合剪影纯白/猩红闪光
		rgb = mix(rgb, flash_color.rgb, hit_flash);

		COLOR = vec4(rgb, alpha) * COLOR;
	}
}
