shader_type canvas_item;

// 《杀戮尖塔 2》Spine 蒙皮网格专用材质着色器（100% 兼容 Godot 4.3 GL Compatibility / WebGL2 / Android）
// 支持：手绘暗部质感通透提亮 + 状态自适应边缘轮廓光（火把暖金 / 恶魔赤焰 / 壁垒钢蓝 / 剧毒幽绿 / 腐化暗紫）+ 受击剪影强白/血红闪现 + 武器的熔岩热浪辉光

uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.90, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.78, 0.45, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.26;
uniform vec4 status_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float blade_heat : hint_range(0.0, 1.0) = 0.0;
uniform float is_weapon_layer : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.015) {
		COLOR = vec4(0.0);
	} else {
		// 边缘检测计算轮廓光（保护内部黑色手绘墨线不被染色，仅照亮外轮廓边缘）
		vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
		float a_min = min(
			min(texture(TEXTURE, UV + vec2(-px.x, 0.0)).a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a),
			min(texture(TEXTURE, UV + vec2(0.0, -px.y)).a, texture(TEXTURE, UV + vec2(0.0, px.y)).a)
		);
		float edge = clamp(tex.a - a_min, 0.0, 1.0);

		vec3 rgb = tex.rgb * status_tint.rgb;
		// 适度抬升手绘阴影细节层次，使角色在尖塔深色石墙背景中立体凸显
		rgb = clamp(rgb * 1.06 + vec3(0.012), 0.0, 1.0);

		// 武器层在重击蓄力/恶魔形态下的剑刃炽热熔岩边缘辉光（UV 右上半区为宽刃大剑剑身）
		if (is_weapon_layer > 0.5 && blade_heat > 0.02) {
			float blade_mask = smoothstep(0.42, 0.70, UV.x) * smoothstep(0.72, 0.35, UV.y);
			float luma = dot(rgb, vec3(0.299, 0.587, 0.114));
			vec3 molten = mix(vec3(0.95, 0.24, 0.08), vec3(1.0, 0.88, 0.36), smoothstep(0.25, 0.72, luma));
			rgb = mix(rgb, molten, blade_mask * blade_heat * (0.42 + edge * 0.45));
		}

		// 外轮廓动态环境天光 / 状态能量边缘光
		rgb = mix(rgb, rim_color.rgb, edge * rim_strength);

		// 受击 / 格挡弹反剪影闪光
		rgb = mix(rgb, flash_color.rgb, hit_flash);

		COLOR = vec4(rgb, tex.a) * COLOR;
	}
}
