#!/usr/bin/env python3
"""
免费商用 2D 美术素材一键导入与风格规范化工具（tools/import_free_assets.py）

功能：
1. 自动解包从 Kenney / OpenGameArt / Itch.io 下载的免费商用素材压缩包（.zip）或本地目录；
2. 按目录/文件名语义自动归类至 game/assets/{characters,monsters,cards,ui,backgrounds,vfx}/；
3. 自动执行分辨率统一缩放、可选纯白底柔和抠透明通道、以及对标《杀戮尖塔 2》的鲜亮明快色调/明度校准；
4. 支持将 2x2 / 4x1 等网格特效拼图切分为 VFXPlayer 标准序列帧（frame_01.png ~ frame_NN.png）。

依赖：Python 3.9+，推荐安装 Pillow（`pip install pillow`）。
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import tempfile
import zipfile
from pathlib import Path
from typing import Optional, Tuple

try:
    from PIL import Image, ImageEnhance
except ImportError:
    Image = None
    ImageEnhance = None


REPO_ROOT = Path(__file__).resolve().parent.parent
ASSETS_ROOT = REPO_ROOT / "game" / "assets"

CATEGORY_SPECS = {
    "characters": {"dir": ASSETS_ROOT / "characters", "max_size": (1024, 1024)},
    "monsters": {"dir": ASSETS_ROOT / "monsters", "max_size": (896, 896)},
    "cards": {"dir": ASSETS_ROOT / "cards", "max_size": (512, 384)},
    "ui": {"dir": ASSETS_ROOT / "ui", "max_size": (512, 512)},
    "backgrounds": {"dir": ASSETS_ROOT / "backgrounds", "max_size": (1920, 1080)},
    "vfx": {"dir": ASSETS_ROOT / "vfx", "max_size": (512, 512)},
}

SUPPORTED_EXTS = {".png", ".jpg", ".jpeg", ".webp"}


def sanitize_id(stem: str) -> str:
    clean = re.sub(r"[^a-zA-Z0-9_]+", "_", stem.strip().lower())
    clean = re.sub(r"_+", "_", clean).strip("_")
    return clean or "asset_item"


def infer_category(file_path: Path) -> str:
    lowered = str(file_path).lower()
    if any(k in lowered for k in ("border", "panel", "button", "frame", "icon", "ui", "bar", "orb", "gem")):
        return "ui"
    if any(k in lowered for k in ("particle", "slash", "vfx", "fx", "spark", "smoke", "glow", "flare", "magic")):
        return "vfx"
    if any(k in lowered for k in ("background", "bg_", "arena", "parallax", "temple", "forest", "ruins")):
        return "backgrounds"
    if any(k in lowered for k in ("hero", "warrior", "knight", "mage", "rogue", "character")):
        return "characters"
    if any(k in lowered for k in ("card_", "cards")):
        return "cards"
    return "monsters"


def remove_near_white_bg(img: "Image.Image", threshold: int = 242, feather: int = 24) -> "Image.Image":
    rgba = img.convert("RGBA")
    pixels = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            min_ch = min(r, g, b)
            chroma = max(r, g, b) - min_ch
            if min_ch >= threshold and chroma <= 20:
                pixels[x, y] = (r, g, b, 0)
            elif min_ch >= threshold - feather and chroma <= 28:
                ratio = (threshold - min_ch) / float(max(1, feather))
                new_a = int(max(0, min(255, a * ratio)))
                pixels[x, y] = (r, g, b, new_a)
    return rgba


def normalize_bright_tone(img: "Image.Image", category: str) -> "Image.Image":
    if ImageEnhance is None:
        return img
    has_alpha = img.mode == "RGBA"
    alpha = img.split()[3] if has_alpha else None
    rgb = img.convert("RGB")
    # 轻微提亮并增强手绘鲜亮质感，杜绝暗沉脏灰感
    bright_factor = 1.06 if category != "backgrounds" else 1.08
    sat_factor = 1.12 if category in ("characters", "monsters", "cards") else 1.08
    contrast_factor = 1.05
    rgb = ImageEnhance.Brightness(rgb).enhance(bright_factor)
    rgb = ImageEnhance.Color(rgb).enhance(sat_factor)
    rgb = ImageEnhance.Contrast(rgb).enhance(contrast_factor)
    if has_alpha and alpha is not None:
        rgba = rgb.convert("RGBA")
        rgba.putalpha(alpha)
        return rgba
    return rgb


def process_and_save_image(
    src: Path,
    dst: Path,
    category: str,
    normalize_tone: bool = False,
    remove_white: bool = False,
) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if Image is None:
        shutil.copy2(src, dst)
        return

    with Image.open(src) as img:
        img.load()
        out = img.convert("RGBA") if (remove_white or dst.suffix.lower() == ".png") else img.convert("RGB")
        max_w, max_h = CATEGORY_SPECS[category]["max_size"]
        if out.width > max_w or out.height > max_h:
            out.thumbnail((max_w, max_h), Image.Resampling.LANCZOS)
        if remove_white:
            out = remove_near_white_bg(out)
        if normalize_tone:
            out = normalize_bright_tone(out, category)
        out.save(dst, format="PNG")


def slice_vfx_sheet(
    sheet_path: Path,
    vfx_name: str,
    grid: Tuple[int, int],
    remove_black_to_alpha: bool = True,
) -> int:
    if Image is None:
        raise RuntimeError("切分序列帧需要 Pillow，请先运行: pip install pillow")
    cols, rows = grid
    out_dir = ASSETS_ROOT / "vfx" / sanitize_id(vfx_name)
    out_dir.mkdir(parents=True, exist_ok=True)
    count = 0
    with Image.open(sheet_path) as sheet:
        sheet.load()
        cell_w = sheet.width // cols
        cell_h = sheet.height // rows
        for r in range(rows):
            for c in range(cols):
                count += 1
                box = (c * cell_w, r * cell_h, (c + 1) * cell_w, (r + 1) * cell_h)
                frame = sheet.crop(box).convert("RGBA")
                if remove_black_to_alpha:
                    px = frame.load()
                    fw, fh = frame.size
                    for y in range(fh):
                        for x in range(fw):
                            rr, gg, bb, aa = px[x, y]
                            lum = max(rr, gg, bb)
                            if lum <= 14:
                                px[x, y] = (0, 0, 0, 0)
                            elif lum < 48:
                                new_a = int(255.0 * (lum - 14) / 34.0)
                                px[x, y] = (rr, gg, bb, min(aa, new_a))
                if frame.width > 512 or frame.height > 512:
                    frame.thumbnail((512, 512), Image.Resampling.LANCZOS)
                frame.save(out_dir / f"frame_{count:02d}.png", format="PNG")
    return count


def import_source(
    source_path: Path,
    category: str,
    normalize_tone: bool,
    remove_white: bool,
) -> int:
    imported = 0
    with tempfile.TemporaryDirectory() as tmp_dir:
        scan_root = source_path
        if source_path.is_file() and source_path.suffix.lower() == ".zip":
            with zipfile.ZipFile(source_path, "r") as zf:
                zf.extractall(tmp_dir)
            scan_root = Path(tmp_dir)
        elif source_path.is_dir():
            for zp in source_path.rglob("*.zip"):
                target_unpack = Path(tmp_dir) / sanitize_id(zp.stem)
                target_unpack.mkdir(parents=True, exist_ok=True)
                with zipfile.ZipFile(zp, "r") as zf:
                    zf.extractall(target_unpack)

        roots = [scan_root] if scan_root != source_path else [source_path, Path(tmp_dir)]
        for root in roots:
            if not root.exists():
                continue
            files = [root] if root.is_file() else list(root.rglob("*"))
            for fp in files:
                if not fp.is_file() or fp.suffix.lower() not in SUPPORTED_EXTS:
                    continue
                if "preview" in fp.name.lower() or "sample" in fp.name.lower():
                    continue
                resolved_cat = infer_category(fp) if category == "auto" else category
                out_name = f"{sanitize_id(fp.stem)}.png"
                dst = CATEGORY_SPECS[resolved_cat]["dir"] / out_name
                process_and_save_image(
                    fp,
                    dst,
                    resolved_cat,
                    normalize_tone=normalize_tone,
                    remove_white=remove_white,
                )
                imported += 1
    return imported


def parse_grid(raw: str) -> Tuple[int, int]:
    parts = raw.lower().split("x")
    if len(parts) != 2:
        raise argparse.ArgumentTypeError("网格格式应为 COLSxROWS，例如 2x2 或 4x1")
    return max(1, int(parts[0])), max(1, int(parts[1]))


def main() -> int:
    parser = argparse.ArgumentParser(description="一键导入并规范化免费商用 2D 奇幻手绘美术素材")
    parser.add_argument("--source", type=Path, help="素材目录、单张图片或 .zip 压缩包路径")
    parser.add_argument(
        "--category",
        choices=["auto", *CATEGORY_SPECS.keys()],
        default="auto",
        help="导入目标目录分类（默认 auto 自动识别）",
    )
    parser.add_argument("--normalize-tone", action="store_true", help="按《杀戮尖塔 2》鲜亮明快标准提亮与增饱和")
    parser.add_argument("--remove-white-bg", action="store_true", help="将纯白背景平滑抠为透明 PNG")
    parser.add_argument("--slice-sheet", type=Path, help="将特效序列帧拼图切分导入 game/assets/vfx/<vfx_name>/")
    parser.add_argument("--vfx-name", type=str, default="slash_arc", help="序列帧输出特效名称")
    parser.add_argument("--grid", type=parse_grid, default=(2, 2), help="拼图网格尺寸，如 2x2、4x1")
    args = parser.parse_args()

    for spec in CATEGORY_SPECS.values():
        spec["dir"].mkdir(parents=True, exist_ok=True)

    if args.slice_sheet:
        cnt = slice_vfx_sheet(args.slice_sheet, args.vfx_name, args.grid)
        print(f"[import_free_assets] 已切分 {cnt} 帧序列图至 game/assets/vfx/{sanitize_id(args.vfx_name)}/")
        return 0

    if not args.source:
        parser.print_help()
        return 1

    count = import_source(args.source, args.category, args.normalize_tone, args.remove_white_bg)
    print(f"[import_free_assets] 导入完成，共规范处理 {count} 个资源文件。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
