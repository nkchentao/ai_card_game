shader_type canvas_item;

// 2D 全身单张静态立绘商业级渲染着色器（对标《杀戮尖塔 2》鲜亮明快手绘质感）：
// 支持四模式高精度抠图（0 绿幕 / 1 品红幕 / 2 纯黑底 / 3 纯白手绘稿底）+ 透明 PNG 直通 + 鲜亮色彩增强 + 受击闪白(flash_modifier)
// 严格兼容 Godot 4.3 Compatibility（GLES3 / WebGL2）

uniform float breathe_speed : hint_range(0.5, 6.0) = 2.2;
uniform float breathe_phase : hint_range(0.0, 6.283) = 0.0;
uniform float breathe_strength : hint_range(0.0, 0.04) = 0.008;

// key_mode: 0 = 绿幕(#00FF00)；1 = 品红幕(#FF00FF)；2 = 纯黑底(#000000)；3 = 纯白手绘稿底(#FFFFFF)
uniform int key_mode = 0;
uniform float key_threshold : hint_range(0.05, 2.5) = 0.10;
uniform float key_softness : hint_range(0.02, 0.25) = 0.11;

uniform float flash_modifier : hint_range(0.0, 1.0) = 0.0;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.99, 0.96, 1.0);
uniform float target_tint : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.97, 0.88, 1.0);
uniform float rim_strength : hint_range(0.0, 0.8) = 0.22;
uniform float brightness_boost : hint_range(0.8, 1.6) = 1.08;
uniform float saturation_boost : hint_range(0.8, 1.8) = 1.14;
uniform float shadow_lift : hint_range(0.0, 0.2) = 0.028;

float compute_key_excess(vec4 c) {
	if (key_mode == 1) {
		return min(c.r, c.b) - c.g;
	}
	if (key_mode == 2 || key_mode == 3) {
		return 0.0;
	}
	return c.g - max(c.r, c.b);
}

float compute_key_alpha(vec4 c) {
	if (key_threshold >= 1.5) {
		return c.a;
	}
	if (key_mode == 3) {
		// 纯白底手绘插画无损软抠图：高亮度 + 低彩度白背景精确剥离，保护人物内部亮白高光与手绘深色勾线
		float min_ch = min(c.r, min(c.g, c.b));
		float max_ch = max(c.r, max(c.g, c.b));
		float chroma = max_ch - min_ch;
		float whiteness = smoothstep(0.86, 0.965, min_ch) * (1.0 - smoothstep(0.035, 0.135, chroma));
		return clamp(1.0 - whiteness, 0.0, 1.0) * c.a;
	}
	if (key_mode == 2) {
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

	// 脚底稳贴地面，胸肩极柔和微呼吸形变（配合外部 Tween 0.98~1.02 呼吸起伏相得益彰）
	float h = clamp(1.0 - uv.y, 0.0, 1.0);
	float breathe = sin(TIME * breathe_speed + breathe_phase);

	float upper_mask = smoothstep(0.08, 0.78, h);
	uv.y += breathe * breathe_strength * upper_mask;

	float chest_mask = sin(h * 3.14159265) * smoothstep(0.06, 0.30, h);
	uv.x = 0.5 + (uv.x - 0.5) * (1.0 - breathe * (breathe_strength * 0.9) * chest_mask);

	if (uv.x < 0.005 || uv.x > 0.995 || uv.y < 0.005 || uv.y > 0.995) {
		COLOR = vec4(0.0);
	} else {
		vec4 tex = texture(TEXTURE, uv);
		float key_excess = compute_key_excess(tex);
		float alpha = compute_key_alpha(tex);

		vec2 px = TEXTURE_PIXEL_SIZE * 1.35;
		float a_l = compute_key_alpha(texture(TEXTURE, uv + vec2(-px.x, 0.0)));
		float a_r = compute_key_alpha(texture(TEXTURE, uv + vec2(px.x, 0.0)));
		float a_u = compute_key_alpha(texture(TEXTURE, uv + vec2(0.0, -px.y)));
		float a_d = compute_key_alpha(texture(TEXTURE, uv + vec2(0.0, px.y)));
		float neighbor_min = min(min(a_l, a_r), min(a_u, a_d));
		float edge_factor = clamp(alpha - neighbor_min, 0.0, 1.0);

		alpha = smoothstep(0.08, 0.88, alpha);

		vec3 rgb = tex.rgb;
		if (key_threshold < 1.5 && key_mode != 2 && key_mode != 3) {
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
		} else if (key_threshold < 1.5 && key_mode == 3 && edge_factor > 0.12) {
			// 纯白底边缘去除轻微白雾边，让深色手绘描边紧实锐利
			rgb = mix(rgb, rgb * 0.84, edge_factor * 0.55);
		}

		// 《杀戮尖塔 2》鲜亮明快通透校色：轻抬暗部绝不发黑 + 饱和通透
		rgb = clamp(rgb * brightness_boost + vec3(shadow_lift), 0.0, 1.0);
		float luma = dot(rgb, vec3(0.299, 0.587, 0.114));
		rgb = clamp(mix(vec3(luma), rgb, saturation_boost), 0.0, 1.0);

		// 柔和暖阳光边缘轮廓光
		float rim_mask = edge_factor * smoothstep(0.12, 0.92, h);
		rgb = mix(rgb, rim_color.rgb, rim_mask * rim_strength);

		// 被敌人/攻击锁定时泛起明快红金预警光泽
		rgb = mix(rgb, rgb * vec3(1.16, 0.92, 0.90) + vec3(0.10, 0.02, 0.01), target_tint);

		// 受击瞬间统一响应 flash_modifier 与 hit_flash（峰值 1.0 纯白剪影闪光，0.08s 内渐隐）
		float active_flash = clamp(max(flash_modifier, hit_flash), 0.0, 1.0);
		rgb = mix(rgb, flash_color.rgb, active_flash);

		COLOR = vec4(rgb, alpha) * COLOR;
	}
}
