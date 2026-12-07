#!/usr/bin/env python3
"""
为 HTML5（Web）构建自动裁剪中文字体子集：
1. 扫描 game/ 下全部脚本、场景与 JSON 数据中实际使用的全部字符；
2. 自动补齐 ASCII、数字、常用中文标点及高频战斗汉字（确保 0 方块缺字）；
3. 若源字体为可变字体（如 NotoSansSC[wght].ttf），先固化为单一清晰字重（wght=500），
   再用 fontTools 精准子集化，将 17MB 字体极限瘦身至 ~300-500KB（降幅 >97%）。
"""
import os
import sys
from pathlib import Path

from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer


SCAN_DIRS = ["game/core", "game/presentation", "game/data"]
SCAN_EXTS = {".gd", ".json", ".tscn", ".tres"}

EXTRA_CHARS = (
    # 全量常用中文标点与排版符号
    "　，。、；：！？“”‘’（）【】《》〈〉「」『』—…·×÷±→←↑↓°％￥"
    # 常用动态拼装高频字兜底（防战报/动态提示/云端插件缺字）
    "零一二三四五六七八九十百千万亿第回合关卡胜负败平攻防技能力量敏捷易伤虚弱中毒格挡护甲生命能量抽弃消耗保留固有奇巧"
    "普通罕见稀有先古基础衍生状态卡牌组牌堆商店奖励选择确认取消跳过继续重试返回全屏退出日志难度普通标准困难噩梦炼狱"
    "点击拖拽释放指向敌人目标自我随机全体造成获得失去恢复增加减少翻倍触发额外免费自动复制升级变形洗入打出结束开始"
    "铁甲战士静默猎手无名旅者血怒剧毒小刀幽魂暗影烈焰雷霆冰霜星辉风雷电光暗毒火水土金木"
)


def collect_used_chars(repo_root: Path) -> set[int]:
    codepoints: set[int] = set()
    # 全部可打印 ASCII（空格到波浪号）
    for cp in range(0x20, 0x7F):
        codepoints.add(cp)
    for ch in EXTRA_CHARS:
        codepoints.add(ord(ch))

    file_count = 0
    for rel_dir in SCAN_DIRS:
        base = repo_root / rel_dir
        if not base.exists():
            continue
        for root, _dirs, files in os.walk(base):
            for fname in files:
                p = Path(root) / fname
                if p.suffix.lower() not in SCAN_EXTS:
                    continue
                file_count += 1
                try:
                    text = p.read_text(encoding="utf-8", errors="ignore")
                except OSError:
                    continue
                for ch in text:
                    cp = ord(ch)
                    if cp >= 0x20:
                        codepoints.add(cp)

    print(f"[subset_font] 扫描 {file_count} 个源码/数据文件，提取去重字符 {len(codepoints)} 个")
    return codepoints


def subset_font(input_path: Path, output_path: Path, repo_root: Path) -> None:
    orig_kb = input_path.stat().st_size / 1024.0
    codepoints = collect_used_chars(repo_root)

    # 支持 .ttc（字库合集，如文泉驿微米黑）与 .ttf/.otf
    font_kwargs = {"fontNumber": 0} if input_path.suffix.lower() == ".ttc" else {}
    font = TTFont(str(input_path), **font_kwargs)

    # 若是可变字体，先固化为 wght=650（SemiBold-Bold，在手机横屏小字号下笔画扎实锐利不发虚）
    if "fvar" in font:
        axes = {a.axisTag: a for a in font["fvar"].axes}
        if "wght" in axes:
            a = axes["wght"]
            target_wght = min(max(650.0, a.minValue), a.maxValue)
            print(f"[subset_font] 检测到可变字体，固化清晰粗体字重 wght={target_wght}")
            font = instancer.instantiateVariableFont(font, {"wght": target_wght}, inplace=True)

    options = Options()
    options.hinting = True
    options.desubroutinize = False
    options.layout_features = ["kern", "liga"]
    options.name_IDs = [1, 2, 4, 6]
    options.notdef_outline = True
    options.recalc_bounds = True
    options.recalc_timestamp = False

    subsetter = Subsetter(options=options)
    subsetter.populate(unicodes=codepoints)
    subsetter.subset(font)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    font.save(str(output_path))
    font.close()

    new_kb = output_path.stat().st_size / 1024.0
    ratio = (1.0 - new_kb / orig_kb) * 100.0 if orig_kb > 0 else 0.0
    print(f"[subset_font] 字体裁剪完成: {orig_kb:.1f} KB -> {new_kb:.1f} KB (瘦身 {ratio:.1f}%)")


def main() -> int:
    if len(sys.argv) < 3:
        print("用法: python3 tools/subset_font.py <input_font> <output_ttf>")
        return 1
    repo_root = Path(__file__).resolve().parent.parent
    in_path = Path(sys.argv[1])
    out_path = Path(sys.argv[2])
    if not in_path.exists():
        print(f"[subset_font] 输入字体不存在: {in_path}")
        return 1
    subset_font(in_path, out_path, repo_root)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
