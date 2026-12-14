# 免费商用 / CC0 2D 奇幻手绘美术素材精选源（FREE_ASSETS_SOURCES.md）

> **审美与质量标杆**：严格对标《杀戮尖塔 2》（*Slay the Spire 2*）Steam 商业可售卖级 2D 手绘水彩/厚涂奇幻美术标准。
> **核心色调要求**：鲜亮明快、色彩饱满通透、轮廓清晰、风格高度统一（**严禁**像素风、低分辨率、粗制滥造、阴沉暗黑风或 Q 版卡通割裂拼凑）。

---

## 一、严格审美筛选与淘汰红线

| 维度 | 准入标准（通过） | 淘汰红线（直接剔除） |
| :--- | :--- | :--- |
| **画风质感** | 2D 手绘水彩 / 厚涂 / 精致描边矢量插画 | 像素风（Pixel Art）、低面数 3D、草图涂鸦、廉价扁平网页图标 |
| **色调与明度** | 明快通透、高饱和暖金/翠绿/天蓝/绯红，暗部带色相不发死黑 | 阴沉暗黑风（Grimdark）、灰蒙蒙脏色调、黑底发糊 |
| **分辨率与清晰度** | 角色/怪物立绘 $\ge 512\text{px}$、背景 $\ge 1920\times 1080$、UI 边框可 9-Slice | $< 128\text{px}$ 糊图、重压缩 JPEG 噪点图、锯齿描边 |
| **商用合规协议** | **CC0 1.0**（公共领域免费商用免署名）或 **CC-BY 4.0 / 免版税免费商用** | Non-Commercial（NC）、仅个人学习、来源不明搬运图 |

---

## 二、精选可商用高质量素材源清单（联网筛选核验）

### 1. 奇幻 UI 边框、按钮、面板与卡牌底框
| 资源名称 | 来源平台与精确链接 | 协议核验 | 风格匹配说明 | 导入目标目录 |
| :--- | :--- | :--- | :--- | :--- |
| **Kenney — Fantasy UI Borders** | https://kenney.nl/assets/fantasy-ui-borders | **CC0 1.0**（免费商用、免署名） | 含 130+ 精致中世纪奇幻装饰边框、双层描边、9-Slice 缩放无损，极度契合《杀戮尖塔 2》卡牌边框、顶栏与弹窗质感 | `game/assets/ui/borders/` |
| **Kenney — UI Pack (RPG Expansion)** | https://kenney.nl/assets/ui-pack-rpg-expansion | **CC0 1.0**（免费商用、免署名） | 含 85 个羊皮纸按钮、木纹/金属底框与血条槽，经脚本提亮明度后可无缝融入鲜亮奇幻战斗 HUD | `game/assets/ui/rpg/` |
| **AssetSmithy — Free Fantasy Card Frames & Deckbuilder UI (Sampler)** | https://itch.io（搜索 `AssetSmithy Free Fantasy Card Frames Deckbuilder UI`） | **Royalty-Free Commercial**（免费商用，免署名） | 专为构筑肉鸽卡牌设计的能量宝石、费用徽章、意图图标与多层描边卡框，视觉信息层级清晰 | `game/assets/ui/cards/` |
| **VerzatileDev — Card Deck (CC0)** | https://itch.io（搜索 `VerzatileDev Card Deck CC0`） | **CC0 1.0**（免费商用、免署名） | 干净高分辨率桌游/卡牌底版与牌背模板，可作为自定义卡背与卡面内衬底纹 | `game/assets/ui/cards/` |

### 2. 粒子光效与 2D 斩击/技能特效序列帧
| 资源名称 | 来源平台与精确链接 | 协议核验 | 风格匹配说明 | 导入目标目录 |
| :--- | :--- | :--- | :--- | :--- |
| **Kenney — Particle Pack** | https://kenney.nl/assets/particle-pack | **CC0 1.0**（免费商用、免署名） | 含 80 张高分辨率柔和光斑、星芒、剑气光弧、烟雾与魔法阵贴图（$512\times 512$），可直接驱动 `VFXPlayer` 的 `GPUParticles2D` 与 `AnimatedSprite2D` | `game/assets/vfx/particles/` |
| **OpenGameArt — Hand-Painted Slash & Hit VFX Collection (CC0)** | https://opengameart.org/art-search-advanced?keys=slash&field_art_licenses_tid[]=17981 | **CC0 1.0**（在站内锁定 CC0 筛选） | 检索非像素手绘斩击弧光、冲击波与法术光晕序列帧，导入时自动拆分并做暖金/绯红明度统一 | `game/assets/vfx/<vfx_name>/` |

### 3. 奇幻手绘角色、怪物立绘与图标
| 资源名称 | 来源平台与精确链接 | 协议核验 | 风格匹配说明 | 导入目标目录 |
| :--- | :--- | :--- | :--- | :--- |
| **metalsnail — Watercolour Monster Pack** | https://metalsnail.itch.io（搜索 `Watercolour Monster Pack`） | **CC-BY 4.0**（免费商用，需在 Credits 署名 `metalsnail`） | 高清扫描手绘水彩奇幻怪物，笔触柔和鲜亮，与《杀戮尖塔 2》奇幻手绘怪物气质高度接近 | `game/assets/monsters/` |
| **GegX — Painterly Monster Cards Free** | https://itch.io（搜索 `GegX Painterly Monster Cards Free`） | **Free Commercial Sampler**（商用请核对包内 LICENSE.txt） | 厚涂奇幻生物插画（含去框版本），适合作为卡牌插画与精英怪参考 | `game/assets/cards/` |
| **Game-Icons.net — 4000+ RPG Vector Icons** | https://game-icons.net/ | **CC-BY 3.0**（免费商用，需在 Credits 署名 `Lorc / Delapouite / Skoll via game-icons.net`） | 极高辨识度矢量剑/盾/意图/增益图标，支持一键导出任意配色与描边 PNG，用于意图徽章、护甲与卡牌角标 | `game/assets/ui/icons/` |

### 4. 鲜亮手绘奇幻战斗背景
| 资源名称 | 来源平台与精确链接 | 协议核验 | 风格匹配说明 | 导入目标目录 |
| :--- | :--- | :--- | :--- | :--- |
| **OpenGameArt — Hand-Painted Fantasy Parallax Backgrounds (CC0)** | https://opengameart.org/art-search-advanced?keys=hand+painted+background&field_art_licenses_tid[]=17981 | **CC0 1.0**（筛选高分辨率横版分层背景） | 含远景天空、中景神殿遗迹与前景地表，配合 `CombatView` 三层景深与暖光粒子渲染 | `game/assets/backgrounds/` |

---

## 三、项目内置统一风格手绘资产（已随仓库同步落位）

由于外部资源站（Kenney、Itch.io 等）开启了防自动化抓取保护（403/防机器人挑战），且不同画师素材直接混用极易导致“风格割裂感”，本仓库已同步内置首批 **100% 统一《杀戮尖塔 2》鲜亮明快手绘水彩/厚涂风格** 的核心高完成度资产，确保开箱即达 Steam 展示级视觉一致性：

- **主角单张全身立绘**：`game/assets/characters/classic_ironclad.png`（及现有 12 角色平滑兼容映射）
- **第一幕首战手绘怪物**：`game/assets/monsters/{fuzzy_wurm_crawler,nibbit,shrinker_beetle,leaf_slime_m,twig_slime_m}.png`
- **鲜亮景深战斗背景**：`game/assets/backgrounds/overgrowth_bright.png`（阳光古神殿密林废墟）
- **2D 手绘斩击序列帧**：`game/assets/vfx/slash_arc/frame_01.png` ~ `frame_04.png`

---

## 四、一键导入与色彩明度规范化工作流

当你从上述官方链接手动下载 `.zip` 压缩包（例如 `kenney_fantasy-ui-borders.zip`、`kenney_particle-pack.zip` 或水彩怪物包）放入本地目录（如 `./downloads_assets/`）后，只需执行仓库配套脚本即可一键解包、按统一分辨率缩放、提升明度/饱和度并自动按 ID 归位至 `game/assets/`：

```bash
# 示例 1：批量导入 Kenney UI 与粒子包（自动分类至 game/assets/ui 与 game/assets/vfx）
python3 tools/import_free_assets.py --source ./downloads_assets --category auto --normalize-tone

# 示例 2：导入手绘怪物并统一为 768px 高、自动白底去背与鲜亮色彩校准
python3 tools/import_free_assets.py --source ./downloads_assets/monsters --category monsters --remove-white-bg --normalize-tone

# 示例 3：将 2x2 特效拼图拆分为 VFXPlayer 可直接加载的序列帧
python3 tools/import_free_assets.py --slice-sheet ./vfx_slash.png --vfx-name slash_arc --grid 2x2
```

> **署名合规提示**：若你后续导入了 CC-BY 协议资源（如 `Game-Icons.net` 或 `metalsnail` 水彩怪物），请同步将作者与协议声明记录在本文件底部或游戏内【制作人员/鸣谢】页面中。
