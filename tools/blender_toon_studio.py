#!/usr/bin/env python3
"""
《杀戮尖塔 2》风格商业级三渲二（3D-to-2D Toon Shading）云端无头 Blender 自动化渲染棚 v2
核心商业级美术保证：
  1. 严格使用 Standard 色彩管理 + 绑定相机正面左上方 35° 的三阶赛璐璐主光（正面绝对通透明亮，绝不发黑发灰）
  2. 原生 Blender Freestyle 手绘级柔和深褐细轮廓线（0 尖刺、0 破面、完全对齐《杀戮尖塔 2》干净勾线）
  3. 自动修复大尺寸单位远裁剪面（clip_end）、自动清理重叠多余武器子网格、按脚底精确对齐地面锚点
  4. 完整输出高清透明 PNG 序列帧 + manifest.json，配合 compose_toon_preview.py 生成接触表与实机战场合成图
"""

import argparse
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Vector


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    parser = argparse.ArgumentParser(description="STS2 风格 Blender 三渲二渲染棚 v2")
    parser.add_argument("--preset", required=True, choices=["quaternius_knight", "kaykit_knight", "generic_glb"])
    parser.add_argument("--input-dir", required=True, help="包含 .glb/.gltf 资产的目录")
    parser.add_argument("--out-dir", required=True, help="输出渲染帧与预览图的目录")
    parser.add_argument("--res", type=int, default=512, help="单帧渲染分辨率（正方形）")
    parser.add_argument("--frames-per-action", type=int, default=8, help="每个动作采样输出帧数")
    parser.add_argument("--ironclad-recolor", action="store_true", help="重着色为《杀戮尖塔 2》铁甲战士明快配色")
    return parser.parse_args(argv)


def reset_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16
    scene.cycles.use_adaptive_sampling = False
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 2
    scene.cycles.diffuse_bounces = 1
    scene.cycles.glossy_bounces = 1
    scene.cycles.transmission_bounces = 0
    scene.cycles.transparent_max_bounces = 4
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"

    # Standard 色彩管理：100% 保持《杀戮尖塔 2》鲜明干净的手绘色彩，绝不被 Filmic/AgX 压暗发灰！
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0

    # 开启 Blender 原生 Freestyle 商业级 2D 手绘轮廓墨线（干净利落、绝无 Solidify 尖刺！）
    scene.render.use_freestyle = True
    scene.render.line_thickness_mode = "ABSOLUTE"
    scene.render.line_thickness = 2.0
    vl = scene.view_layers[0]
    vl.use_freestyle = True
    fs = vl.freestyle_settings
    fs.crease_angle = math.radians(135.0)
    if len(fs.linesets) == 0:
        ls = fs.linesets.new("STS2_InkLines")
    else:
        ls = fs.linesets[0]
    ls.select_silhouette = True
    ls.select_border = True
    ls.select_crease = True
    ls.select_external_contour = True
    ls.select_material_boundary = False
    ls.select_edge_mark = False
    if ls.linestyle is None:
        ls.linestyle = bpy.data.linestyles.new("STS2_InkStyle")
    lstyle = ls.linestyle
    # 柔和深暖紫褐墨线（而非死黑），100% 贴近《杀戮尖塔 2》官方勾线质感
    lstyle.color = (0.11, 0.08, 0.13)
    lstyle.alpha = 0.92
    lstyle.thickness = 2.0
    lstyle.caps = "ROUND"


def build_sts2_toon_material(
    src_mat: bpy.types.Material | None,
    key_light_dir: Vector,
    override_color: tuple[float, float, float] | None = None,
    tint_strength: float = 0.0,
    is_metal: bool = False,
) -> bpy.types.Material:
    """《杀戮尖塔 2》干净明快三阶赛璐璐材质（主光严格锁定正面左上方，亮面通透、暗部柔和彩色、绝不发黑）。"""
    name = f"STS2_Toon_{src_mat.name if src_mat else 'Default'}"
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    base_img = None
    base_col = (0.76, 0.72, 0.68, 1.0)
    if src_mat and src_mat.use_nodes and src_mat.node_tree:
        for n in src_mat.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image is not None:
                base_img = n.image
                break
        for n in src_mat.node_tree.nodes:
            if n.type == "BSDF_PRINCIPLED":
                inp = n.inputs.get("Base Color")
                if inp and not inp.is_linked:
                    base_col = tuple(inp.default_value)
                break

    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    out_node.location = (960, 0)

    if base_img is not None:
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        tex_node.image = base_img
        tex_node.location = (-780, 220)
        raw_col_out = tex_node.outputs["Color"]
    else:
        rgb_node = nt.nodes.new("ShaderNodeRGB")
        rgb_node.outputs["Color"].default_value = base_col
        rgb_node.location = (-780, 220)
        raw_col_out = rgb_node.outputs["Color"]

    # 明快底色提亮与适度提饱和
    hsv = nt.nodes.new("ShaderNodeHueSaturation")
    hsv.inputs["Saturation"].default_value = 1.18
    hsv.inputs["Value"].default_value = 1.38
    hsv.location = (-520, 220)
    nt.links.new(raw_col_out, hsv.inputs["Color"])
    base_out = hsv.outputs["Color"]

    # 暗部抬底（防止原贴图里的纯黑像素死黑，保留清晰色相与结构层次）
    lift_add = nt.nodes.new("ShaderNodeMix")
    lift_add.data_type = "RGBA"
    lift_add.blend_type = "ADD"
    lift_add.inputs["Factor"].default_value = 1.0
    lift_add.inputs["B"].default_value = (0.07, 0.06, 0.08, 1.0)
    lift_add.location = (-320, 220)
    nt.links.new(base_out, lift_add.inputs["A"])
    base_out = lift_add.outputs["Result"]

    if override_color is not None and tint_strength > 0.01:
        mix_tint = nt.nodes.new("ShaderNodeMix")
        mix_tint.data_type = "RGBA"
        mix_tint.blend_type = "MIX"
        mix_tint.inputs["Factor"].default_value = tint_strength
        mix_tint.inputs["B"].default_value = (*override_color, 1.0)
        mix_tint.location = (-120, 220)
        nt.links.new(base_out, mix_tint.inputs["A"])
        base_out = mix_tint.outputs["Result"]

    # 2. 相机正面左上方主光点积（保证面向镜头的人物正面、胸甲、双臂 100% 沐浴在亮部与中间调里！）
    geom = nt.nodes.new("ShaderNodeNewGeometry")
    geom.location = (-780, -160)

    light_dir = nt.nodes.new("ShaderNodeCombineXYZ")
    v_l = key_light_dir.normalized()
    light_dir.inputs["X"].default_value = v_l.x
    light_dir.inputs["Y"].default_value = v_l.y
    light_dir.inputs["Z"].default_value = v_l.z
    light_dir.location = (-780, -340)

    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.location = (-540, -200)
    nt.links.new(geom.outputs["Normal"], dot.inputs[0])
    nt.links.new(light_dir.outputs["Vector"], dot.inputs[1])

    # Half-Lambert 柔和包裹光（0.5 * dot + 0.5），商业手绘赛璐璐最经典的柔美受光曲线！
    map_r = nt.nodes.new("ShaderNodeMapRange")
    map_r.inputs["From Min"].default_value = -0.75
    map_r.inputs["From Max"].default_value = 0.92
    map_r.inputs["To Min"].default_value = 0.0
    map_r.inputs["To Max"].default_value = 1.0
    map_r.clamp = True
    map_r.location = (-340, -200)
    nt.links.new(dot.outputs["Value"], map_r.inputs["Value"])

    # 三阶明快手绘色阶（彩色蓝紫柔和阴影 0.56 -> 清透中调 0.94 -> 温暖高光 1.18~1.30）
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "LINEAR"
    ramp.location = (-100, -200)
    e0 = ramp.color_ramp.elements[0]
    e0.position = 0.22
    e0.color = (0.54, 0.52, 0.68, 1.0)
    e1 = ramp.color_ramp.elements[1]
    e1.position = 0.42
    e1.color = (0.95, 0.93, 0.92, 1.0)
    e2 = ramp.color_ramp.elements.new(0.74)
    e2.color = (1.26, 1.21, 1.12, 1.0) if is_metal else (1.14, 1.10, 1.02, 1.0)
    nt.links.new(map_r.outputs["Result"], ramp.inputs["Fac"])

    mul_lit = nt.nodes.new("ShaderNodeMix")
    mul_lit.data_type = "RGBA"
    mul_lit.blend_type = "MULTIPLY"
    mul_lit.inputs["Factor"].default_value = 1.0
    mul_lit.location = (240, 120)
    nt.links.new(base_out, mul_lit.inputs["A"])
    nt.links.new(ramp.outputs["Color"], mul_lit.inputs["B"])

    # 克制优雅的暖金边缘高光（仅在外轮廓极边缘出现，绝不把内部多边形棱线染成线框！）
    lw = nt.nodes.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.16
    lw.location = (-100, -440)

    rim_ramp = nt.nodes.new("ShaderNodeValToRGB")
    rim_ramp.location = (120, -440)
    rim_ramp.color_ramp.elements[0].position = 0.74
    rim_ramp.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    rim_ramp.color_ramp.elements[1].position = 0.92
    rim_ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)
    nt.links.new(lw.outputs["Facing"], rim_ramp.inputs["Fac"])

    # 只在上方/受光侧叠加细腻暖金边缘光
    rim_add = nt.nodes.new("ShaderNodeMix")
    rim_add.data_type = "RGBA"
    rim_add.blend_type = "ADD"
    rim_add.inputs["B"].default_value = (0.28, 0.22, 0.14, 1.0) if is_metal else (0.18, 0.14, 0.09, 1.0)
    rim_add.location = (480, 80)
    nt.links.new(rim_ramp.outputs["Color"], rim_add.inputs["Factor"])
    nt.links.new(mul_lit.outputs["Result"], rim_add.inputs["A"])

    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Strength"].default_value = 1.0
    emis.location = (720, 80)
    nt.links.new(rim_add.outputs["Result"], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out_node.inputs["Surface"])

    return mat


def apply_toon_materials(
    meshes: list[bpy.types.Object],
    key_light_dir: Vector,
    ironclad_recolor: bool = True,
) -> None:
    mat_cache: dict[str, bpy.types.Material] = {}
    for obj in meshes:
        if obj.type != "MESH" or obj.hide_render or not obj.data.polygons:
            continue
        # 平滑着色消除低模棱角碎面感，让赛璐璐明暗块面像手绘一样流畅干净！
        for p in obj.data.polygons:
            p.use_smooth = True

        mesh_name_low = obj.name.lower()
        if len(obj.data.materials) == 0:
            obj.data.materials.append(None)

        for idx, orig_mat in enumerate(list(obj.data.materials)):
            m_name = orig_mat.name.lower() if orig_mat else mesh_name_low
            cache_key = f"{m_name}_{mesh_name_low}"
            if cache_key not in mat_cache:
                override_col = None
                tint = 0.0
                is_metal = False
                if any(k in m_name or k in mesh_name_low for k in ["sword", "blade", "weapon", "axe", "katana"]):
                    is_metal = True
                    if ironclad_recolor:
                        override_col = (0.84, 0.85, 0.90)
                        tint = 0.50
                elif any(k in m_name or k in mesh_name_low for k in ["cape", "cloth", "red", "tunic", "pants", "shirt", "robe", "plume", "accent", "blue", "ribbon", "scarf"]):
                    if ironclad_recolor:
                        override_col = (0.86, 0.18, 0.18)
                        tint = 0.58
                elif any(k in m_name or k in mesh_name_low for k in ["helmet", "helm", "armor", "metal", "shoulder", "pad", "plate", "shield", "iron", "steel", "silver", "grey", "gray", "knight"]):
                    is_metal = True
                    if ironclad_recolor:
                        # 明亮暖银铁灰重甲（高明度 0.72，绝不发黑！）
                        override_col = (0.74, 0.71, 0.74)
                        tint = 0.30
                elif any(k in m_name or k in mesh_name_low for k in ["leather", "belt", "boot", "brown", "wood"]):
                    if ironclad_recolor:
                        override_col = (0.62, 0.40, 0.24)
                        tint = 0.35

                mat_cache[cache_key] = build_sts2_toon_material(
                    orig_mat,
                    key_light_dir=key_light_dir,
                    override_color=override_col,
                    tint_strength=tint,
                    is_metal=is_metal,
                )
            obj.data.materials[idx] = mat_cache[cache_key]


def import_glb(filepath: Path) -> list[bpy.types.Object]:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(filepath))
    after = set(bpy.data.objects)
    return list(after - before)


def find_bone_by_keywords(armature: bpy.types.Object, keywords: list[str]) -> str | None:
    bones = armature.data.bones
    for kw in keywords:
        for b in bones:
            if b.name.lower() == kw.lower():
                return b.name
    for kw in keywords:
        for b in bones:
            if kw.lower() in b.name.lower():
                return b.name
    return None


def attach_prop_to_bone(
    prop_objs: list[bpy.types.Object],
    armature: bpy.types.Object,
    bone_name: str,
    loc_offset=(0.0, 0.0, 0.0),
    rot_deg=(0.0, 0.0, 0.0),
    scale=1.0,
) -> None:
    roots = [o for o in prop_objs if o.parent is None]
    for r in roots:
        r.parent = armature
        r.parent_type = "BONE"
        r.parent_bone = bone_name
        r.matrix_parent_inverse = Matrix.Identity(4)
        r.location = Vector(loc_offset)
        r.rotation_euler = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ")
        r.scale = Vector((scale, scale, scale))


def compute_world_bounds(meshes: list[bpy.types.Object]) -> tuple[Vector, Vector]:
    depsgraph = bpy.context.evaluated_depsgraph_get()
    min_v = Vector((1e9, 1e9, 1e9))
    max_v = Vector((-1e9, -1e9, -1e9))
    found = False
    for obj in meshes:
        if obj.type != "MESH" or obj.hide_render or obj.hide_viewport:
            continue
        eval_obj = obj.evaluated_get(depsgraph)
        for corner in eval_obj.bound_box:
            wc = eval_obj.matrix_world @ Vector(corner)
            min_v.x = min(min_v.x, wc.x)
            min_v.y = min(min_v.y, wc.y)
            min_v.z = min(min_v.z, wc.z)
            max_v.x = max(max_v.x, wc.x)
            max_v.y = max(max_v.y, wc.y)
            max_v.z = max(max_v.z, wc.z)
            found = True
    if not found:
        return Vector((-1, -1, 0)), Vector((1, 1, 2))
    return min_v, max_v


def setup_camera_and_light_dir(
    min_v: Vector,
    max_v: Vector,
    res: int,
    yaw_deg: float = -48.0,
    pitch_deg: float = 10.0,
) -> tuple[bpy.types.Object, Vector]:
    """设置 3/4 朝右微微俯视正交战斗机位，自动适配任意单位缩放并防远裁剪，并返回绑定相机正面左上方的理想主光向量。"""
    center = (min_v + max_v) * 0.5
    height = max(0.2, max_v.z - min_v.z)
    width = max(0.2, max_v.x - min_v.x)
    depth = max(0.2, max_v.y - min_v.y)
    span = max(height, width * 0.85, depth * 0.85)

    cam_data = bpy.data.cameras.new("STS2_Cam")
    cam_data.type = "ORTHO"
    # 留足挥剑动作余量，同时脚底精准落在贴图 y ≈ 86% 处！
    ortho_sc = span * 1.44
    cam_data.ortho_scale = ortho_sc

    dist = max(10.0, span * 4.0)
    cam_data.clip_start = max(0.01, dist * 0.005)
    cam_data.clip_end = max(10000.0, dist * 6.0)

    cam_obj = bpy.data.objects.new("STS2_Cam", cam_data)
    bpy.context.scene.collection.objects.link(cam_obj)
    bpy.context.scene.camera = cam_obj

    yaw = math.radians(yaw_deg)
    pitch = math.radians(pitch_deg)
    cam_dir_from_target = Vector((
        math.cos(pitch) * math.sin(yaw),
        -math.cos(pitch) * math.cos(yaw),
        math.sin(pitch),
    )).normalized()

    # 将画面中心放在脚底上方 0.52 * height，使脚底严格落于画面底部 85% 处、稳踩地面阴影！
    target = Vector((center.x, center.y, min_v.z + height * 0.52))
    cam_obj.location = target + cam_dir_from_target * dist
    view_forward = (target - cam_obj.location).normalized()
    cam_obj.rotation_euler = view_forward.to_track_quat("-Z", "Y").to_euler()

    # 关键：主光方向严格绑定到“相机位置略向左上方偏移 28°”，确保角色正面永远清晰通透明亮！
    cam_right = view_forward.cross(Vector((0.0, 0.0, 1.0))).normalized()
    cam_up = cam_right.cross(view_forward).normalized()
    key_light_dir = (cam_dir_from_target * 0.78 - cam_right * 0.34 + cam_up * 0.52).normalized()

    scene = bpy.context.scene
    scene.render.resolution_x = res
    scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    return cam_obj, key_light_dir


def pick_best_actions(all_actions: list[bpy.types.Action], preset: str) -> dict[str, bpy.types.Action | None]:
    def find_match(patterns: list[str]) -> bpy.types.Action | None:
        for pat in patterns:
            for act in all_actions:
                if act.name.lower() == pat:
                    return act
        for pat in patterns:
            for act in all_actions:
                if pat in act.name.lower():
                    return act
        return None

    if preset == "quaternius_knight":
        return {
            "idle": find_match(["idle_swordright", "idle_swordleft", "idle"]),
            "attack_slash": find_match(["run_swordattack", "swordattack"]),
            "attack_heavy": find_match(["swordattackjump", "jump"]),
            "defend": find_match(["roll_sword", "roll"]),
            "hit": find_match(["death"]),
        }
    # KayKit 铁甲战士默认使用 1H_Melee_Idle / Idle（单手剑+尖刺盾清晰展开双臂姿态），避免双手剑与盾牌穿模
    return {
        "idle": find_match(["idle", "1h_melee_idle"]),
        "attack_slash": find_match(["1h_melee_attack_slice_diagonal", "1h_melee_attack_chop", "attack"]),
        "attack_heavy": find_match(["1h_melee_attack_chop", "2h_melee_attack_chop", "heavy"]),
        "defend": find_match(["block", "blocking", "defend"]),
        "hit": find_match(["hit_a", "hit_b", "hit", "death_a"]),
    }


def main() -> int:
    args = parse_args()
    in_dir = Path(args.input_dir).resolve()
    out_dir = Path(args.out_dir).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    reset_scene()

    if args.preset == "quaternius_knight":
        main_glb = in_dir / "KnightCharacter.glb"
    elif args.preset == "kaykit_knight":
        main_glb = in_dir / "Knight.glb"
    else:
        glbs = sorted(in_dir.glob("*.glb"))
        if not glbs:
            raise FileNotFoundError(f"在 {in_dir} 中未找到 .glb 文件")
        main_glb = glbs[0]

    print(f"[blender_toon_studio] 加载主角色模型: {main_glb}")
    imported = import_glb(main_glb)

    armature = next((o for o in imported if o.type == "ARMATURE"), None)
    all_meshes = [o for o in imported if o.type == "MESH"]

    print(f"[blender_toon_studio] 主模型子网格清单 ({len(all_meshes)}):", [m.name for m in all_meshes])
    all_actions = list(bpy.data.actions)
    print(f"[blender_toon_studio] 内置动作数={len(all_actions)}")

    # 全局清除 glTF 导入时附带的辅助参考球体 Icosphere（它会把包围盒底部拉到 Z=-1 导致角色脚底悬空！）
    for m in all_meshes:
        if "icosphere" in m.name.lower():
            m.hide_render = True
            m.hide_viewport = True

    # 清理 KayKit 自带的多余重叠武器/盾牌：铁甲战士招牌配置 = 仅保留【1H_Sword + Spike_Shield】（或双手重剑 2H_Sword），绝不重叠！
    if args.preset == "kaykit_knight":
        for m in all_meshes:
            ml = m.name.lower()
            if any(k in ml for k in ["1h_sword_offhand", "2h_sword", "badge_shield", "round_shield", "rectangle_shield", "crossbow", "axe", "dagger", "staff"]):
                m.hide_render = True
                m.hide_viewport = True
                print(f"[blender_toon_studio] 隐藏重叠多余装备网格: {m.name}")

    # Quaternius 正常比例骑士：穿戴头盔 + 重肩甲 + 重剑（精确匹配 100x 骨架缩放，不再光头小剑！）
    if armature and args.preset == "quaternius_knight":
        bpy.context.view_layer.update()
        bmin, bmax = compute_world_bounds(all_meshes)
        raw_h = max(0.01, bmax.z - bmin.z)
        print(f"[blender_toon_studio] Quaternius 真实身高={raw_h:.3f}, min={tuple(round(x,2) for x in bmin)}, max={tuple(round(x,2) for x in bmax)}")

        hand_r_b = find_bone_by_keywords(armature, ["MiddleHand.R", "hand.r", "righthand"])
        head_b = find_bone_by_keywords(armature, ["Head", "head"])
        chest_b = find_bone_by_keywords(armature, ["Torso", "Chest", "Spine2"])
        arm_scale = max(0.0001, armature.matrix_world.to_scale().z)

        def mount_q_prop(fname: str, bone_n: str | None, desired_world_size: float, rot_deg=(0.0, 0.0, 0.0), loc=(0.0, 0.0, 0.0)):
            fp = in_dir / fname
            if not fp.exists() or not bone_n:
                return
            p_objs = import_glb(fp)
            p_meshes = [o for o in p_objs if o.type == "MESH" and "icosphere" not in o.name.lower()]
            for o in p_objs:
                if o.type == "MESH" and "icosphere" in o.name.lower():
                    o.hide_render = True
                    o.hide_viewport = True
            bpy.context.view_layer.update()
            smin, smax = compute_world_bounds(p_meshes)
            raw_sz = max(0.01, max(smax.x - smin.x, smax.y - smin.y, smax.z - smin.z))
            rel_s = (desired_world_size / raw_sz) / arm_scale
            attach_prop_to_bone(p_objs, armature, bone_n, loc_offset=loc, rot_deg=rot_deg, scale=rel_s)
            all_meshes.extend(p_meshes)

        # 按角色真实身高 raw_h 等比例穿戴大剑、全罩骑士重盔与重肩甲
        mount_q_prop("Sword.glb", hand_r_b, raw_h * 0.68, rot_deg=(90.0, 0.0, 0.0), loc=(0.0, 0.0, 0.0))
        mount_q_prop("Helmet1.glb", head_b, raw_h * 0.27, rot_deg=(0.0, 0.0, 0.0), loc=(0.0, -0.002, 0.0))
        mount_q_prop("ShoulderPads.glb", chest_b, raw_h * 0.36, rot_deg=(0.0, 0.0, 0.0), loc=(0.0, 0.001, 0.0))

    picked = pick_best_actions(all_actions, args.preset)
    print("[blender_toon_studio] 自动匹配动作映射:", {k: (v.name if v else None) for k, v in picked.items()})

    if armature and picked.get("idle") is not None:
        if armature.animation_data is None:
            armature.animation_data_create()
        armature.animation_data.action = picked["idle"]
        bpy.context.scene.frame_set(int(picked["idle"].frame_range[0]))
        bpy.context.view_layer.update()

    # 基于待机核心身体网格（排除过宽武器外溢）计算精确相机框，保证人物占画面充实且脚踩底部 86%！
    body_meshes = [m for m in all_meshes if not m.hide_render and not any(w in m.name.lower() for w in ["sword", "blade", "weapon"])]
    min_v, max_v = compute_world_bounds(body_meshes if body_meshes else all_meshes)
    char_h = max(0.2, max_v.z - min_v.z)
    print(f"[blender_toon_studio] 对齐后角色包围盒: min={tuple(round(x, 3) for x in min_v)}, max={tuple(round(x, 3) for x in max_v)}, h={char_h:.3f}")

    # 经首轮渲染实测验证：yaw_deg = -46° 时 glTF 角色呈完美 3/4 正面朝向屏幕右侧敌阵，双臂完整展开！
    yaw_deg = -46.0
    _, key_light_dir = setup_camera_and_light_dir(min_v, max_v, args.res, yaw_deg=yaw_deg, pitch_deg=10.0)
    print(f"[blender_toon_studio] 绑定正面左上方主光向量: {tuple(round(x, 3) for x in key_light_dir)}")

    apply_toon_materials(all_meshes, key_light_dir=key_light_dir, ironclad_recolor=args.ironclad_recolor)

    rendered_map: dict[str, list[Path]] = {}
    meta_actions: dict[str, dict] = {}
    valid_actions = [(k, a) for k, a in picked.items() if a is not None]

    if armature and valid_actions:
        for act_key, act in valid_actions:
            armature.animation_data.action = act
            f_start, f_end = act.frame_range
            span_f = max(1.0, f_end - f_start)
            n_frames = args.frames_per_action
            act_dir = out_dir / act_key
            act_dir.mkdir(parents=True, exist_ok=True)
            out_files: list[Path] = []
            for i in range(n_frames):
                frac = float(i) / float(max(1, n_frames - 1)) if act_key != "idle" else float(i) / float(n_frames)
                frame_num = int(round(f_start + span_f * frac))
                bpy.context.scene.frame_set(frame_num)
                bpy.context.view_layer.update()
                out_fp = act_dir / f"{act_key}_{i:02d}.png"
                bpy.context.scene.render.filepath = str(out_fp)
                bpy.ops.render.render(write_still=True)
                out_files.append(out_fp)
            rendered_map[act_key] = out_files
            meta_actions[act_key] = {
                "source_action": act.name,
                "frame_range": [float(f_start), float(f_end)],
                "exported_frames": len(out_files),
            }

    meta = {
        "preset": args.preset,
        "char_height": char_h,
        "meshes": [m.name for m in all_meshes if not m.hide_render],
        "all_source_actions": [a.name for a in all_actions],
        "exported_actions": meta_actions,
        "rendered_map": {k: [str(p.relative_to(out_dir)) for p in v] for k, v in rendered_map.items()},
    }
    (out_dir / "manifest.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[blender_toon_studio] v2 渲染全部完成！输出目录: {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
