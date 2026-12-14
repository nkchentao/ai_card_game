#!/usr/bin/env python3
"""
HTML5（Web）构建前图片资源按需瘦身脚本（仅在 CI 构建临时工作区运行，不损仓库高清原图）：
将超大分辨率 JPG 按游戏内实际最大显示尺寸做高质量 Lanczos 缩放与渐进 JPEG 优化，
将 ~7.4MB 原始大 JPG 压缩至 ~250KB，手机横屏显示锐度肉眼无损。
"""
from pathlib import Path
from PIL import Image


RULES: list[tuple[str, int, int]] = [
    # (相对路径, 最大边像素, JPEG 质量)
    ("game/assets/art/bg_spire_arena.jpg", 1280, 78),
    ("game/assets/art/hero_wanderer_body.jpg", 512, 80),
    ("game/assets/art/enemy_maw_guardian_body.jpg", 512, 80),
    ("game/assets/art/hero_wanderer.jpg", 192, 80),
    ("game/assets/art/enemy_maw_guardian.jpg", 256, 78),
    ("game/assets/cards/card_strike.jpg", 360, 80),
    ("game/assets/cards/card_defend.jpg", 360, 80),
    ("game/assets/cards/card_bash.jpg", 360, 80),
    ("game/assets/cards/card_rupture.jpg", 360, 80),
    ("game/assets/art/heroes/hero_raine.jpg", 420, 80),
    ("game/assets/art/heroes/hero_morpheus.jpg", 420, 80),
    ("game/assets/art/heroes/hero_rinya.jpg", 420, 80),
    ("game/assets/art/heroes/hero_cangqiong.jpg", 420, 80),
    ("game/assets/art/heroes/hero_asura.jpg", 420, 80),
    ("game/assets/art/heroes/hero_setsuna.jpg", 420, 80),
    ("game/assets/art/ironclad_sts2/hero_ironclad_sts2.jpg", 640, 88),
]

# 蓝幕精细抠图蒙皮图集：采用 4:4:4 无色度子采样 (subsampling=0) 高保真缩放，严防蓝幕边缘色度渗漏
CHROMA_RIG_RULES: list[tuple[str, int, int]] = [
    ("game/assets/art/ironclad_sts2/body_torso_legs.jpg", 640, 91),
    ("game/assets/art/ironclad_sts2/front_arm_sword.jpg", 576, 91),
    ("game/assets/art/ironclad_sts2/back_arm_fist.jpg", 512, 91),
]


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    total_before = 0
    total_after = 0

    for rel, max_side, quality in RULES:
        path = repo_root / rel
        if not path.exists():
            continue
        before = path.stat().st_size
        total_before += before
        with Image.open(path) as img:
            img = img.convert("RGB")
            w, h = img.size
            if max(w, h) > max_side:
                img.thumbnail((max_side, max_side), Image.Resampling.LANCZOS)
            img.save(path, format="JPEG", quality=quality, optimize=True, progressive=True)
        after = path.stat().st_size
        total_after += after
        print(f"[optimize_web_assets] {rel}: {before/1024:.1f} KB -> {after/1024:.1f} KB")

    for rel, max_side, quality in CHROMA_RIG_RULES:
        path = repo_root / rel
        if not path.exists():
            continue
        before = path.stat().st_size
        total_before += before
        with Image.open(path) as img:
            img = img.convert("RGB")
            w, h = img.size
            if max(w, h) > max_side:
                img.thumbnail((max_side, max_side), Image.Resampling.LANCZOS)
            img.save(path, format="JPEG", quality=quality, subsampling=0, optimize=True)
        after = path.stat().st_size
        total_after += after
        print(f"[optimize_web_assets][4:4:4] {rel}: {before/1024:.1f} KB -> {after/1024:.1f} KB")

    if total_before > 0:
        saved_pct = (1.0 - total_after / total_before) * 100.0
        print(
            f"[optimize_web_assets] JPG 总瘦身: "
            f"{total_before/1024:.1f} KB -> {total_after/1024:.1f} KB (节省 {saved_pct:.1f}%)"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
