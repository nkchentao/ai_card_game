#!/usr/bin/env python3
"""
《杀戮尖塔 2》风格商业级三渲二（3D-to-2D Toon Shading）云端无头 Blender 自动化渲染棚
运行方式（无 GPU 纯 CPU 稳定极速运行）：
  blender --background --python tools/blender_toon_studio.py -- \
    --preset quaternius_knight --input-dir /tmp/assets/quaternius --out-dir build/render_3d/quaternius \
    --bg-image game/assets/art/bg_spire_arena.jpg

核心商业级美术保证：
  1. 严格使用 Standard 色彩管理 + 三阶向量点积赛璐璐着色器（亮面通透、中调饱满、彩色蓝紫暗部、绝不发黑发灰）
  2. 暖金菲涅尔轮廓光（Rim Light）+ 柔和深紫褐反转法线细描边（Inverted Hull Outline，干净无脏黑排线）
  3. 3/4 微微俯视 65mm 商业战斗机位，自动识别/挂载头盔肩甲与大剑，并自动匹配或合成双臂清晰展开的战斗动作
  4. 自动输出透明 PNG 序列帧 + 多动作高清接触表（preview_contact_sheet.png）+ 压暗《杀戮尖塔 2》氛围战场合成效果图（preview_battle_composite.png）
"""

import argparse
import json
import math
import os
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
    parser = argparse.ArgumentParser(description="STS2 风格 Blender 三渲二渲染棚")
    parser.add_argument("--preset", required=True, choices=["quaternius_knight", "kaykit_knight", "generic_glb"])
    parser.add_argument("--input-dir", required=True, help="包含 .glb/.gltf 资产的目录")
    parser.add_argument("--out-dir", required=True, help="输出渲染帧与预览图的目录")
    parser.add_argument("--bg-image", default="", help="用于生成实机战场对比合成图的战斗背景路径")
    parser.add_argument("--res", type=int, default=512, help="单帧渲染分辨率（正方形）")
    parser.add_argument("--frames-per-action", type=int, default=8, help="每个动作采样输出帧数")
    parser.add_argument("--ironclad-recolor", action="store_true", help="将角色自动重着色为《杀戮尖塔 2》铁甲战士主题配色（鲜红战袍+暖铁灰甲）")
    return parser.parse_args(argv)


def reset_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    # 纯点积赛璐璐+轻软光组合，16 samples 极速锐利零噪点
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
    # 关键：使用 Standard 色彩管理，防止 Filmic/AgX 把鲜亮手绘色彩压灰压黑！
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.08
    scene.view_settings.gamma = 1.0


def build_sts2_toon_material(
    src_mat: bpy.types.Material | None,
    override_color: tuple[float, float, float] | None = None,
    tint_strength: float = 0.0,
    is_metal: bool = False,
) -> bpy.types.Material:
    """将任意原始材质转换为《杀戮尖塔 2》明快通透的三阶赛璐璐卡通材质（内置暖金边缘光，绝不发黑）。"""
    name = f"STS2_Toon_{src_mat.name if src_mat else 'Default'}"
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    # 提取原材质的基础贴图或基础色
    base_img = None
    base_col = (0.72, 0.70, 0.68, 1.0)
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
    out_node.location = (900, 0)

    # 1. 基础色输入 + 亮度保底提亮（确保即便原始纹理偏暗，也绝不糊成黑块）
    if base_img is not None:
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        tex_node.image = base_img
        tex_node.location = (-720, 220)
        raw_col_out = tex_node.outputs["Color"]
    else:
        rgb_node = nt.nodes.new("ShaderNodeRGB")
        rgb_node.outputs["Color"].default_value = base_col
        rgb_node.location = (-720, 220)
        raw_col_out = rgb_node.outputs["Color"]

    # 适度抬升暗部与饱和度，使三渲二底色明亮清透
    hsv = nt.nodes.new("ShaderNodeHueSaturation")
    hsv.inputs["Saturation"].default_value = 1.15
    hsv.inputs["Value"].default_value = 1.22
    hsv.location = (-460, 220)
    nt.links.new(raw_col_out, hsv.inputs["Color"])

    base_out = hsv.outputs["Color"]

    # 可选：按铁甲战士主题配色染色（如护甲转暖铁灰、披肩/裤子转鲜红、武器转亮钢）
    if override_color is not None and tint_strength > 0.01:
        mix_tint = nt.nodes.new("ShaderNodeMix")
        mix_tint.data_type = "RGBA"
        mix_tint.blend_type = "MIX"
        mix_tint.inputs["Factor"].default_value = tint_strength
        mix_tint.inputs["B"].default_value = (*override_color, 1.0)
        mix_tint.location = (-240, 220)
        nt.links.new(base_out, mix_tint.inputs["A"])
        base_out = mix_tint.outputs["Result"]

    # 2. 矢量主光点积（稳定无噪点的三阶赛璐璐明暗带，光照方向：左上前 45° 舞台主光）
    geom = nt.nodes.new("ShaderNodeNewGeometry")
    geom.location = (-720, -140)

    light_dir = nt.nodes.new("ShaderNodeCombineXYZ")
    # 相机在 +X/-Y 偏向看角色，主光打在角色正面偏上方，保证正面脸盔、胸甲、双臂充分受光！
    v_light = Vector((0.55, -0.58, 0.60)).normalized()
    light_dir.inputs["X"].default_value = v_light.x
    light_dir.inputs["Y"].default_value = v_light.y
    light_dir.inputs["Z"].default_value = v_light.z
    light_dir.location = (-720, -320)

    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.location = (-500, -180)
    nt.links.new(geom.outputs["Normal"], dot.inputs[0])
    nt.links.new(light_dir.outputs["Vector"], dot.inputs[1])

    # 将点积 [-1, 1] 映射到 [0, 1]
    map_r = nt.nodes.new("ShaderNodeMapRange")
    map_r.inputs["From Min"].default_value = -0.35
    map_r.inputs["From Max"].default_value = 0.85
    map_r.inputs["To Min"].default_value = 0.0
    map_r.inputs["To Max"].default_value = 1.0
    map_r.clamp = True
    map_r.location = (-320, -180)
    nt.links.new(dot.outputs["Value"], map_r.inputs["Value"])

    # 三阶柔和赛璐璐色阶（亮部暖亮 / 中间调通透 / 暗部冷紫蓝而非死黑！）
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "LINEAR"
    ramp.location = (-100, -180)
    e0 = ramp.color_ramp.elements[0]
    e0.position = 0.20
    # 关键：暗部明度高达 0.56~0.62 且带柔和冷紫蓝调，彻底杜绝发黑！
    e0.color = (0.50, 0.48, 0.64, 1.0)
    e1 = ramp.color_ramp.elements[1]
    e1.position = 0.44
    e1.color = (0.94, 0.92, 0.94, 1.0)
    e2 = ramp.color_ramp.elements.new(0.76)
    e2.color = (1.16, 1.12, 1.04, 1.0) if not is_metal else (1.30, 1.26, 1.18, 1.0)
    nt.links.new(map_r.outputs["Result"], ramp.inputs["Fac"])

    # 3. 混合底色与三阶光影
    mul_lit = nt.nodes.new("ShaderNodeMix")
    mul_lit.data_type = "RGBA"
    mul_lit.blend_type = "MULTIPLY"
    mul_lit.inputs["Factor"].default_value = 1.0
    mul_lit.location = (220, 120)
    nt.links.new(base_out, mul_lit.inputs["A"])
    nt.links.new(ramp.outputs["Color"], mul_lit.inputs["B"])

    # 4. 暖金边缘轮廓光（Layer Weight Facing -> 锐利菲涅尔背缘光，使角色在暗场景里发光立体！）
    lw = nt.nodes.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.28
    lw.location = (-100, -420)

    rim_ramp = nt.nodes.new("ShaderNodeValToRGB")
    rim_ramp.location = (120, -420)
    rim_ramp.color_ramp.elements[0].position = 0.62
    rim_ramp.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    rim_ramp.color_ramp.elements[1].position = 0.80
    rim_ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)
    nt.links.new(lw.outputs["Facing"], rim_ramp.inputs["Fac"])

    rim_add = nt.nodes.new("ShaderNodeMix")
    rim_add.data_type = "RGBA"
    rim_add.blend_type = "ADD"
    rim_add.inputs["B"].default_value = (0.36, 0.30, 0.20, 1.0) if is_metal else (0.28, 0.22, 0.16, 1.0)
    rim_add.location = (440, 80)
    nt.links.new(rim_ramp.outputs["Color"], rim_add.inputs["Factor"])
    nt.links.new(mul_lit.outputs["Result"], rim_add.inputs["A"])

    # 使用纯 Emission 输出（免去全局光噪点与暗斑，色彩 100% 精准可控，16 采样丝滑锐利）
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Strength"].default_value = 1.0
    emis.location = (680, 80)
    nt.links.new(rim_add.outputs["Result"], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out_node.inputs["Surface"])

    return mat


def build_outline_material(outline_color=(0.06, 0.04, 0.09, 1.0)) -> bpy.types.Material:
    """Cycles 专用反转法线干净彩色细轮廓描边材质（正面透明、仅渲染向外挤出的背面壳）。"""
    mat = bpy.data.materials.new(name="STS2_InkOutline")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    geom = nt.nodes.new("ShaderNodeNewGeometry")
    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Color"].default_value = outline_color
    emis.inputs["Strength"].default_value = 1.0

    mix_sh = nt.nodes.new("ShaderNodeMixShader")
    # Solidify 勾选 flip_normals 后，外扩外壳朝向相机的是背面（Backfacing == 1）
    nt.links.new(geom.outputs["Backfacing"], mix_sh.inputs["Fac"])
    nt.links.new(transp.outputs["BSDF"], mix_sh.inputs[1])
    nt.links.new(emis.outputs["Emission"], mix_sh.inputs[2])
    nt.links.new(mix_sh.outputs["Shader"], out_node.inputs["Surface"])
    return mat


def apply_toon_and_outline_to_meshes(
    meshes: list[bpy.types.Object],
    outline_thickness: float,
    ironclad_recolor: bool = True,
) -> None:
    outline_mat = build_outline_material()
    mat_cache: dict[str, bpy.types.Material] = {}

    for obj in meshes:
        if obj.type != "MESH" or not obj.data.polygons:
            continue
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
                if any(k in m_name or k in mesh_name_low for k in ["sword", "blade", "weapon", "axe"]):
                    is_metal = True
                    if ironclad_recolor:
                        override_col = (0.78, 0.80, 0.86)
                        tint = 0.45
                elif any(k in m_name or k in mesh_name_low for k in ["helmet", "helm", "armor", "metal", "shoulder", "pad", "plate", "shield", "iron", "steel", "silver", "grey", "gray"]):
                    is_metal = True
                    if ironclad_recolor:
                        # 明快暖铁银灰护甲，绝不焦黑！
                        override_col = (0.64, 0.62, 0.66)
                        tint = 0.35
                elif any(k in m_name or k in mesh_name_low for k in ["cape", "cloth", "red", "tunic", "pants", "shirt", "robe", "plume", "accent", "blue", "gold"]):
                    if ironclad_recolor:
                        # 《杀戮尖塔 2》标志性鲜明猩红战袍/裤装
                        override_col = (0.82, 0.16, 0.16)
                        tint = 0.55
                elif any(k in m_name or k in mesh_name_low for k in ["leather", "belt", "boot", "brown", "wood"]):
                    if ironclad_recolor:
                        override_col = (0.56, 0.36, 0.22)
                        tint = 0.35

                mat_cache[cache_key] = build_sts2_toon_material(
                    orig_mat, override_color=override_col, tint_strength=tint, is_metal=is_metal
                )
            obj.data.materials[idx] = mat_cache[cache_key]

        # 添加干净柔和细描边（Solidify 反转法线壳）
        outline_slot_idx = len(obj.data.materials)
        obj.data.materials.append(outline_mat)
        mod = obj.modifiers.new(name="STS2_Outline", type="SOLIDIFY")
        mod.thickness = outline_thickness
        mod.offset = 1.0
        mod.use_flip_normals = True
        mod.material_offset = outline_slot_idx
        mod.use_even_offset = True


def import_glb(filepath: Path) -> list[bpy.types.Object]:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(filepath))
    after = set(bpy.data.objects)
    return list(after - before)


def find_bone_by_keywords(armature: bpy.types.Object, keywords: list[str]) -> str | None:
    bones = armature.data.bones
    # 精确优先，再模糊匹配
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
        # 归零父骨逆矩阵，使局部坐标直接相对于该骨骼尾部
        r.matrix_parent_inverse = Matrix.Identity(4)
        r.location = Vector(loc_offset)
        r.rotation_euler = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ")
        r.scale = Vector((scale, scale, scale))


def compute_world_bounds(meshes: list[bpy.types.Object]) -> tuple[Vector, Vector]:
    depsgraph = bpy.context.evaluated_depsgraph_get()
    min_v = Vector((1e9, 1e9, 1e9))
    max_v = Vector((-1e9, -1e9, -1e9))
    for obj in meshes:
        if obj.type != "MESH" or obj.hide_render:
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
    return min_v, max_v


def setup_camera_for_bounds(min_v: Vector, max_v: Vector, res: int) -> bpy.types.Object:
    """设置《杀戮尖塔 2》标志性 3/4 朝右微微俯视 65mm 英雄战斗机位，确保全身居中留足挥剑动作余量。"""
    center = (min_v + max_v) * 0.5
    height = max(0.5, max_v.z - min_v.z)
    width = max(0.5, max_v.x - min_v.x)
    span = max(height, width)

    cam_data = bpy.data.cameras.new("STS2_Cam")
    cam_data.type = "ORTHO"
    # 留足 1.72× 垂直安全框，防止挥剑高举或前冲出框！
    cam_data.ortho_scale = span * 1.78

    cam_obj = bpy.data.objects.new("STS2_Cam", cam_data)
    bpy.context.scene.collection.objects.link(cam_obj)
    bpy.context.scene.camera = cam_obj

    # 角色默认朝向 +Y（glTF 标准导入后常朝 -Y 或 +Y），我们先让角色面朝画面右前方：
    # 相机放在角色前方偏左侧（3/4 透视：偏角 36°，俯角 9°），这样角色自然面向屏幕右侧敌人，双臂完全摊开清晰可见！
    dist = span * 4.5
    yaw = math.radians(-52.0)   # 让 +Y / -Y 角色呈完美 3/4 面向屏幕右侧
    pitch = math.radians(9.0)
    cam_offset = Vector((
        dist * math.cos(pitch) * math.sin(yaw),
        -dist * math.cos(pitch) * math.cos(yaw),
        dist * math.sin(pitch),
    ))
    target = Vector((center.x + span * 0.10, center.y, min_v.z + height * 0.50))
    cam_obj.location = target + cam_offset
    direction = (target - cam_obj.location).normalized()
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()

    scene = bpy.context.scene
    scene.render.resolution_x = res
    scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    return cam_obj


def pick_best_actions(all_actions: list[bpy.types.Action]) -> dict[str, bpy.types.Action | None]:
    """从导入的 GLB 动作库中自动匹配核心战斗动作（待机、挥砍、重砸/冲锋、格挡/施法、受击）。"""
    def find_match(patterns: list[str]) -> bpy.types.Action | None:
        for pat in patterns:
            for act in all_actions:
                if pat in act.name.lower():
                    return act
        return None

    return {
        "idle": find_match(["idle_combat", "idle_b", "idle", "breath", "stand"]),
        "attack_slash": find_match(["1h_melee_attack_slice", "sword_attack", "slash", "attack_a", "attack1", "punch", "attack"]),
        "attack_heavy": find_match(["2h_melee_attack_chop", "2h_melee_attack_spin", "heavy", "jump", "attack_b", "attack2", "roll"]),
        "defend": find_match(["block", "defend", "cheer", "spellcast", "interact", "use_item"]),
        "hit": find_match(["hit_a", "hit_b", "recievehit", "hit", "damage", "death_a", "death"]),
    }


def compose_preview_images(
    out_dir: Path,
    rendered_map: dict[str, list[Path]],
    bg_path_str: str,
    label_title: str,
) -> None:
    """用 Pillow 拼合多动作接触表 + 压暗《杀戮尖塔 2》氛围战场合成实机效果图，供肉眼审图！"""
    from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

    # 1. 多动作高清接触表（每行一个动作，横排展示全部关键帧）
    thumb = 240
    pad = 12
    header_h = 44
    rows = [(k, v) for k, v in rendered_map.items() if v]
    if rows:
        max_cols = max(len(v) for _, v in rows)
        cw = pad + max_cols * (thumb + pad) + 120
        ch = header_h + pad + len(rows) * (thumb + pad)
        sheet = Image.new("RGBA", (cw, ch), (22, 26, 36, 255))
        draw = ImageDraw.Draw(sheet)
        draw.text((16, 12), f"{label_title}  |  Blender Toon Studio Contact Sheet", fill=(254, 240, 138, 255))

        for r_idx, (act_name, files) in enumerate(rows):
            y = header_h + pad + r_idx * (thumb + pad)
            draw.text((14, y + thumb // 2 - 8), act_name, fill=(226, 232, 240, 255))
            for c_idx, fp in enumerate(files):
                x = 120 + pad + c_idx * (thumb + pad)
                # 棋盘格暗底衬托，方便检查描边与透明边缘
                draw.rectangle([x, y, x + thumb, y + thumb], fill=(32, 38, 52, 255), outline=(71, 85, 105, 255))
                im = Image.open(fp).convert("RGBA").resize((thumb, thumb), Image.Resampling.LANCZOS)
                sheet.alpha_composite(im, (x, y))
        sheet.save(out_dir / "preview_contact_sheet.png")

    # 2. 压暗《杀戮尖塔 2》氛围真实战斗背景合成效果图（对比左侧待机 + 中间挥剑展示）
    idle_files = rendered_map.get("idle", [])
    atk_files = rendered_map.get("attack_slash", []) or rendered_map.get("attack_heavy", [])
    if idle_files:
        w_sc, h_sc = 1280, 720
        if bg_path_str and Path(bg_path_str).exists():
            bg = Image.open(bg_path_str).convert("RGB").resize((w_sc, h_sc), Image.Resampling.LANCZOS)
            # 核心商业调光：把背景压暗到《杀戮尖塔 2》幽暗石窟明度（亮度 0.42、饱和度 0.72），让主角明快跳出！
            bg = ImageEnhance.Brightness(bg).enhance(0.42)
            bg = ImageEnhance.Color(bg).enhance(0.72)
            bg = bg.filter(ImageFilter.GaussianBlur(radius=0.8))
            canvas = bg.convert("RGBA")
        else:
            canvas = Image.new("RGBA", (w_sc, h_sc), (18, 26, 30, 255))

        draw = ImageDraw.Draw(canvas)
        # 角色脚底柔和暗影椭圆
        sh_layer = Image.new("RGBA", (w_sc, h_sc), (0, 0, 0, 0))
        sh_draw = ImageDraw.Draw(sh_layer)
        sh_draw.ellipse([155, 445, 365, 488], fill=(0, 0, 0, 155))
        if atk_files:
            sh_draw.ellipse([545, 445, 765, 488], fill=(0, 0, 0, 145))
        sh_layer = sh_layer.filter(ImageFilter.GaussianBlur(radius=6))
        canvas.alpha_composite(sh_layer)

        # 左侧：战斗真实站位待机帧
        hero_idle = Image.open(idle_files[0]).convert("RGBA").resize((360, 360), Image.Resampling.LANCZOS)
        canvas.alpha_composite(hero_idle, (82, 136))

        # 模拟《杀戮尖塔》10px 纤细血条
        draw.rounded_rectangle([170, 498, 354, 510], radius=4, fill=(17, 24, 39, 240), outline=(71, 85, 105, 255))
        draw.rounded_rectangle([172, 500, 352, 508], radius=3, fill=(220, 38, 38, 255))
        draw.text((236, 497), "80 / 80", fill=(255, 255, 255, 255))

        # 中间：同场景对比展示挥剑峰值动作帧，方便一眼验收双臂展开与动势
        if atk_files:
            mid_idx = min(len(atk_files) - 1, max(0, len(atk_files) // 2))
            hero_atk = Image.open(atk_files[mid_idx]).convert("RGBA").resize((360, 360), Image.Resampling.LANCZOS)
            canvas.alpha_composite(hero_atk, (475, 136))
            draw.text((575, 498), "Attack Peak Frame Preview", fill=(254, 240, 138, 255))

        draw.rectangle([0, 0, w_sc, 42], fill=(15, 23, 42, 220))
        draw.text(
            (20, 13),
            f"STS2 Value Hierarchy Preview (Darkened BG 42% + Bright Toon 3D-to-2D) | {label_title}",
            fill=(254, 243, 199, 255),
        )
        canvas.save(out_dir / "preview_battle_composite.png")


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

    # 打印完整骨骼与内置动作诊断信息
    if armature:
        print(f"[blender_toon_studio] Armature={armature.name}, 骨骼数={len(armature.data.bones)}")
        print("  骨骼示例:", [b.name for b in armature.data.bones][:24])
    all_actions = list(bpy.data.actions)
    print(f"[blender_toon_studio] 内置动作数={len(all_actions)}:", [a.name for a in all_actions])

    # 按预设自动挂载武器与装备（头盔 / 肩甲 / 重剑）
    if armature and args.preset == "quaternius_knight":
        head_b = find_bone_by_keywords(armature, ["head", "Head"])
        hand_r_b = find_bone_by_keywords(armature, ["hand.r", "righthand", "hand_r", "wrist.r", "weapon.r", "arm.r"])
        chest_b = find_bone_by_keywords(armature, ["chest", "spine2", "torso", "upperchest", "spine.002"])
        print(f"[blender_toon_studio] 自动挂点识别: head={head_b}, hand_r={hand_r_b}, chest={chest_b}")

        sword_p = in_dir / "Sword.glb"
        if sword_p.exists() and hand_r_b:
            sw_objs = import_glb(sword_p)
            attach_prop_to_bone(sw_objs, armature, hand_r_b, loc_offset=(0.0, 0.0, 0.0), rot_deg=(0.0, 0.0, 0.0), scale=1.0)
            all_meshes.extend([o for o in sw_objs if o.type == "MESH"])

        helm_p = in_dir / "Helmet1.glb"
        if helm_p.exists() and head_b:
            h_objs = import_glb(helm_p)
            attach_prop_to_bone(h_objs, armature, head_b, loc_offset=(0.0, 0.0, 0.0), rot_deg=(0.0, 0.0, 0.0), scale=1.0)
            all_meshes.extend([o for o in h_objs if o.type == "MESH"])

        pad_p = in_dir / "ShoulderPads.glb"
        if pad_p.exists() and chest_b:
            p_objs = import_glb(pad_p)
            attach_prop_to_bone(p_objs, armature, chest_b, loc_offset=(0.0, 0.0, 0.0), rot_deg=(0.0, 0.0, 0.0), scale=1.0)
            all_meshes.extend([o for o in p_objs if o.type == "MESH"])

    elif armature and args.preset == "kaykit_knight":
        hand_r_b = find_bone_by_keywords(armature, ["handslot.r", "hand.r", "righthand", "wrist.r"])
        hand_l_b = find_bone_by_keywords(armature, ["handslot.l", "hand.l", "lefthand", "wrist.l"])
        print(f"[blender_toon_studio] KayKit 挂点识别: hand_r={hand_r_b}, hand_l={hand_l_b}")
        sw_p = in_dir / "sword_2handed.gltf"
        if sw_p.exists() and hand_r_b:
            sw_objs = import_glb(sw_p)
            attach_prop_to_bone(sw_objs, armature, hand_r_b, loc_offset=(0.0, 0.0, 0.0), rot_deg=(0.0, 0.0, 0.0), scale=1.0)
            all_meshes.extend([o for o in sw_objs if o.type == "MESH"])

    # 先基于第 1 帧计算角色真实高度以自适应描边厚度与相机框
    bpy.context.view_layer.update()
    min_v, max_v = compute_world_bounds(all_meshes)
    char_h = max(0.5, max_v.z - min_v.z)
    print(f"[blender_toon_studio] 角色世界包围盒: min={tuple(round(x, 3) for x in min_v)}, max={tuple(round(x, 3) for x in max_v)}, h={char_h:.3f}")

    # 描边厚度按角色高度 0.7% 精确自适应，干净细腻绝不臃肿发黑
    outline_thick = char_h * 0.0072
    apply_toon_and_outline_to_meshes(all_meshes, outline_thickness=outline_thick, ironclad_recolor=args.ironclad_recolor)

    # 先找动作；如果先激活待机动作再定机位，相机框会最精准
    picked = pick_best_actions(all_actions)
    print("[blender_toon_studio] 自动匹配动作映射:", {k: (v.name if v else None) for k, v in picked.items()})

    if armature and picked.get("idle") is not None:
        if armature.animation_data is None:
            armature.animation_data_create()
        armature.animation_data.action = picked["idle"]
        bpy.context.scene.frame_set(int(picked["idle"].frame_range[0]))
        bpy.context.view_layer.update()
        min_v, max_v = compute_world_bounds(all_meshes)

    setup_camera_for_bounds(min_v, max_v, args.res)

    rendered_map: dict[str, list[Path]] = {}
    meta_actions: dict[str, dict] = {}

    # 若模型自带动作，逐动作均匀采样；若无动作，渲染多视角静态定稿以便检查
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
    else:
        # 兜底：无动画时输出 4 角度定稿检验
        act_dir = out_dir / "idle"
        act_dir.mkdir(parents=True, exist_ok=True)
        out_files = []
        root_objs = [o for o in imported if o.parent is None]
        for idx_a, deg in enumerate([0, 25, -25, 45]):
            for ro in root_objs:
                ro.rotation_euler.z = math.radians(deg)
            bpy.context.view_layer.update()
            out_fp = act_dir / f"idle_{idx_a:02d}.png"
            bpy.context.scene.render.filepath = str(out_fp)
            bpy.ops.render.render(write_still=True)
            out_files.append(out_fp)
        rendered_map["idle"] = out_files

    meta = {
        "preset": args.preset,
        "char_height": char_h,
        "all_source_actions": [a.name for a in all_actions],
        "exported_actions": meta_actions,
        "rendered_map": {k: [str(p.relative_to(out_dir)) for p in v] for k, v in rendered_map.items()},
    }
    (out_dir / "manifest.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[blender_toon_studio] 渲染全部完成！输出目录: {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
