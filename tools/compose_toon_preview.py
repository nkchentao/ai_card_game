#!/usr/bin/env python3
"""
将 Blender 三渲二渲染棚输出的序列帧拼合为：
  1. preview_contact_sheet.png（多动作全关键帧接触表，便于检查双臂剪影、描边与动作连贯性）
  2. preview_battle_composite.png（压暗至《杀戮尖塔 2》幽暗氛围的真实战场合成效果图，便于验收明度层级与实机卖相）
"""

import argparse
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out-dir", required=True)
    parser.add_argument("--bg-image", default="")
    parser.add_argument("--title", default="Blender Toon Studio")
    args = parser.parse_args()

    out_dir = Path(args.out_dir).resolve()
    manifest = json.loads((out_dir / "manifest.json").read_text(encoding="utf-8"))
    rendered_map: dict[str, list[str]] = manifest.get("rendered_map", {})

    # 1. 多动作高清接触表
    thumb = 240
    pad = 12
    header_h = 44
    rows = [(k, [out_dir / rel for rel in v]) for k, v in rendered_map.items() if v]
    if rows:
        max_cols = max(len(v) for _, v in rows)
        cw = pad + max_cols * (thumb + pad) + 128
        ch = header_h + pad + len(rows) * (thumb + pad)
        sheet = Image.new("RGBA", (cw, ch), (22, 26, 36, 255))
        draw = ImageDraw.Draw(sheet)
        draw.text((16, 14), f"{args.title}  |  Blender 3D-to-2D Toon Contact Sheet", fill=(254, 240, 138, 255))

        for r_idx, (act_name, files) in enumerate(rows):
            y = header_h + pad + r_idx * (thumb + pad)
            draw.text((14, y + thumb // 2 - 8), act_name, fill=(226, 232, 240, 255))
            for c_idx, fp in enumerate(files):
                x = 128 + pad + c_idx * (thumb + pad)
                draw.rectangle([x, y, x + thumb, y + thumb], fill=(32, 38, 52, 255), outline=(71, 85, 105, 255))
                im = Image.open(fp).convert("RGBA").resize((thumb, thumb), Image.Resampling.LANCZOS)
                sheet.alpha_composite(im, (x, y))
        sheet.save(out_dir / "preview_contact_sheet.png")

    # 2. 压暗《杀戮尖塔 2》氛围真实战斗背景合成效果图
    idle_files = [out_dir / rel for rel in rendered_map.get("idle", [])]
    atk_files = [out_dir / rel for rel in (rendered_map.get("attack_slash", []) or rendered_map.get("attack_heavy", []))]
    if idle_files:
        w_sc, h_sc = 1280, 720
        if args.bg_image and Path(args.bg_image).exists():
            bg = Image.open(args.bg_image).convert("RGB").resize((w_sc, h_sc), Image.Resampling.LANCZOS)
            bg = ImageEnhance.Brightness(bg).enhance(0.42)
            bg = ImageEnhance.Color(bg).enhance(0.72)
            bg = bg.filter(ImageFilter.GaussianBlur(radius=0.8))
            canvas = bg.convert("RGBA")
        else:
            canvas = Image.new("RGBA", (w_sc, h_sc), (18, 26, 30, 255))

        draw = ImageDraw.Draw(canvas)
        sh_layer = Image.new("RGBA", (w_sc, h_sc), (0, 0, 0, 0))
        sh_draw = ImageDraw.Draw(sh_layer)
        sh_draw.ellipse([155, 445, 365, 488], fill=(0, 0, 0, 155))
        if atk_files:
            sh_draw.ellipse([545, 445, 765, 488], fill=(0, 0, 0, 145))
        sh_layer = sh_layer.filter(ImageFilter.GaussianBlur(radius=6))
        canvas.alpha_composite(sh_layer)

        # 左侧：战斗真实站位待机帧（脚底精准踩在地面投影椭圆中心）
        hero_idle = Image.open(idle_files[0]).convert("RGBA").resize((360, 360), Image.Resampling.LANCZOS)
        canvas.alpha_composite(hero_idle, (82, 166))

        draw.rounded_rectangle([170, 498, 354, 510], radius=4, fill=(17, 24, 39, 240), outline=(71, 85, 105, 255))
        draw.rounded_rectangle([172, 500, 352, 508], radius=3, fill=(220, 38, 38, 255))
        draw.text((236, 497), "80 / 80", fill=(255, 255, 255, 255))

        if atk_files:
            mid_idx = min(len(atk_files) - 1, max(0, len(atk_files) // 2))
            hero_atk = Image.open(atk_files[mid_idx]).convert("RGBA").resize((360, 360), Image.Resampling.LANCZOS)
            canvas.alpha_composite(hero_atk, (475, 166))
            draw.text((575, 498), "Attack Peak Frame Preview", fill=(254, 240, 138, 255))

        draw.rectangle([0, 0, w_sc, 42], fill=(15, 23, 42, 220))
        draw.text(
            (20, 13),
            f"STS2 Value Hierarchy Preview (Darkened BG 42% + Bright Toon 3D-to-2D) | {args.title}",
            fill=(254, 243, 199, 255),
        )
        canvas.save(out_dir / "preview_battle_composite.png")

    print(f"[compose_toon_preview] 已生成接触表与战场合成图: {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
