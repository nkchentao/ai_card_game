shader_type canvas_item;

// 2D 全身角色高精度三色幕(绿幕/品红幕/纯黑底)羽化抠图 + 二次消溢色 + 柔和边缘轮廓光 + 脚稳胸动活体呼吸 + 剪影受击白闪着色器
// 严格兼容 Godot 4.3 Compatibility（GLES3 / WebGL2），零 custom_samplers 编译告警

uniform float breathe_speed : hint_range(0.5, 6.0) = 2.4;
uniform float breathe_phase : hint_range(0.0, 6.283) = 0.0;
uniform float breathe_strength : hint_range(0.0, 0.04) = 0.017;

// key_mode: 0 = 绿幕(#00FF00)抠图；1 = 品红幕(#FF00FF)抠图（护绿毒）；2 = 纯黑底(#000000)软抠图（适配新角色黑底立绘）
uniform int key_mode = 0;
uniform float key_threshold : hint_range(0.05, 2.5) = 0.10;
uniform float key_softness : hint_range(0.02, 0.25) = 0.11;

uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform float target_tint : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform float rim_strength : hint_range(0.0, 0.8) = 0.28;
uniform float brightness_boost : hint_range(0.8, 1.6) = 1.14;
uniform float saturation_boost : hint_range(0.8, 1.8) = 1.20;
uniform float shadow_lift : hint_range(0.0, 0.2) = 0.045;

float compute_key_excess(vec4 c) {
	if (key_mode == 1) {
		return min(c.r, c.b) - c.g;
	}
	if (key_mode == 2) {
		return 0.0;
	}
	return c.g - max(c.r, c.b);
}

float compute_key_alpha(vec4 c) {
	if (key_threshold >= 1.5) {
		return c.a;
	}
	if (key_mode == 2) {
		// 纯黑底精准软抠图：结合最大通道峰值与饱和度，彻底剔除近纯黑背景(#000000)同时保护角色深色铠甲与霓虹特效
		float peak = max(c.r, max(c.g, c.b));
		float sat = peak - min(c.r, min(c.g, c.b));
		float signal = peak + sat * 0.35;
		return smoothstep(0.032, 0.135, signal) * c.a;
	}
	float ex = compute_key_excess(c);
	float dom = (key_mode == 1) ? min(c.r, c.b) : c.g;
	float k = smoothstep(key_threshold, key_threshold + key_softness, ex)
			* smoothstep(0.20, 0.42, dom);
	return clamp(1.0 - k, 0.0, 1.0) * c.a;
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
		float key_excess = compute_key_excess(tex);

		float alpha = compute_key_alpha(tex);

		// 亚像素边缘抗锯齿检测（平滑去毛刺 + 计算角色精细轮廓光）
		vec2 px = TEXTURE_PIXEL_SIZE * 1.35;
		float a_l = compute_key_alpha(texture(TEXTURE, uv + vec2(-px.x, 0.0)));
		float a_r = compute_key_alpha(texture(TEXTURE, uv + vec2(px.x, 0.0)));
		float a_u = compute_key_alpha(texture(TEXTURE, uv + vec2(0.0, -px.y)));
		float a_d = compute_key_alpha(texture(TEXTURE, uv + vec2(0.0, px.y)));
		float neighbor_min = min(min(a_l, a_r), min(a_u, a_d));
		float edge_factor = clamp(alpha - neighbor_min, 0.0, 1.0);

		alpha = smoothstep(0.06, 0.88, alpha);

		// 强力二次溢色消除（绿幕消绿边 / 品红幕消粉紫边；纯黑底无需削减色彩通道）
		vec3 rgb = tex.rgb;
		if (key_threshold < 1.5 && key_mode != 2) {
			float despill_amt = smoothstep(0.008, 0.11, key_excess);
			if (key_mode == 1) {
				float cap_rb = rgb.g + 0.04;
				rgb.r = mix(rgb.r, min(rgb.r, cap_rb), despill_amt * 0.85);
				rgb.b = mix(rgb.b, min(rgb.b, cap_rb), despill_amt * 0.85);
				if (edge_factor > 0.15 && key_excess > 0.02) {
					rgb.r = min(rgb.r, rgb.g + 0.02);
					rgb.b = min(rgb.b, rgb.g + 0.02);
				}
			} else {
				float max_rb = max(rgb.r, rgb.b);
				rgb.g = mix(rgb.g, min(rgb.g, max_rb + 0.006), despill_amt);
				if (edge_factor > 0.15 && key_excess > 0.02) {
					rgb.g = min(rgb.g, max_rb);
				}
			}
		}

		// 《杀戮尖塔 2》鲜亮通透色彩增强：抬升暗部防死黑 + 提升明度与饱和度，使角色从深色尖塔背景中跃然而出
		rgb = clamp(rgb * brightness_boost + vec3(shadow_lift), 0.0, 1.0);
		float luma = dot(rgb, vec3(0.299, 0.587, 0.114));
		rgb = clamp(mix(vec3(luma), rgb, saturation_boost), 0.0, 1.0);

		// 顶部与轮廓边缘明亮环境天光 Rim Light
		float rim_mask = edge_factor * smoothstep(0.10, 0.92, h);
		rgb = mix(rgb, rim_color.rgb, rim_mask * rim_strength);

		// 被敌人瞄准锁定时泛起炽红警告光泽
		rgb = mix(rgb, rgb * vec3(1.18, 0.90, 0.90) + vec3(0.10, 0.01, 0.01), target_tint);

		// 受击瞬间贴合剪影纯白/猩红闪光
		rgb = mix(rgb, flash_color.rgb, hit_flash);

		COLOR = vec4(rgb, alpha) * COLOR;
	}
}
