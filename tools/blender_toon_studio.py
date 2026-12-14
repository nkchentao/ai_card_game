#!/usr/bin/env python3
"""
《杀戮尖塔 2》西方魔幻手绘风（Painterly Dark Fantasy）7 头身成人比例 3D-to-2D 云端无头 Blender 商业渲染棚 v3
专为成人硬朗比例（如 Mixamo Paladin / 混元 3D / Tripo3D 7 头身写实奇幻角色）打造：
  1. 完整保留并强化高精贴图纹理 + 法线贴图（Normal Map）装甲雕刻立体感 + 程序化手绘油画笔触微颗粒（Painterly Grain）
  2. 绑定相机正面左上方 32° 暖金火把主光 + 冷蓝紫尖塔环境暗部 + 金属高光锐点（Blinn-Phong Specular），彻底杜绝黑糊与低幼扁平卡通感
  3. 1.45px 精致柔和深褐 Freestyle 手绘墨线（只勾勒外轮廓与主要装甲折痕，极度耐看）
  4. 自动合并多文件独立动作 GLB（anim_idle_combat / anim_attack_slash / anim_cast / anim_hit_heavy / anim_death）至同一骨架，
     自动校验是否自带武器或精准挂载西方魔幻重剑，稳定输出高清透明 PNG 序列帧与 manifest.json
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
    parser = argparse.ArgumentParser(description="STS2 西方魔幻手绘风 Blender 渲染棚 v3")
    parser.add_argument("--preset", required=True, choices=["paladin_sts2", "quaternius_knight", "kaykit_knight", "generic_glb"])
    parser.add_argument("--input-dir", required=True, help="包含主角色与动作 .glb 的目录")
    parser.add_argument("--out-dir", required=True, help="输出渲染帧与 manifest.json 的目录")
    parser.add_argument("--res", type=int, default=512, help="单帧渲染分辨率")
    parser.add_argument("--frames-per-action", type=int, default=8, help="每套动作采样帧数")
    parser.add_argument("--ironclad-recolor", action="store_true", help="调色为《杀戮尖塔 2》铁甲战士西方魔幻红银金战甲配色")
    return parser.parse_args(argv)


def reset_scene(line_thickness: float = 1.45) -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 20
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

    # Standard 色彩管理：让西方魔幻手绘质感色彩饱满通透，不被 Filmic 压成死灰
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.04
    scene.view_settings.gamma = 1.0

    # 精致细腻的西方魔幻手绘墨线（1.45px 深暖褐，只勾外部剪影与锐利大折痕，绝不糊脸！）
    scene.render.use_freestyle = True
    scene.render.line_thickness_mode = "ABSOLUTE"
    scene.render.line_thickness = line_thickness
    vl = scene.view_layers[0]
    vl.use_freestyle = True
    fs = vl.freestyle_settings
    fs.crease_angle = math.radians(142.0)
    ls = fs.linesets.new("STS2_PainterlyInk") if len(fs.linesets) == 0 else fs.linesets[0]
    ls.select_silhouette = True
    ls.select_border = True
    ls.select_crease = True
    ls.select_external_contour = True
    ls.select_material_boundary = False
    ls.select_edge_mark = False
    if ls.linestyle is None:
        ls.linestyle = bpy.data.linestyles.new("STS2_PainterlyInkStyle")
    lstyle = ls.linestyle
    lstyle.color = (0.09, 0.06, 0.08)
    lstyle.alpha = 0.86
    lstyle.thickness = line_thickness
    lstyle.caps = "ROUND"


def build_painterly_fantasy_material(
    src_mat: bpy.types.Material | None,
    key_light_dir: Vector,
    cam_dir: Vector,
    override_color: tuple[float, float, float] | None = None,
    tint_strength: float = 0.0,
    is_metal: bool = False,
) -> bpy.types.Material:
    """《杀戮尖塔 2》西方魔幻厚涂手绘材质：保留原始高精贴图与法线凹凸 + 油画笔触微噪 + 四阶柔和明暗 + 金属暖金高光闪点。"""
    name = f"STS2_Painterly_{src_mat.name if src_mat else 'Default'}"
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    base_img = None
    norm_img = None
    base_col = (0.70, 0.66, 0.64, 1.0)
    if src_mat and src_mat.use_nodes and src_mat.node_tree:
        for n in src_mat.node_tree.nodes:
            if n.type == "BSDF_PRINCIPLED":
                bc = n.inputs.get("Base Color")
                if bc:
                    if bc.is_linked:
                        src_n = bc.links[0].from_node
                        if src_n.type == "TEX_IMAGE" and src_n.image:
                            base_img = src_n.image
                    else:
                        base_col = tuple(bc.default_value)
                nm = n.inputs.get("Normal")
                if nm and nm.is_linked:
                    nm_node = nm.links[0].from_node
                    if nm_node.type == "NORMAL_MAP" and nm_node.inputs.get("Color") and nm_node.inputs["Color"].is_linked:
                        tn = nm_node.inputs["Color"].links[0].from_node
                        if tn.type == "TEX_IMAGE" and tn.image:
                            norm_img = tn.image
                break
        if base_img is None:
            for n in src_mat.node_tree.nodes:
                if n.type == "TEX_IMAGE" and n.image is not None:
                    if "norm" not in n.image.name.lower() and "rough" not in n.image.name.lower():
                        base_img = n.image
                        break

    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    out_node.location = (1180, 0)

    # 1. 基础纹理 + 西方魔幻手绘质感调色（通透明快、保留雕刻层次）
    if base_img is not None:
        tex_node = nt.nodes.new("ShaderNodeTexImage")
        tex_node.image = base_img
        tex_node.location = (-920, 260)
        raw_col_out = tex_node.outputs["Color"]
    else:
        rgb_node = nt.nodes.new("ShaderNodeRGB")
        rgb_node.outputs["Color"].default_value = base_col
        rgb_node.location = (-920, 260)
        raw_col_out = rgb_node.outputs["Color"]

    # 提亮原贴图暗部并增加暖色厚涂饱和度（杜绝发黑成炭块！）
    hsv = nt.nodes.new("ShaderNodeHueSaturation")
    hsv.inputs["Saturation"].default_value = 1.16
    hsv.inputs["Value"].default_value = 1.42
    hsv.location = (-660, 260)
    nt.links.new(raw_col_out, hsv.inputs["Color"])
    base_out = hsv.outputs["Color"]

    # 暗部抬底（保留清晰的暗铁与暗红质感）
    lift_add = nt.nodes.new("ShaderNodeMix")
    lift_add.data_type = "RGBA"
    lift_add.blend_type = "ADD"
    lift_add.inputs["Factor"].default_value = 1.0
    lift_add.inputs["B"].default_value = (0.06, 0.05, 0.07, 1.0)
    lift_add.location = (-460, 260)
    nt.links.new(base_out, lift_add.inputs["A"])
    base_out = lift_add.outputs["Result"]

    if override_color is not None and tint_strength > 0.01:
        mix_tint = nt.nodes.new("ShaderNodeMix")
        mix_tint.data_type = "RGBA"
        mix_tint.blend_type = "MIX"
        mix_tint.inputs["Factor"].default_value = tint_strength
        mix_tint.inputs["B"].default_value = (*override_color, 1.0)
        mix_tint.location = (-240, 260)
        nt.links.new(base_out, mix_tint.inputs["A"])
        base_out = mix_tint.outputs["Result"]

    # 2. 法线输入（若有原高精法线贴图，直接注入让铠甲浮雕与布料褶皱立体跃出！）
    geom = nt.nodes.new("ShaderNodeNewGeometry")
    geom.location = (-920, -140)
    normal_out = geom.outputs["Normal"]

    if norm_img is not None:
        ntex = nt.nodes.new("ShaderNodeTexImage")
        ntex.image = norm_img
        ntex.location = (-920, -340)
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nmap.inputs["Strength"].default_value = 1.15
        nmap.location = (-660, -280)
        nt.links.new(ntex.outputs["Color"], nmap.inputs["Color"])
        normal_out = nmap.outputs["Normal"]

    # 程序化微妙手绘油画笔触扰动（给明暗边界加入轻微手工画笔肌理，消除冷冰冰的 3D 塑料平滑感！）
    tex_coord = nt.nodes.new("ShaderNodeTexCoord")
    tex_coord.location = (-920, -560)
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 26.0
    noise.inputs["Detail"].default_value = 6.0
    noise.inputs["Roughness"].default_value = 0.62
    noise.location = (-680, -560)
    nt.links.new(tex_coord.outputs["Object"], noise.inputs["Vector"])

    # 3. 正面左上方舞台主光点积 + 笔触肌理柔和微调
    light_dir = nt.nodes.new("ShaderNodeCombineXYZ")
    vl = key_light_dir.normalized()
    light_dir.inputs["X"].default_value = vl.x
    light_dir.inputs["Y"].default_value = vl.y
    light_dir.inputs["Z"].default_value = vl.z
    light_dir.location = (-660, -80)

    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.location = (-440, -140)
    nt.links.new(normal_out, dot.inputs[0])
    nt.links.new(light_dir.outputs["Vector"], dot.inputs[1])

    # 给点积叠入极轻微 ±0.045 手绘笔触肌理
    grain_map = nt.nodes.new("ShaderNodeMapRange")
    grain_map.inputs["From Min"].default_value = 0.0
    grain_map.inputs["From Max"].default_value = 1.0
    grain_map.inputs["To Min"].default_value = -0.05
    grain_map.inputs["To Max"].default_value = 0.05
    grain_map.location = (-440, -480)
    nt.links.new(noise.outputs["Fac"], grain_map.inputs["Value"])

    dot_grain = nt.nodes.new("ShaderNodeMath")
    dot_grain.operation = "ADD"
    dot_grain.location = (-240, -180)
    nt.links.new(dot.outputs["Value"], dot_grain.inputs[0])
    nt.links.new(grain_map.outputs["Result"], dot_grain.inputs[1])

    map_r = nt.nodes.new("ShaderNodeMapRange")
    map_r.inputs["From Min"].default_value = -0.78
    map_r.inputs["From Max"].default_value = 0.94
    map_r.inputs["To Min"].default_value = 0.0
    map_r.inputs["To Max"].default_value = 1.0
    map_r.clamp = True
    map_r.location = (-60, -180)
    nt.links.new(dot_grain.outputs["Value"], map_r.inputs["Value"])

    # 西方魔幻手绘四阶柔和色阶（比卡通更立体细腻：冷蓝紫暗部 -> 暖灰过渡 -> 清透主调 -> 暖金受光亮面）
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "B_SPLINE"
    ramp.location = (140, -180)
    e0 = ramp.color_ramp.elements[0]
    e0.position = 0.16
    e0.color = (0.46, 0.44, 0.62, 1.0)
    e1 = ramp.color_ramp.elements[1]
    e1.position = 0.46
    e1.color = (0.88, 0.85, 0.86, 1.0)
    e2 = ramp.color_ramp.elements.new(0.72)
    e2.color = (1.10, 1.06, 0.98, 1.0)
    e3 = ramp.color_ramp.elements.new(0.92)
    e3.color = (1.30, 1.24, 1.12, 1.0) if is_metal else (1.18, 1.13, 1.04, 1.0)
    nt.links.new(map_r.outputs["Result"], ramp.inputs["Fac"])

    mul_lit = nt.nodes.new("ShaderNodeMix")
    mul_lit.data_type = "RGBA"
    mul_lit.blend_type = "MULTIPLY"
    mul_lit.inputs["Factor"].default_value = 1.0
    mul_lit.location = (440, 120)
    nt.links.new(base_out, mul_lit.inputs["A"])
    nt.links.new(ramp.outputs["Color"], mul_lit.inputs["B"])

    cur_col = mul_lit.outputs["Result"]

    # 4. 金属盔甲/巨剑专属 Blinn-Phong 手绘高光笔触闪点（让西方魔幻金属铠甲真正有铁质感，而非塑料！）
    if is_metal:
        half_v = (key_light_dir.normalized() + cam_dir.normalized()).normalized()
        hv_node = nt.nodes.new("ShaderNodeCombineXYZ")
        hv_node.inputs["X"].default_value = half_v.x
        hv_node.inputs["Y"].default_value = half_v.y
        hv_node.inputs["Z"].default_value = half_v.z
        hv_node.location = (140, -440)

        spec_dot = nt.nodes.new("ShaderNodeVectorMath")
        spec_dot.operation = "DOT_PRODUCT"
        spec_dot.location = (320, -440)
        nt.links.new(normal_out, spec_dot.inputs[0])
        nt.links.new(hv_node.outputs["Vector"], spec_dot.inputs[1])

        spec_ramp = nt.nodes.new("ShaderNodeValToRGB")
        spec_ramp.location = (500, -440)
        spec_ramp.color_ramp.elements[0].position = 0.86
        spec_ramp.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
        spec_ramp.color_ramp.elements[1].position = 0.94
        spec_ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)
        nt.links.new(spec_dot.outputs["Value"], spec_ramp.inputs["Fac"])

        spec_add = nt.nodes.new("ShaderNodeMix")
        spec_add.data_type = "RGBA"
        spec_add.blend_type = "ADD"
        spec_add.inputs["B"].default_value = (0.38, 0.34, 0.28, 1.0)
        spec_add.location = (680, 120)
        nt.links.new(spec_ramp.outputs["Color"], spec_add.inputs["Factor"])
        nt.links.new(cur_col, spec_add.inputs["A"])
        cur_col = spec_add.outputs["Result"]

    # 5. 克制优雅的暖金边缘轮廓光（使角色在幽暗尖塔背景前清晰跃出）
    lw = nt.nodes.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.14
    lw.location = (320, -640)

    rim_ramp = nt.nodes.new("ShaderNodeValToRGB")
    rim_ramp.location = (520, -640)
    rim_ramp.color_ramp.elements[0].position = 0.78
    rim_ramp.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    rim_ramp.color_ramp.elements[1].position = 0.94
    rim_ramp.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)
    nt.links.new(lw.outputs["Facing"], rim_ramp.inputs["Fac"])

    rim_add = nt.nodes.new("ShaderNodeMix")
    rim_add.data_type = "RGBA"
    rim_add.blend_type = "ADD"
    rim_add.inputs["B"].default_value = (0.28, 0.21, 0.13, 1.0) if is_metal else (0.18, 0.13, 0.08, 1.0)
    rim_add.location = (840, 80)
    nt.links.new(rim_ramp.outputs["Color"], rim_add.inputs["Factor"])
    nt.links.new(cur_col, rim_add.inputs["A"])

    emis = nt.nodes.new("ShaderNodeEmission")
    emis.inputs["Strength"].default_value = 1.0
    emis.location = (1000, 80)
    nt.links.new(rim_add.outputs["Result"], emis.inputs["Color"])
    nt.links.new(emis.outputs["Emission"], out_node.inputs["Surface"])

    return mat


def apply_painterly_materials(
    meshes: list[bpy.types.Object],
    key_light_dir: Vector,
    cam_dir: Vector,
    ironclad_recolor: bool = True,
) -> None:
    mat_cache: dict[str, bpy.types.Material] = {}
    for obj in meshes:
        if obj.type != "MESH" or obj.hide_render or not obj.data.polygons:
            continue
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
                        override_col = (0.82, 0.84, 0.88)
                        tint = 0.35
                elif any(k in m_name or k in mesh_name_low for k in ["cape", "cloth", "red", "tunic", "pants", "shirt", "robe", "skirt", "tabard", "plume", "scarf"]):
                    if ironclad_recolor:
                        # 西方魔幻浓郁猩红战袍/裙甲
                        override_col = (0.78, 0.14, 0.14)
                        tint = 0.45
                elif any(k in m_name or k in mesh_name_low for k in ["helmet", "helm", "armor", "metal", "shoulder", "pad", "plate", "shield", "iron", "steel", "silver", "paladin", "knight", "prop"]):
                    is_metal = True
                    if ironclad_recolor:
                        # 保留 Mixamo Paladin 原生盔甲浮雕贴图细节，轻微叠暖铁银与红金感（tint 仅 0.14 保护手绘细节！）
                        override_col = (0.76, 0.68, 0.66)
                        tint = 0.14
                elif any(k in m_name or k in mesh_name_low for k in ["leather", "belt", "boot", "brown", "wood"]):
                    if ironclad_recolor:
                        override_col = (0.56, 0.34, 0.20)
                        tint = 0.22

                mat_cache[cache_key] = build_painterly_fantasy_material(
                    orig_mat,
                    key_light_dir=key_light_dir,
                    cam_dir=cam_dir,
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


def bind_action_to_armature(armature: bpy.types.Object, act: bpy.types.Action) -> None:
    """兼容 Blender 4.4 / 5.0 Slotted Actions 新动画架构：必须同时绑定 action 与 action_slot，并自动适配骨架槽位！"""
    if armature.animation_data is None:
        armature.animation_data_create()
    # 清除 NLA 轨道防止覆盖当前 Action
    if armature.animation_data.nla_tracks:
        for tr in list(armature.animation_data.nla_tracks):
            armature.animation_data.nla_tracks.remove(tr)
    armature.animation_data.action = act
    if hasattr(armature.animation_data, "action_slot") and hasattr(act, "slots") and len(act.slots) > 0:
        # 优先选 OBJECT 类型槽位
        chosen_slot = act.slots[0]
        for sl in act.slots:
            if getattr(sl, "target_id_type", "") == "OBJECT":
                chosen_slot = sl
                break
        armature.animation_data.action_slot = chosen_slot


def mount_sword_to_hand_world(
    sword_fp: Path,
    armature: bpy.types.Object,
    hand_bone_name: str,
    desired_len: float,
) -> tuple[bpy.types.Object | None, list[bpy.types.Object]]:
    """将重剑网格顶点直接在 Mesh 数据层归一化（最长轴对齐 +Y，剑柄握把严格归零至 (0,0,0)），返回统一 Pivot 供每帧直接绑定右手世界变换矩阵！"""
    sw_objs = import_glb(sword_fp)
    sw_meshes = [o for o in sw_objs if o.type == "MESH" and "icosphere" not in o.name.lower()]
    for o in sw_objs:
        if o.type == "MESH" and "icosphere" in o.name.lower():
            o.hide_render = True
            o.hide_viewport = True
    if not sw_meshes:
        return None, []

    bpy.context.view_layer.update()
    all_pts = []
    for m in sw_meshes:
        mw = m.matrix_world.copy()
        for v in m.data.vertices:
            all_pts.append(mw @ v.co)
    if not all_pts:
        return None, []

    xs = [p.x for p in all_pts]
    ys = [p.y for p in all_pts]
    zs = [p.z for p in all_pts]
    dx, dy, dz = max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)
    max_len = max(0.001, dx, dy, dz)
    sc = desired_len / max_len

    # 将剑最长轴严格旋正至 +Z
    if dx >= dy and dx >= dz:
        rot_to_z = Euler((0.0, math.radians(-90.0), 0.0), "XYZ").to_matrix().to_4x4()
    elif dy >= dx and dy >= dz:
        rot_to_z = Euler((math.radians(90.0), 0.0, 0.0), "XYZ").to_matrix().to_4x4()
    else:
        rot_to_z = Matrix.Identity(4)

    rot_pts = [rot_to_z @ p for p in all_pts]
    rzs = [p.z for p in rot_pts]
    rmin_z, rmax_z = min(rzs), max(rzs)
    rlen_z = max(0.001, rmax_z - rmin_z)
    cx = (min(p.x for p in rot_pts) + max(p.x for p in rot_pts)) * 0.5
    cy = (min(p.y for p in rot_pts) + max(p.y for p in rot_pts)) * 0.5
    grip_z = rmin_z + rlen_z * 0.16

    pivot = bpy.data.objects.new("STS2_SwordGripPivot", None)
    bpy.context.scene.collection.objects.link(pivot)

    for m in sw_meshes:
        mw = m.matrix_world.copy()
        m.modifiers.clear()
        m.constraints.clear()
        m.parent = None
        m.matrix_parent_inverse = Matrix.Identity(4)
        m.matrix_world = Matrix.Identity(4)
        if m.animation_data:
            m.animation_data_clear()
        for v in m.data.vertices:
            wp = rot_to_z @ (mw @ v.co)
            # 握柄精确归零至 (0,0,0)，剑身沿 +Z 延伸；Mixamo RightHand 虎口向前上方对应局部 +Z，微倾 12° 使持剑霸气凌厉！
            v_loc = Vector(((wp.x - cx) * sc, (wp.y - cy) * sc, (wp.z - grip_z) * sc))
            v.co = Euler((math.radians(-12.0), math.radians(0.0), math.radians(0.0)), "XYZ").to_matrix() @ v_loc
        m.data.update()

    for o in sw_objs:
        if o not in sw_meshes and o.name in bpy.data.objects:
            bpy.data.objects.remove(o, do_unlink=True)

    return pivot, sw_meshes


def sync_sword_pivot_to_hand(
    sw_meshes: list[bpy.types.Object],
    armature: bpy.types.Object | None,
    hand_bone_name: str | None,
) -> None:
    """每帧以数学精确世界矩阵直接将无父级/无修饰器的重剑握柄 (0,0,0) 焊死在右手掌心！"""
    if not sw_meshes or armature is None or not hand_bone_name:
        return
    pb = armature.pose.bones.get(hand_bone_name)
    if pb is None:
        return
    world_head = armature.matrix_world @ pb.head
    world_tail = armature.matrix_world @ pb.tail
    # glTF 导入的 Mixamo 骨骼 tail 长度可能被拉长到 1 米，绝不能用 0.5 lerp！
    # 精准取手腕关节 world_head 沿手掌轴向前 6 厘米（0.06m）即为真实握剑拳心！
    hand_dir = (world_tail - world_head).normalized() if (world_tail - world_head).length > 1e-5 else Vector((0.0, 1.0, 0.0))
    palm_pos = world_head + hand_dir * 0.06
    hand_mat = (armature.matrix_world @ pb.matrix).to_3x3().normalized().to_4x4()
    final_mw = Matrix.Translation(palm_pos) @ hand_mat
    for m in sw_meshes:
        m.matrix_world = final_mw


def import_action_from_glb(filepath: Path, target_name: str, main_armature: bpy.types.Object | None = None) -> bpy.types.Action | None:
    """从独立动画 .glb 文件中提取主 Action，打印通道诊断信息后安全清理临时对象。"""
    if not filepath.exists():
        return None
    before_objs = set(bpy.data.objects)
    before_acts = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=str(filepath))
    new_objs = list(set(bpy.data.objects) - before_objs)
    new_acts = list(set(bpy.data.actions) - before_acts)

    chosen = None
    if new_acts:
        chosen = max(new_acts, key=lambda a: (a.frame_range[1] - a.frame_range[0]))
        chosen.name = target_name
        chosen.use_fake_user = True
        # 打印前 3 条动画曲线路径帮助确认骨骼名是否与主骨架一致
        sample_dp = []
        if hasattr(chosen, "layers") and len(chosen.layers) > 0:
            for lay in chosen.layers:
                for st in lay.strips:
                    if hasattr(st, "channelbags"):
                        for cb in st.channelbags:
                            for fc in cb.fcurves[:3]:
                                sample_dp.append(fc.data_path)
        elif hasattr(chosen, "fcurves"):
            sample_dp = [fc.data_path for fc in chosen.fcurves[:3]]
        print(f"[blender_toon_studio] Action={target_name}, slots={len(getattr(chosen, 'slots', []))}, sample_paths={sample_dp}")
    for o in new_objs:
        bpy.data.objects.remove(o, do_unlink=True)
    return chosen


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


def setup_camera_and_light(
    min_v: Vector,
    max_v: Vector,
    res: int,
    yaw_deg: float = -48.0,
    pitch_deg: float = 9.0,
) -> tuple[bpy.types.Object, Vector, Vector]:
    center = (min_v + max_v) * 0.5
    height = max(0.2, max_v.z - min_v.z)
    width = max(0.2, max_v.x - min_v.x)
    depth = max(0.2, max_v.y - min_v.y)
    span = max(height, width * 0.85, depth * 0.85)

    cam_data = bpy.data.cameras.new("STS2_Cam")
    cam_data.type = "ORTHO"
    # 7 头身成人战士留足头顶与 1.1m 重剑高举安全余量，且脚底精准踩实底部 86%！
    cam_data.ortho_scale = span * 1.50

    dist = max(10.0, span * 4.2)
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

    target = Vector((center.x, center.y, min_v.z + height * 0.51))
    cam_obj.location = target + cam_dir_from_target * dist
    view_forward = (target - cam_obj.location).normalized()
    cam_obj.rotation_euler = view_forward.to_track_quat("-Z", "Y").to_euler()

    cam_right = view_forward.cross(Vector((0.0, 0.0, 1.0))).normalized()
    cam_up = cam_right.cross(view_forward).normalized()
    key_light_dir = (cam_dir_from_target * 0.78 - cam_right * 0.34 + cam_up * 0.52).normalized()

    scene = bpy.context.scene
    scene.render.resolution_x = res
    scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    return cam_obj, key_light_dir, cam_dir_from_target


def main() -> int:
    args = parse_args()
    in_dir = Path(args.input_dir).resolve()
    out_dir = Path(args.out_dir).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    reset_scene(line_thickness=1.45 if args.preset == "paladin_sts2" else 1.85)

    if args.preset == "paladin_sts2":
        main_glb = in_dir / "character_male.glb"
    elif args.preset == "quaternius_knight":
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

    for m in all_meshes:
        if "icosphere" in m.name.lower():
            m.hide_render = True
            m.hide_viewport = True

    print(f"[blender_toon_studio] 主模型子网格 ({len(all_meshes)}):", [m.name for m in all_meshes])
    print(f"[blender_toon_studio] 主模型材质清单:", [m.name for m in bpy.data.materials])
    if armature:
        print(f"[blender_toon_studio] 骨架={armature.name}, 骨骼数={len(armature.data.bones)}, 示例:", [b.name for b in armature.data.bones][:16])

    picked: dict[str, bpy.types.Action | None] = {}
    sword_meshes_list: list[bpy.types.Object] = []
    sword_hand_bone: str | None = None

    if args.preset == "paladin_sts2" and armature:
        # 导入全套 Mixamo Paladin 独立动作 .glb（兼容 Blender 5.0 Slotted Actions）
        anim_files = [
            ("idle", "anim_idle_combat.glb"),
            ("attack_slash", "anim_attack_slash.glb"),
            ("attack_heavy", "anim_cast.glb"),
            ("defend", "anim_idle.glb"),
            ("hit", "anim_hit_heavy.glb"),
        ]
        for key, fname in anim_files:
            act = import_action_from_glb(in_dir / fname, f"Paladin_{key}", armature)
            if act is not None:
                picked[key] = act
                print(f"[blender_toon_studio] 加载 Mixamo 动作 {key} <- {fname} (range={act.frame_range})")

        # 检查是否自带剑/盾，如果模型本身没带剑则归一化西方魔幻重剑并在每帧直接数学锁死于右手掌心！
        has_weapon = any(any(w in m.name.lower() for w in ["sword", "blade", "weapon", "prop"]) for m in all_meshes)
        if not has_weapon:
            hand_r = find_bone_by_keywords(armature, ["mixamorig:RightHand", "RightHand", "hand.r"])
            sword_fp = in_dir / "Sword.glb"
            if hand_r and sword_fp.exists():
                bpy.context.view_layer.update()
                bmin, bmax = compute_world_bounds(all_meshes)
                hero_h = max(0.5, bmax.z - bmin.z)
                _, sw_meshes = mount_sword_to_hand_world(sword_fp, armature, hand_r, desired_len=hero_h * 0.64)
                sword_meshes_list = sw_meshes
                sword_hand_bone = hand_r
                all_meshes.extend(sw_meshes)
                print(f"[blender_toon_studio] 已准备右手 {hand_r} 精确掌心重剑同步器 (len={hero_h * 0.64:.3f}m, meshes={len(sw_meshes)})")

    if armature and picked.get("idle") is not None:
        bind_action_to_armature(armature, picked["idle"])
        bpy.context.scene.frame_set(int(picked["idle"].frame_range[0]))
        bpy.context.view_layer.update()
        sync_sword_pivot_to_hand(sword_meshes_list, armature, sword_hand_bone)
        bpy.context.view_layer.update()

    body_meshes = [m for m in all_meshes if not m.hide_render and not any(w in m.name.lower() for w in ["sword", "blade"])]
    min_v, max_v = compute_world_bounds(body_meshes if body_meshes else all_meshes)
    char_h = max(0.2, max_v.z - min_v.z)
    print(f"[blender_toon_studio] 7头身角色包围盒: min={tuple(round(x, 3) for x in min_v)}, max={tuple(round(x, 3) for x in max_v)}, h={char_h:.3f}")

    # Mixamo Paladin 在 glTF 导入后默认面向 +Y 或 -Y，先以 -48° 3/4 视角拍摄，审图确认朝向与双臂展开度
    _, key_light_dir, cam_dir = setup_camera_and_light(min_v, max_v, args.res, yaw_deg=-48.0, pitch_deg=9.0)
    print(f"[blender_toon_studio] 舞台正面左上方主光: {tuple(round(x, 3) for x in key_light_dir)}")

    apply_painterly_materials(all_meshes, key_light_dir=key_light_dir, cam_dir=cam_dir, ironclad_recolor=args.ironclad_recolor)

    rendered_map: dict[str, list[Path]] = {}
    meta_actions: dict[str, dict] = {}
    valid_actions = [(k, a) for k, a in picked.items() if a is not None]

    # 记录待机参考骨盆水平中心，用于抑制受击/挥剑 Root Motion 水平滑出画框（保留 25% 冲击步态，100% 防裁切！）
    hips_bone_name = find_bone_by_keywords(armature, ["mixamorig:Hips", "Hips", "pelvis"]) if armature else None
    ref_hips_xy = Vector((0.0, 0.0))
    orig_arm_loc = armature.location.copy() if armature else Vector((0.0, 0.0, 0.0))
    if armature and hips_bone_name:
        hp = armature.matrix_world @ armature.pose.bones[hips_bone_name].head
        ref_hips_xy = Vector((hp.x, hp.y))

    if armature and valid_actions:
        for act_key, act in valid_actions:
            bind_action_to_armature(armature, act)
            f_start, f_end = act.frame_range
            span_f = max(1.0, f_end - f_start)
            n_frames = args.frames_per_action
            act_dir = out_dir / act_key
            act_dir.mkdir(parents=True, exist_ok=True)
            out_files: list[Path] = []
            for i in range(n_frames):
                frac = float(i) / float(max(1, n_frames - 1)) if act_key != "idle" else float(i) / float(n_frames)
                frame_num = int(round(f_start + span_f * frac))
                armature.location = orig_arm_loc.copy()
                bpy.context.scene.frame_set(frame_num)
                bpy.context.view_layer.update()
                if hips_bone_name:
                    cur_hp = armature.matrix_world @ armature.pose.bones[hips_bone_name].head
                    drift_x = cur_hp.x - ref_hips_xy.x
                    drift_y = cur_hp.y - ref_hips_xy.y
                    # 抵消 80% 水平根位移，保留 20% 真实前冲/后退惯性且永不出画框！
                    armature.location.x = orig_arm_loc.x - drift_x * 0.80
                    armature.location.y = orig_arm_loc.y - drift_y * 0.80
                    bpy.context.view_layer.update()
                sync_sword_pivot_to_hand(sword_meshes_list, armature, sword_hand_bone)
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
        "exported_actions": meta_actions,
        "rendered_map": {k: [str(p.relative_to(out_dir)) for p in v] for k, v in rendered_map.items()},
    }
    (out_dir / "manifest.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[blender_toon_studio] v3 西方魔幻手绘风 7 头身渲染全部完成！输出目录: {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
