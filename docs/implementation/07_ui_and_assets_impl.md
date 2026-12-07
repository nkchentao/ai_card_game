# 07 - UI 表现层、三端适配与美术管线实现设计

- **文档状态**：`Phase 5.5 已定稿（严格对标《杀戮尖塔 2》极简无框 UI 与原版交互：无框流式状态浮标 + 纯图全屏选角 + 纯图标爬塔地图 + 奖励选中确认）`
- **对应产品文档**：[07_art_and_ui.md](../design/07_art_and_ui.md)

---

## 1. 职责边界
负责战前选牌界面、单关战斗界面、跨端全屏控制、底部半弧形扇面手牌与双模交互控制器、贝塞尔目标瞄准箭头、**纯数据可配置程序化 2D 特效引擎（VFX Preset × 原语组合）**、高清矢量状态与意图图标、无相框全身角色 Shader 呼吸演出以及美术画廊生成。

---

## 2. 子模块划分（Phase 2.1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| VFX 预设配置表 | `game/data/vfx_presets.json` | 纯数据通用特效预设注册表（定义 17 套可复用特效预设：15 套蓝/金卡战斗技能预设 + `card_exhaust_dissolve` 卡牌消耗焚毁解体 + `card_transform_morph` 卡牌炼金变形转化），由 14 种通用视觉原语图层、震屏与柔和闪屏参数组合而成 |
| `VfxDatabase` | `game/core/vfx/vfx_database.gd` | 纯数据 VFX 预设仓库与 CI 全量结构校验（校验 14 种原语类型、6 种锚点含 `card`、颜色及卡牌引用的 `vfx_preset` 完整性，零 UI 依赖） |
| `character_standee.gdshader` | `game/presentation/vfx/character_standee.gdshader` | **2D 全身角色抠图与活体呼吸着色器**：在 GPU 端完成精准绿幕透明抠图 + 边缘绿溢色消除（Despill）+ 按 `UV.y` 脚稳胸动的顶点呼吸起伏与微摆 + 贴合角色剪影的 `hit_flash` 受击白闪 |
| `UnitStageCard` | `game/presentation/components/unit_stage_card.gd` | **无相框全身角色舞台组件**：移除方形立绘框，直接渲染挂载 `character_standee.gdshader` 的全身角色立绘立于柔和地面阴影上；提供锐利四角准星与脚下锁定光环、攻击前冲、受击震动白闪、双层缓冲血条、嵌入蓝盾护甲徽章、下方 `StatusBadgeBar` 与怪物头顶 `IntentBadge` |
| `FullscreenHelper` | `game/presentation/components/fullscreen_helper.gd` | 跨平台一键全屏工具（HTML5 Fullscreen API + 横屏辅助 / 原生窗口全屏） |
| `CombatVFXLayer` | `game/presentation/components/combat_vfx_layer.gd` | **数据驱动通用 2D 战斗特效渲染器**：提供 `play_preset(preset_def, anchors, extra_delay)` 解析 `vfx_presets.json` 中的 14 种通用原语（含 `card_shatter` 焦裂焚毁与 `card_morph` 双螺旋变形）与屏闪/震屏信号 |
| `StatusBadgeBar` | `game/presentation/components/status_badge_bar.gd` | 血条下方高清矢量状态小图标栏（易伤/力量/虚弱/覆甲/壁垒/腐化/撕裂等 + 层数数字 + 点击解释） |
| `IntentBadge` | `game/presentation/components/intent_badge.gd` | 怪物头顶明牌意图矢量图标徽章（剑/盾/强化/易伤 + 实时伤害数字） |
| `CardView` | `game/presentation/components/card_view.gd` | 《杀戮尖塔 2》风格手绘卡牌视图：支持升级态（`+`）高辨识度视觉（亮翠绿厚描边大标题 + 右上角翡翠星辉 `+` 徽章 + 翠绿金边框与柔绿阴影 + 降费翠绿费用数字 + 稀有度区分横幅），大幅简洁卡面插画（`art_path`）、压边类型胶囊、静止选中态右侧关键词说明卡，并提供 `play_transform_flip()` 变形翻转动画 |
| `CombatHudWidgets` | `game/presentation/components/combat_hud_widgets.gd` | **《杀戮尖塔 2》风格成熟战斗 HUD 控件集**：锻铁焰轮动态能量球（`EnergyOrbWidget`）、立体叠卡抽/弃牌堆与幽紫灵魂火焰消耗堆及右上角牌组徽章（`PileBadgeWidget`）、金属斜切六角结束回合铭牌（`EndTurnMetalButton`）与顶部高清矢量图标按钮（`TopIconButton`） |
| `CardFlightLayer` | `game/presentation/components/card_flight_layer.gd` | **卡牌全轨迹飞行演出层**：以独立非阻塞替身卡牌与卡背渲染出牌飞弃牌堆、支持错峰延迟的消耗焚烧飞消耗堆、能力牌飞向英雄吸收、回合结束成串弃牌、洗牌卡背从弃牌堆飞回抽牌堆 |
| `HandArcLayout` | `game/presentation/components/hand_arc_layout.gd` | 底部半弧形扇面手牌与双模出牌控制器：按 `uid` 复用已有手牌平滑移位、自动检测同 `uid` 卡牌变形触发翻转动画、新抽牌从抽牌堆坐标错峰飞入手牌、并提供出手前精确屏幕坐标快照接口 `snapshot_hand_transforms()` |
| `TargetingArrow` | `game/presentation/components/targeting_arrow.gd` | 二次贝塞尔弧线指向箭头 |
| `ArenaAtmosphereLayer` | `game/presentation/components/arena_atmosphere_layer.gd` | 战场 2D 活态环境氛围层（斜射柔和尖塔天光光束 + 缓慢飘浮微金浮尘与余烬粒子） |
| `TurnBannerOverlay` | `game/presentation/components/turn_banner_overlay.gd` | 《杀戮尖塔 2》风格非阻塞回合切换卷轴横幅（暖金玩家回合 / 深红敌方回合） |
| `FloatingTextLayer` | `game/presentation/components/floating_text_layer.gd` | 战场物理抛物线弹跳飘字层（初速斜射 + 缩放冲击波 + 重力弧线淡出） |
| `TouchScrollContainer` | `game/presentation/components/touch_scroll_container.gd` | 移动端 HTML5 触屏与鼠标拖拽丝滑惯性滚动容器：支持纵/横拖拽与惯性滑行，拖拽超 8px 自动拦截防误触，彻底解决右侧购物车、左侧卡牌池、机制横条与牌堆弹窗在手机浏览器上手指滑不动的问题 |
| `DeckDraftView` | `game/presentation/views/deck_draft_view.gd` | 纯横屏无顶栏选牌界面（左侧全高极细间距大卡牌池 + 右侧上菜单区与下大字/大行高/大按钮可丝滑滚动购物车） |
| `CombatView` | `game/presentation/views/combat_view.gd` | 单关战斗主界面与事件驱动演出编排：搭载暗金深石板顶栏（含右上角卡组图标与总张数角标）、成熟实体卡墙网格弹窗（完整牌组/抽牌堆/弃牌堆/消耗堆）、四角手绘风能量球与牌堆徽章、以及消费 `card_played.vfx_preset` / `card_exhausted` / `card_transformed` 触发配置化 VFX |
| 美术素材资源 | `game/assets/art/` & `game/assets/cards/` | 战场背景、全身角色立绘与全部 87 张简洁《杀戮尖塔》风独立卡面插画（4 张手绘 `.jpg` + 83 张高清简洁 `.svg`） |
| 简洁卡面生成器 | `tools/generate_card_arts.awk` | 可复用简洁《杀戮尖塔》风 256×192 SVG 卡牌插画批处理生成脚本 |
| 审图画廊页 | `tools/gallery.html` | 手机浏览器审图画廊（含角色场景 + 全部 87 张卡牌插画墙） |

---

## 3. 实现原则
1. **UI 零规则计算**：战斗表现层严格被动订阅 `CombatController` 事件。
2. **特效与卡牌彻底解耦原则**：
   - 严禁在 `CombatView` 或 `CombatVFXLayer` 中出现 `if card_id == "stomp"` 之类的卡牌绑定判断；
   - 所有可复用特效均定义于 `game/data/vfx_presets.json`（由通用视觉原语图层拼装），卡牌 JSON 仅通过可选字段 `"vfx_preset": "<preset_id>"` 引用；任意新旧卡牌只需改一行 JSON 即可复用或切换任意特效。
3. **角色站立感原则**：战场中主角与怪物严禁包裹在方形边框卡片中；统一采用透明去底全身立绘 + 脚底投影 + 脚稳胸动顶点呼吸 Shader。
4. **Shader WebGL2 兼容原则**：`character_standee.gdshader` 严格遵循 Godot 4.3 `canvas_item` + Compatibility（GLES3 / WebGL2）标准语法，不依赖桌面专属特性，确保 Android / iOS / Windows / HTML5 浏览器一致渲染。
5. **轮廓级反馈**：受击闪烁通过 Shader 的 `hit_flash` uniform 作用于角色非透明像素，瞄准反馈通过四角括号与地面光环呈现，彻底消除矩形相框违和感。

---

## 4. 可测试性与验收标准
- 云端 `game/tests/run_tests.gd` 校验：
  1. `VfxDatabase.validate_all()` 校验 `vfx_presets.json` 全部预设、原语类型、锚点与颜色值合法（0 报错）；
  2. `CardDatabase.validate_all(vfx_db)` 校验全部卡牌引用的 `vfx_preset` 均在 `vfx_presets.json` 中存在（0 悬空引用）；
  3. `CombatVFXLayer` 实例化并遍历播放全部 VFX 预设且推进帧更新零脚本报错；
  4. `character_standee.gdshader`、`UnitStageCard` 与全身立绘资源校验通过。
- HTML5 手机浏览器验收：打出蓝牌与金牌（如踩踏、恶魔之焰、恶魔形态、旋风斩、壁垒、腐化、闪电霹雳、重锤等）触发对应层次丰富、明亮通透且带震屏/光晕反馈的配置化特效。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | Phase 1 ~ 1.2 实现设计定稿与同步 |
| 2026-12-02 | Phase 1.3 新增 `character_standee.gdshader`，将 `UnitStageCard` 重构为无相框透明全身角色舞台与四角准星瞄准 |
| 2026-12-02 | Phase 1.4 新增 `CardFlightLayer` 子模块、升级 `HandArcLayout` 错峰抽牌飞入与精确坐标交接、新增 `CombatVFXLayer.play_exhaust_burn()` 焚烧灰烬特效 |
| 2026-12-02 | Phase 1.5 全面转向《杀戮尖塔 2》明亮手绘视觉：接入 8 张专属卡面插画、重做插画卡框与关键词说明气泡、升级无框悬浮意图、紧凑血条状态图标与六边形回合按钮 |
| 2026-12-02 | Phase 1.5.1 修复关键词说明气泡异常纵向拉伸问题，并约束气泡仅在静止选中阅读态显示、拖拽与出牌过程自动隐藏 |
| 2026-12-02 | Phase 2.1 建立纯数据可配置 VFX 预设引擎（`vfx_presets.json` + `VfxDatabase` + 12 种通用原语），为全部蓝/金/远古卡牌配置可复用特效预设，实现卡牌与特效彻底分离 |
| 2026-12-02 | Phase 2.2 新增卡牌消耗销毁（`card_exhaust_dissolve` / `card_shatter`）与卡牌变形转化（`card_transform_morph` / `card_morph` + 3D 翻面动画）全路径演出；移除 5 张多人联机卡并为全部 87 张单人卡牌配置简洁《杀戮尖塔》风独立卡面插画与全卡画廊 |
| 2026-12-02 | Phase 2.3 完成全部 87 张卡牌的《杀戮尖塔 2》精确纯 JSON 升级版（`+`）配置、重做高辨识度升级牌样式（翠绿发光标题 + 右上翡翠星辉徽章 + 降费绿数字 + 选牌页升级预览开关），并全面重构战斗界面 HUD（锻铁焰轮能量球、立体叠卡抽/弃牌堆、紫焰消耗堆、金属斜切结束回合铭牌、暗金顶栏右上牌组图标与 5 列实体卡墙网格弹窗） |
| 2026-12-02 | Phase 2.4 全面精雕 UI 细节与微动效：升级精细边缘羽化+轮廓光 Shader、新增战场天光浮尘氛围层与非阻塞回合切换横幅、物理抛物线弹跳飘字、角色攻击/受击挤压弹性形变、升级/金卡扫光流光、弹窗缩放淡入与卡墙悬停微放大，并将选牌页重做为左紧凑卡池+右宽敞购物车式牌组栏 |
| 2026-12-02 | Phase 2.5.1 按纯横屏游玩体验重构 `DeckDraftView`：右侧购物车栏收窄至固定 276px 并移除卡牌描述（仅保留费用、卡名、升级态高亮及 `×N`/`-`/`+`），左侧大卡池按真实宽屏宽度动态铺满并放大单卡尺寸以显著提升可读性；同时提升 `CardView` 文字清晰度并彻底移除易缺字的特殊星号字符 |
| 2026-12-02 | Phase 2.6 深度细节与手感打磨：1) `StatusBadgeBar` 彻底去除方框改纯无框矢量图标+大号粗描边数字并补齐全部 STS2 怪物状态图标；2) `UnitStageCard` 血条收细至 16px；3) `CardView` 升级牌回归《杀戮尖塔》克制风格（仅亮绿标题+`+`号）并新增 `set_scroll_friendly(true)` 彻底解决触屏在卡牌上滑动卡顿；4) `CombatView` 实现多只怪物/多段攻击逐段错峰时间轴与英雄逐次猩红受击动效；5) `DeckDraftView` 收紧牌间距放大卡面，右侧增加一键【升/已+】按钮与 1~5 级难度选择器 |
| 2026-12-02 | Phase 2.6.1 1) 移除选牌页易引起混淆的“起始关 1~5”按钮，固定从第 1 关海洋混混起按序挑战，仅保留清晰唯一的 1~5 级难度选择器；2) 在 `CombatView` + `Main` 实现每场胜利后 5 张实体奖励卡牌 5 选 1 界面（含白/蓝/金稀有度标牌、随机升级版+、查看当前牌组与跳过选项），选中后永久加入连战卡组并更新演化形态 |
| 2026-12-03 | Phase 2.6.2 1) `CombatController.is_card_bonus_ready()` 纯数据扫描 ECA 条件分支（如邪眼本回合消耗、怨恨失血、契约终结消耗堆、拆卸易伤目标、坚定不移首次格挡翻倍等）并驱动 `CardView` 金黄呼吸高亮外框；2) `CardView` 描述升级 `RichTextLabel` 富文本着色（高于原值亮绿 `#4dff79`、低于原值亮红 `#ff6b6b`、原值纯白），未指向敌人时仅算玩家自身力量/虚弱修正，拖拽指向不同敌人或移出敌人时实时按目标敌人的易伤/缓慢/无实体动态刷新数字与颜色 |
| 2026-12-03 | Phase 3.0 纯横屏 UI 深度重构：1) `CardView.DEFAULT_SIZE` 全局统一拉高至 `168×266` 并扩展下半部文案空间，选牌页/手牌/牌堆/奖励页高度比例完全一致；2) `DeckDraftView` 移除顶部通栏导航条，左侧全高铺满极细间距大卡牌池，右侧重构为「上独立菜单区（形态+全屏+快捷工具）+ 下大字(16px)/大行高(42px)/大操作按钮(32~40px)购物车」；3) `CombatView` 战后 5 选 1 奖励页彻底移除外层大面板框，改为《杀戮尖塔》全屏通透暗幕凌空悬浮 5 张大高卡样式 |
| 2026-12-03 | Phase 3.0.1 修复 HTML5 移动浏览器全屏与退出全屏问题：`FullscreenHelper` 合并检测浏览器 Fullscreen API 与 `DisplayServer` 真实状态、在按钮 `button_down`/`pressed_down` 阶段触发并内置抬手同步手势兜底；退出时同步清理浏览器全屏与横屏锁；`DeckDraftView` 与 `CombatView` 改为实时轮询 + 可见性切换同步按钮文案，彻底根除跨页状态错位与假死反转 |
| 2026-12-03 | Phase 3.0.2 重塑 `StatusBadgeBar`（`HFlowContainer` 自动多行排布）：彻底去除所有黑框、黑描边与黑底阴影圆保持 100% 透明背景，数字改置图标正右侧横向排布，并为全部能力牌（凶恶、恶魔形态、势不可当、无惧疼痛、黑暗之拥、狱火、绯红披风、薪火之源、火焰屏障、狂怒、连环拳等）补齐专属透明图标与叠加数值显示 |
| 2026-12-03 | Phase 3.1 战斗内右上角牌组总览、抽牌堆、弃牌堆、消耗堆弹窗彻底移除居中大框（学习《杀戮尖塔》全屏通透暗幕铺满横屏 `5~8` 列大卡展示）；选牌页新增「全部角色 / 铁甲战士 / 静默猎手」角色筛选按钮组与智能角色推荐套牌；`CardView` 为静默猎手卡牌呈现经典森翠绿卡框配色并补齐中毒/敏捷/小刀/保留/奇巧/荆棘关键词气泡；`StatusBadgeBar` 补全静默猎手全部状态与能力透明图标 |
| 2026-12-03 | Phase 3.1.1 H5 极限省流量构建优化：新增 `tools/subset_font.py`（扫描源码+JSON自动裁剪单字重中文字体子集，17MB 骤降至 ~400KB）、`tools/optimize_web_assets.py`（构建期按显示尺寸优化 JPG）、`project.godot` 全局 2D 纹理改为 Lossy WebP 且关闭 mipmaps 与双份 VRAM 压缩、`export_presets.cfg` 消除原件与导入产物双份打包；新增 `tools/postprocess_web.py` 集成 `wasm-opt -Oz` 压缩与双桶内容指纹 Service Worker（`sw.js` 长期缓存 `index.wasm`，更新仅下增量 `index.pck`，未更新二次打开近 0 流量秒开） |
| 2026-12-03 | Phase 3.1.2 根治 HTML5 全屏按钮失效与双触发反转：`FullscreenHelper` 在 Web 端新增按 Canvas 归一化比例精准覆盖在 Godot 全屏按钮正上方的 100% 透明原生 DOM `<button id="ai-card-fs-hotspot">`，由浏览器原生同步 `click` 直接调用 `requestFullscreen()`/`exitFullscreen()` 并阻断穿透到底下 Canvas，同时以 `document.fullscreenElement` 为 Web 端唯一权威状态真源；`DeckDraftView` 与 `CombatView` 按可见性与弹窗遮挡自动同步热区显隐与位置 |
| 2026-12-03 | Phase 3.2.1 彻底移除旧居中手牌选择弹窗，改为《杀戮尖塔》无弹窗原位手牌多选确认界面：`HandArcLayout` 新增 `enter_selection_mode()`，底部手牌直接点击丝滑飞升至屏幕正中待确认槽（再点可取消放回，支持一次选满多张如丢弃 2 张），下方亮出翡翠绿【确认】按钮一次性批量提交并播放飞行特效 |
| 2026-12-03 | Phase 4.0.1 根治移动端 Chrome HTML5 点击开始游戏进入地图时触发 `WebGL context lost` 黑屏问题：1) `project.godot` 设置 `display/window/dpi/allow_hidpi=false` 避免高 DPR 手机 3× 帧缓冲与字形图集显存暴涨；2) `DeckDraftView` 默认显示铁甲战士单角色池并新增 `release_pool_cards()`/`ensure_pool_built()` 在切离选牌页时立即释放卡池节点，滚动池内 `CardView` 关闭昂贵阴影；3) `RunMapView` 关闭 `draw_polyline(..., antialiased=true)` 移动 WebGL2 高危抗锯齿参数、移除 `_process()` 每帧动态修改 `shadow_size` 顶点重建并缓存怪物立绘纹理；4) `tools/postprocess_web.py` 在 `<head>` 注入 WebGL2 `antialias: false` 保护拦截 |
| 2026-12-03 | Phase 4.0.2 1) `UnitStageCard` 血条由易被文字/蓝盾撑粗的 `PanelContainer` 彻底重构为严格物理锁定 `10px` 高度的独立 `Panel` + 顶层悬浮数字（不撑粗血条 1px），蓝盾收精为 `22×24`；2) 新增真实 Chromium + Playwright WebGL2 端到端点击交互与截图验收脚本 `tools/e2e_web_verify.py`，集成至 GitHub Actions 发布门禁，每次上线前自动模拟【选牌 → 点击开始游戏进地图 → 切换地图 → 进战斗 → 打牌/结束回合】并输出实机截图肉眼核验 |
| 2026-12-03 | Phase 4.0.6 1) 修复 `CombatView._choice_overlay`（原位手牌消耗/弃牌/升级选择暗幕）遗漏 `MOUSE_FILTER_IGNORE` 导致吞掉底部手牌点击的问题，并补充自动化断言与真实浏览器拖拽打燃烧契约+点选消耗全链路 E2E 验收；2) `project.godot` 恢复 `allow_hidpi=true` 并在 `postprocess_web.py` 将 Web 端 `devicePixelRatio` 温和封顶至 `2.0`（实现视网膜 2× 超清锐利画质且比 3× 省 55% 显存）；3) 全量汉化 `enemies_sts2_full.json` 残留的 16 个英文招式名（如 `First Acid Goop` → `酸液喷吐`） |
| 2026-12-03 | Phase 4.0.7 彻底根治手机全屏右侧裁切与中文字体模糊：1) `postprocess_web.py` 彻底移除 `window.devicePixelRatio` 篡改，消除 3× 手机全屏 1.5× 错位放大裁切；2) `export_presets.cfg` 强制锁定 `#canvas` 为 `position: fixed; inset: 0; width/height: 100%`，`FullscreenHelper` 在 `fullscreenchange`/`orientationchange` 后 60/220/520ms 连续同步 `resize` 与热区；3) `subset_font.py` 恢复 `hinting=True` 且 `Main` 对 `FontFile` 开启 `oversampling=2.5` 与 `HINTING_NORMAL`，小字号中文清晰锐利；4) `e2e_web_verify.py` 新增真实安卓全面屏 `915×412 @ DPR=3.0` 实机几何断言与截图验收 |
| 2026-12-03 | Phase 4.0.8 对齐《杀戮尖塔》纯净战场与单位情报详情交互：1) `UnitStageCard` 移除英雄与怪物常驻名称显示、将怪物意图徽章直接紧贴怪物头顶悬浮、同时开放英雄与怪物全身点击信号；2) `StatusBadgeBar` 抽取同源正/负面状态分类与中文详解接口 `collect_unit_status_entries()`；3) `CombatView` 新增《杀戮尖塔》侧边情报浮卡（点击英雄或非出牌态点击怪物弹出：名称、生命/护甲、怪物下步意图详述及正面状态/负面状态逐条中文解释，点空白/再点自动收起） |
| 2026-12-03 | Phase 4.1 卡牌比例与全流程《杀戮尖塔》1:1 原味对齐：1) `CardView.DEFAULT_SIZE` 整体放大至 `186×298`，插画区高度由 `96px` 大幅拉高至 `138px`（占比提升至 ~46%，类型胶囊精准下移至 `y=127`）；2) 战后奖励两屏、营火休息处与商人地毯商店全面对齐《杀戮尖塔》原版按钮位置（右下前进/确认、左下取消/离开、居中跳过）与单点购牌/两步删牌/两步锻造确认交互 |
| 2026-12-03 | Phase 5.0 首页双模式、6 位宏观聚类英雄与套牌角色下拉框：1) 新增首页 `HomeView`（`game/presentation/views/home_view.gd`）提供【标准模式】与【套牌模式】两大入口；2) 新增标准模式选角殿堂 `CharacterSelectView`（`game/presentation/views/character_select_view.gd`），3×2 陈列 6 位酷帅原创角色高清立绘（`game/assets/art/heroes/hero_{kane,vera,bastion,sera,zero,locke}.jpg`，同步纳入 `tools/optimize_web_assets.py` 420px Web 轻量化瘦身），右侧预览 4 打击 + 4 防御 + 2 张代表性白卡实体卡与 1~5 级难度选择；3) 升级 `DeckDraftView`，原「推荐套牌」按钮替换为 `OptionButton` 下拉框，点开列出全部 6 位角色初始卡牌并新增【← 首页】返回入口；4) `Main`、`CombatView`、`ShopView` 全链路贯通 `CardSynergyService` |
| 2026-12-03 | Phase 5.0.1 卡面与奖励选牌屏极致去冗余优化：1) 彻底移除 `CardView` 底部多余的黄色 `#标签` 行，将全部下半卡面空间释放给效果正文（字号提升至 15px）；2) 战后卡牌奖励选牌页隐藏上方全部多余标题/提示文字，5 张大卡放大至 `1.15×` 满屏居中展示；3) 清理套牌模式下拉框标题末尾多余符号 |
| 2026-12-04 | Phase 5.2 标准模式与首页角色全面焕新：基于 18,000 场真战无监督模块度聚类重定义的 6 位新角色全面替换至 `game/assets/art/heroes/hero_{raine,morpheus,rinya,cangqiong,asura,setsuna}.jpg`（同步更新 `tools/optimize_web_assets.py` 420px Web 瘦身配置），首页 6 角色立绘廊、标准模式 3×2 选角殿堂与套牌模式角色初始牌下拉框全自动数据驱动呈现新角色 |
| 2026-12-04 | Phase 5.3 标准模式全屏 6 英雄横排选角与血条剧毒绿色预测段：1) 重构 `CharacterSelectView` 为 6 英雄从左到右一字排满全屏的横屏海报式选角页，移除初始卡牌预览，底部三段式操作条（最左【← 返回主菜单】｜ 中间英雄简洁描述 + 1~5 级难度选择条 ｜ 最右【开始战斗 →】）；2) `UnitStageCard` 10px 纤细血条内新增 `_poison_hp_fill` 翠绿毒伤覆盖段（精确覆盖 `[max(0, hp - 预计下回合毒伤), hp]` 区间，含玩家触媒多次跳毒预测，50 血中 50 毒整条当前血量全变绿且物理高度仍严守 `<= 10px`） |
| 2026-12-04 | Phase 5.5 严格对标《杀戮尖塔 2》极简无框 UI 与交互重构：1) `CombatView` 点击英雄/怪物状态检视彻底移除外层大黄框与 `ScrollContainer` 滚动条，改为全屏通透无框 `HFlowContainer` 流式平铺全部意图与正/负面状态浮标，零遮挡零截断；2) `CharacterSelectView` 6 张英雄立绘 0 边距无缝铺满全屏且彻底零文字覆盖，移除底部大黑框，仅在画幅底边极简悬浮【← 返回】/【◀ 难度 X ▶】/【战斗 →】；3) `RunMapView` 彻底删除节点方框、怪物名与底栏文字，改为经典《杀戮尖塔》手绘纯图标地图（普通怪骷髅 / 精英双角恶魔头骨 / Boss 王冠巨兽 / 火堆 / 商店 / 宝箱），单击脉冲图标直接进房；4) 战后卡牌奖励与宝箱 5 选 1 升级为《杀戮尖塔 2》「单击高亮上浮选中 → 点击【确认】收入卡组 / 【跳过】」防误触交互；5) 首页 `HomeView` 同步去除大段文字说明 |
| 2026-12-04 | Phase 5.5.1 彻底根治全游戏卡牌“有大有小”与地图卡组弹窗过小问题：1) `CardView` 文案区外层增加 `Control(clip_contents=true)` 隔离容器并按纯文本字数自适应字号（15/13/12/11px），阻断长描述反撑破外框，确保 172 张牌物理尺寸 100% 严格锁定为 `186×298`；2) 地图界面 `RunMapView`（卡组查看与宝箱选牌）、营火 `RestSiteView`（卡组与锻造选牌）与商店 `ShopView`（卡组与删牌）全面统一采用与战斗抽/弃牌堆 100% 同款的等比例大卡网格布局（`card_scale` `0.98~1.32`） |
| 2026-12-04 | Phase 5.6 英雄与怪物死亡演出动画与战斗节奏优化：`UnitStageCard` 新增 `play_death_animation()`（0.98s 猩红爆闪震颤 -> 仰倒下沉萎缩 -> 余烬淡出），放慢攻防受击与敌方行动时间轴（~1.45× 舒缓节奏），`CombatView` 在战斗结束时完整等待死亡动画与灵魂爆裂特效播完（>=1.25s）再弹出战利品/结算界面 |
| 2026-12-04 | Phase 5.6.1 优化 `CombatView` 无框状态浮标锚定：`HFlowContainer` 改为 `VFlowContainer` 从上往下竖排，点击英雄时贴身列在英雄右侧、点击怪物时贴身列在该怪物左侧（超单列高度自动续排第二列，绝不飞至顶栏、绝无外框与滚动条） |
| 2026-12-04 | Phase 5.6.2 动效与交互三大精修：1) `HandArcLayout.clear_non_retained_cards()` + `CombatView._on_end_turn_pressed()` 在回合末弃牌时清除非保留手牌节点，根治洗牌重抽到同 `uid` 卡牌时原地不动不从抽牌堆飞出的问题；2) `CombatVFXLayer` 新增 `play_attack_projectile()` 实现从攻击者直达受击者的弯月剑气斩击波（英雄）、猩红三连爪气波（怪物近战）与高能远程弹道流束（怪物远程），抵达瞬间（+0.16s）触发命中受击与震屏；3) 彻底修复奖励/宝箱选牌页因 `CardView.enable_hover_zoom` 覆写缩放导致选中牌反变小的问题，改以中心为轴放大至 `1.26×`、上浮 `24px` 并将未选中牌轻压暗退后 |
| 2026-12-04 | Phase 5.6.3 攻击/防御/施法三套角色动作 + 逐击实时同步扣血机制：1) `UnitStageCard` 新增 `play_defend_stance()`（下蹲举盾+冰蓝护盾辉光）与 `play_cast_motion()`（昂首浮空蓄能+圣金/奥术施法辉光），与 `play_attack_lunge()` 构成英雄与怪物通用的三大鲜明动作；2) `UnitStageCard.apply_visual_vitals()` + `CombatView` 时间轴延迟同步机制彻底解决“血条先扣、受击动画后播”的割裂感——多段攻击每次剑气/弹道撞击目标瞬间才实时扣掉该次血量与护甲，并在整条时间轴结束后执行权威收尾同步 |
| 2026-12-05 | Phase 5.6.4 奖励选牌与商店聚类来源极简角标：`CardView` 新增 `set_cluster_tier_badge(source_tier)`，在卡牌奖励（`CombatView`）与商店（`ShopView`）为来自小/中/大聚类的卡牌右上角展示精致 22×22 圆角角标（`小` 赤金 / `中` 天蓝 / `大` 翠绿，全局随机牌不显示），便于玩家实机检验三层胜率相关性聚类推荐准确度 |
| 2026-12-05 | Phase 5.6.5 修复 `CombatView._on_end_turn_pressed()` 中保留牌判定误调用 `is_retained()` / `equilibrium` 导致回合结束保留（如蛇咬、计划妥当、幻影之刃小刀）未生效的 Bug，统一修正为 `hc.is_retain(state)`、`hc.is_ethereal(state)` 与 `well_laid_plans`，并新增 UI 端到端自动化测试锁死 |
| 2026-12-05 | Phase 5.6.6 商店购牌升级为两步防误触确认交互：`ShopView` 新增 `_buy_confirm_overlay`，单击任意货架卡牌不再直接扣费买走，而是居中 `1.22×` 放大预览卡面/关键词/小中大角标与价格，点击【确认购买】才扣金币并收入卡组（支持【取消】） |
| 2026-12-05 | Phase 5.7 全项目《杀戮尖塔 2》原生 UI 规范统一大重构：① **全面去大框**：彻底移除 `ShopView` 最外层黄色大框、`CombatView` 战利品/结算金色大框、`HomeView` 双模式粗边黑框、`DeckDraftView` 左卡池与右栏粗金双框，所有元素无框直铺暗幕画幅；② **全站按钮位置 100% 统一**：所有取消/返回/跳过（看卡组、牌堆查看、删牌/锻造/购牌/休息取消、5 选 1 跳过）统一锚定**左下角**红底，所有确认/离开/前进（商店【离开 →】、营火/战利品【前进 →】、购牌/删牌/锻造/休息/选牌/宝箱/成长【确认】、战斗手牌选择【确认】）统一锚定**右下角**绿/金底；③ **全关键消费与抉择两步防误触确认**：营火【休息】、宝箱二选一、Boss 过幕成长三选一全部升级为先选高亮再点右下角【确认】，宝箱 5 选 1 同步补齐 `小/中/大` 聚类角标 |
| 2026-12-05 | Phase 5.7.1 修复战利品/多覆盖层叠加时左下角【← 返回】点击被吞与主卡组混入临时牌两大 Bug：① `CombatView` 将 `_pile_overlay` 移至 `_result_overlay` 之后且每次打开全部 View 覆盖层（`CombatView` / `RunMapView` / `ShopView` / `RestSiteView`）均执行 `move_child(..., get_child_count() - 1)`，彻底根除 Godot 4 场景树输入拦截导致返回退不出的问题；② `CombatView._show_full_deck_modal()` 与顶栏卡组计数改为严格基于持久化主卡组 `_deck_ids_snapshot`，彻底剔除战斗中临时生成的伤口、灼伤、小刀、幻影小刀等衍生牌 |
| 2026-12-05 | Phase 6.1 战斗视觉全面升级：① 为 6 位英雄独立定制透明底全身战斗立绘（`game/assets/art/heroes/battle_*.svg`，武器与轮廓一眼区分），在 `CombatView` + `UnitStageCard` 中按所选角色动态切换形象，并区分为 **3 位近战（冲锋挥斩 `play_attack_lunge`：烈焰重劈/熔岩震荡/绯红电光瞬影斩）** 与 **3 位远程（原地蓄力抬手释放 `play_ranged_attack`：翡翠剧毒抛物弹/三连紫银飞刀齐射/冰蓝符文星光矢）** 六套截然不同的攻击动态与弹道特效；② 编写 `tools/generate_rich_card_arts.awk` 全面重绘全牌库 173 张卡牌 SVG 插画，采用 5 层电影感暗黑奇幻复合构图（12 套氛围光场 + 8 种场景剪影 + 28 种精细语义主视觉物象 + 个性化粒子与暗角），大幅提升卡面复杂质感与区分度 |
| 2026-12-05 | Phase 6.2 卡牌插画“名画合一”与高区分度专项重绘：彻底升级 `tools/generate_rich_card_arts.awk` 为 **42 种高度具象多部件独立画题 + 精确逐卡 ID 一对一语义映射**，根治同类主题撞脸与文不对题问题（如 `card_snakebite.svg` 蛇咬重绘为正面扑击张口露双滴毒獠牙的眼镜蛇头与猩红血孔、`card_serpent_form.svg` 群蛇形态为三蛇盘旋昂首图腾王冠、`card_sidestep.svg` 侧步为向左疾退敏捷闪避残影与贴身劈空红刃），全牌库 173 张 SVG 全部同步重绘更新 |
| 2026-12-05 | Phase 6.2.1 卡牌统一深炭石板卡框去红蓝化：`CardView` 彻底取消按“攻击红/技能蓝/能力黄”对整张卡面染色的多余区分（类型已清晰写在卡图底边正中类型胶囊内），全牌库统一采用克制高级的深暖炭黑石板卡身，仅按稀有度（白卡冷铁银 / 蓝卡冰蓝宝石 / 金卡鎏金琥珀 / 状态诅咒暗紫）区分标题栏与金属镶边，同时补齐 `CombatView.ROLE_BATTLE_VISUALS` 中第 6 角色 `demon_blademaster` 战斗全身立绘与瞬影斩映射 |
| 2026-12-05 | Phase 6.3 战斗英雄立绘与多动作全面精修：① 彻底废弃简陋脚本矢量小人，使用手绘厚涂粗描边《杀戮尖塔 2》暗黑奇幻风重绘全 6 位**严禁露写实人脸的神秘面具/兜帽全身战斗立绘**（`game/assets/art/heroes/battle_{raine,morpheus,rinya,cangqiong,asura,setsuna}.jpg`：恶魔骨面大剑 / 鸦骨鸟嘴毒师 / 紫兜帽兽骨飞刀 / 无面星环符文使 / 黑铁双角熔岩锤盾 / 斗笠鬼面太刀浪人）；② `character_standee.gdshader` 升级支持 `key_mode` 双色幕高精度羽化抠图与二次消溢色（绿幕 `#00FF00` + 品红幕 `#FF00FF` 专为绿毒墨菲斯护色）；③ `UnitStageCard` + `CombatView` 落地 **8 种差异化动作系统**：重装跃空砸击、极速残影瞬斩、标准近战冲锋、远程后仰齐射、举盾防御、普通施法、**特殊卡牌专属动作**（形态/能力牌腾空觉醒爆发、全屏核弹回旋冲击、自残献祭血焰颤栗），以及格挡稳住 / 轻伤后仰 / 重击 15° 踉跄三种差异化受击动作 |
| 2026-12-05 | Phase 6.3.1 标准模式极简选角封面重绘 & 弃牌选牌奇巧高亮：① 彻底重绘 6 张 `9:16` 竖幅极简《杀戮尖塔 2》无脸面具手绘角色封面（`game/assets/art/heroes/hero_{raine,morpheus,rinya,cangqiong,asura,setsuna}.jpg`），统一粗黑墨线 + 2 色干净暗雾渐变 + 人物严格居中适配 6 列无缝选角墙，零繁复杂物与写实人脸；② `CombatView._show_hand_choice_modal` 与 `HandArcLayout.enter_selection_mode` 新增 `highlighted_uids` 支持：当进入弃牌选择态（`discard`）时，所有带【奇巧(Sly)】属性的手牌（含原版奇巧牌与本回合被赋予奇巧的牌）自动亮起金黄脉动高亮框并提示“★ 奇巧：弃置免费打出” |
| 2026-12-06 | Phase 6.3.4 战斗英雄高饱和鲜亮《杀戮尖塔 2》色彩精修：全面重绘 6 张高明度、高饱和无脸面具全身战斗立绘（猩红亮银雷恩 / 翡翠翠绿墨菲斯 / 亮紫罗兰凛夜 / 钴蓝象牙鎏金苍穹 / 亮铜赤红阿修罗 / 朱红瓷白刹那），彻底根治战斗画面中角色发黑发沉的问题；同步在 `character_standee.gdshader` 中加入明度增强、饱和度增强与暗部微提参数，使人物在尖塔战场背景上鲜亮通透、立体跃出 |
| 2026-12-06 | Phase 6.3.5 战斗单位名牌浮标 + 14 种独立状态/特性高清矢量图标 + 血条破防金线：① `CombatView._show_unit_inspect` 无论单位有无意图/状态，永远在第 1 张卡片置顶醒目展示英雄/怪物名字、血量/护甲及破防阈值提示，并在每条状态详情卡片左侧嵌入同源状态矢量图标；② `StatusBadgeBar._TransparentGlyph` 全量补齐 14 种此前落入默认星形的独立专属矢量图标（仪式兽 `ringing` 鸣响震荡钟铃、`plow` 猛冲护势双角破防盾、`frail` 冰蓝裂盾、`artifact` 鎏金八角护符、`ritual` 仪式焰冠、`metallicize` 精钢六角盾、`sloth` 紫蜗牛、`mind_rot` 毒紫大脑、`disintegration` 猩红碎块、`sandpit` 流沙漩涡、`slippery` 滑溜水滴、`asleep` 弯月Z、`steam_eruption` 蒸汽云、`withering_presence` 枯萎火环）；③ `UnitStageCard` 血条新增 `plow` 猛冲护势金色破防眩晕阈值刻度线 |
| 2026-12-06 | Phase 6.3.6 非单体目标牌固定悬停与黄色目标选中框实时数值预览：① `HandArcLayout` 在 `DRAGGING_NON_TARGET` 状态下改为与单体指向牌一致的底部中央固定悬停位（不再随指尖移动遮挡战场目标），并新增 `non_target_drag_changed(active, card_uid, ready_to_play)` 信号；② `UnitStageCard` 的 `_TargetBrackets` 与 `_GroundShadow` 新增 `yellow_box` 黄色四角括号准星与金色地面光环模式（与攻击瞄准红框同款的锐利四角括号，无封闭方框与底色填充，英雄与怪物舞台统一支持）；③ `CombatView` 新增 `_refresh_non_target_yellow_preview` 与 `_build_unit_effect_preview`，仅对直接作用在全体/随机怪物的伤害/减益/毒爆牌令怪物亮黄角框、仅对直接加格挡/回血牌令英雄亮黄角框并实时标明真实数值；杂技、早有准备、战斗专注等无指向操作牌绝不选中任何目标、不出现选中框 |
| 2026-12-06 | Phase 6.3.8 群杀（AOE）专属全屏特效与全怪同步受击演出：① `ActionExecutor` 与 `CombatController` 为全部 `all_enemies` 群体攻击及全体引爆中毒（`trigger_poison`）事件补齐 `is_aoe`、`aoe_wave`、`aoe_card_id` 同步波次元数据；② `CombatVFXLayer` 新增 `play_aoe_sweep()` 5 套专属群杀全敌阵大特效（`cleave` 旋风巨刃正反横扫、`dagger_rain` 暴雨飞刀齐射、`thunder` 天罚连锁雷霆、`fire_wave` 烈焰焚天爆浪、`poison_wave` 剧毒瘴气风暴），附带氛围闪屏与同步震屏；③ `CombatView._on_combat_events` 将同一波次群攻伤害聚合为一个同步包交由 `_handle_aoe_damage_wave()` 演出，英雄挥砍一次、全敌阵群杀特效一次扫过、本波所有怪物 100% 同一瞬间同步白闪/震退/掉血/飘字，彻底告别逐个挨个打击 |
| 2026-12-06 | Phase 6.3.10 全房间可重玩（重选）与地图返回上一房间机制：① `Main` 新增统一进房前快照 `_room_entry_snapshot`（记录卡组、生命、最大生命、金币、删牌费用、祝福、固定房间种子与 `CardSynergyService` 本局已见频次账本），并在战斗/商店/休息处/宝箱点击重开或【重选】时 100% 幂等无漏洞回滚重选；② `ShopView`、`RestSiteView` 顶栏与 `RunMapView` 宝箱弹窗均新增【重选】按钮，允许玩家撤销本房操作重新选择；③ 离开商店、休息处或宝箱回到地图后，只要尚未选择进入下一个关卡，地图顶栏显示醒目【返回商店 / 返回休息处 / 返回宝箱】按钮，且地图上刚刚离开的该节点图标也支持直接点击返回原房间继续选购或点【重选】撤销 |
| 2026-12-06 | Phase 6.4 全量 173 张卡牌插画 1 对 1 独立重绘（彻底消除换色撞图）：① 淘汰旧版 42 模板复用机制，拆分为 `tools/gen_card_art_batch_1.awk`~`batch_4.awk` 4 个模块化独立生成器，为全部 173 张 SVG 卡牌逐一按中文牌名量身绘制独一无二的具象主体构图（如肾上腺素=荧光玻璃注射针管+心电脉冲波，原始力量=裂地熔岩巨拳+金色远古巨兽图腾，突破极限=炽焰崩断黑铁锁链，爆发=碎裂三棱晶分身虚影，倾泻=悬崖发光卡牌瀑布等）；② 跨全库 173 张去色去 ID 几何 MD5 审计通过 `173/173` 零撞图（`BAD=0, FORBID=0, UNIQUE_GEOM=173`），100% 兼容 Godot 4.3 ThorVG 高清渲染 |
| 2026-12-06 | Phase 6.4.1 修复商店删牌确认与休息处锻造确认等二次弹窗被底层卡牌能量数字穿模 Bug：① 收紧 `CardView` 内部装饰件相对 `z_index`（扫光 1 / 能量徽章 2 / 升级星标 3 / 聚类角标 4 / 关键词 6 / 悬停 8，最大叠加仅 14）；② 统一拉开 `ShopView`、`RestSiteView`、`RunMapView` 三级覆盖层 `z_index` 步长（一级网格 40 → 二级确认层 90 → 顶层卡组只读层 140），彻底根治底层能量徽章刺穿暗色确认遮罩与前景卡牌的问题 |
| 2026-12-06 | Phase 6.4.2 回滚非目标牌底部锁定悬停与黄色目标框，改为选中态卡面直接显示作用在目标上的真实数字：① 完整回滚 `HandArcLayout`、`UnitStageCard`、`CombatView` 中 Phase 6.3.6 及其后续黄色选中框相关改动，非目标牌恢复自然随指尖拖拽且不在英雄或怪物身上画黄色框；② 升级 `DamageCalculator.format_card_description()` 与 `CombatController.preview_card_description()` 支持 `include_non_target_actual`：当不需要选定目标的牌处于选中态时，卡面上的伤害/格挡数字直接显示作用在真实目标上的最终值（如敏捷/脆弱/坚定不移修正后的格挡值、以及群攻牌计入各存活怪物易伤/缓慢/无实体后的真实伤害，不同目标值按序简洁展示如 `4/6`，一致时合并为单值） |
| 2026-12-06 | Phase 6.4.4 彻底根治移动端 Web 全屏按钮点击经常无反应（含战利品结算页/商店与休息处子弹窗场景）：① 修复 `CombatView`（战利品 `_result_overlay` 与手牌选择 `_choice_overlay`）、`ShopView`（全部 4 个 `offset_top=46` 子遮罩）、`RestSiteView`（全部 4 个 `offset_top=46` 子遮罩）顶栏 `[全屏]` 按钮明明完全露出却被 `has_modal` 误关原生 DOM 热区的致命 Bug，并在 `CombatView` / `DeckDraftView` 移除 Web 端 `_on_fullscreen_pressed()` 吞事件提前 `return`，统一抽取 `should_enable_fullscreen_hotspot()` 精确判定；② 全面升级 `FullscreenHelper`：`ai-card-fs-hotspot` 改为 `touchend`（28px 宽容手指微滑容差）+ `click` 双通道同步触发并共享 `380ms` 防抖锁（失败即自动释放锁允许下一通道补救），`layoutHotspot()` 改为以按钮中心点对称外扩（最小 `44×38px`）并 clamp 在 Canvas 内杜绝竖屏右溢偏移，补充 `window.visualViewport` resize/scroll 监听与 400ms 轻量重排，且 `requestFullscreen` 具备多级 Promise 拒绝回退链（`documentElement` 带参 → 无参 → `webkit` → `canvas` → `body`） |
| 2026-12-06 | Phase 7.0 套牌模式五职业筛选器 + 战斗动态按需职业 UI + 258 张新卡独立 SVG：① `DeckDraftView` 角色筛选栏新增故障机器人（冰蓝）、储君（星金）、亡灵契约师（冥紫）按钮，支持套牌模式自由筛选与构筑；② `CardView` 新增左上角能量球下方的金色星费五角星徽章 `_StarCostBadge`；③ `CombatHudWidgets` + `CombatView` 实现三大动态按需 UI：任意角色首次拿到星星牌即显现 `StarCounterWidget`（星星计数器），首次打出「召唤」牌后即在英雄身旁显现 `OstyCompanionWidget`（奥斯提骷髅手 `osty_hand.svg` 与独立血条/受击动画），持有充能球牌或生成充能球时在英雄头顶弧形显现 `OrbSlotsWidget`；平时未涉及对应机制的角色界面 100% 保持整洁隐藏 |
| 2026-12-06 | Phase 7.1 12 英雄视觉矩阵与黑底全身战斗立绘：① 复用原有 6 位英雄选角与战斗立绘（`raine`/`morpheus`/`rinya`/`cangqiong`/`asura`/`setsuna`），为新增 6 位涌现英雄（`augustus`/`zero`/`mora`/`selene`/`lyra`/`viktor`）全新绘制 6 张高清选角立绘（`hero_*.jpg`）与 6 张纯黑底全身战斗立绘（`battle_*.jpg`）；② `character_standee.gdshader` 与 `UnitStageCard.set_hero_appearance()` 新增 `key_mode == 2`（纯黑底高精度软抠图，结合最大通道峰值与饱和度彻底去纯黑底同时保护暗部铠甲与高饱和特效）；③ `HomeView` 升级为 2×6 缩略矩阵，`CharacterSelectView` 升级为 2 行 × 6 列全屏无缝 12 英雄选角矩阵（图面零遮挡 + 底部极简选中名/代表牌微标），`CombatView.ROLE_BATTLE_VISUALS` 与专属大招演出清单全面覆盖全部 12 角色与 5 大职业 |
| 2026-12-06 | 优化故障机器人充能球与亡灵契约师奥斯提站位：① `CombatState.DEFAULT_ORB_SLOTS` 调整为 `1`（每名英雄默认初始 1 个充能球槽位，可通过扩容/暴涨等卡牌增槽）；② 新增 `UnitStageCard.get_stage_anchor()`（`clip_contents = false` 自由定位舞台节点），将 `OrbSlotsWidget` 与 `OstyCompanionWidget` 从 `VBoxContainer` 迁移至该锚点彻底消除垂直挤压错位；③ `OrbSlotsWidget` 升级为以英雄躯干为圆心的半环绕轨道排布（1 球悬于头顶 C 位，多球自右前方 0 号首发激发位逆时针环绕英雄周身）；④ `OstyCompanionWidget` 精确定位于英雄正前方前排（`position = Vector2(216, 62)`），真正挡在英雄与怪物之间发挥护卫视觉效果 |
| 2026-12-06 | 彻底消除状态栏默认通用金星与模糊说明（全五职业+联机 73 个状态 100% 补齐专属矢量图标、能力牌中文名与精准动态描述）：① `StatusBadgeBar` 一次性补齐故障机器人（23 个）、储君（20 个）、亡灵契约师（23 个）、联机协作（6 个）与临时降力共 73 个状态的专属透明矢量图标（`_TransparentGlyph`）、与对应能力牌完全一致的中文名（`_cn_name`）、带精确数值的中文说明（`_desc`）、正负面分类（`is_debuff_status`）及纯开关型去冗余数字规则（`_should_show_number`），并隐藏内部回收计数器 `temp_strength_loss`/`temp_dexterity_loss`；② `CombatView._show_unit_inspect()` 同步尊重 `show_number` 字段，开关型能力干净展示原名；③ 在 `game/tests/run_tests.gd` 第 23 项新增全库 467 卡 + 99 怪可见状态 100% 图标/中文名/描述覆盖自动化门禁（`StatusBadgeBar.has_registered_meta()`），永久防止再出现无解释的通用金星状态；④ 加固 `tools/e2e_web_verify.py` 手机 3x 横屏 Canvas 就绪轮询消除 CI 偶发超时 |
| 2026-12-07 | 最早 6 位英雄开场立绘（`hero_raine.jpg` / `hero_morpheus.jpg` / `hero_rinya.jpg` / `hero_cangqiong.jpg` / `hero_asura.jpg` / `hero_setsuna.jpg`）全面重绘换新：严格统一为后 6 位新英雄同款 **2:3 竖版满幅暗黑奇幻粗墨线手绘插画风格**（无白边/无灰底纸片感/无文字水印），与全 12 位涌现英雄的新流派主题 100% 视觉对齐 |
| 2026-12-07 | 战斗卡面全库通用实时动态次数/张数/条件提示引擎：① `DamageCalculator.format_card_description()` 新增 `_format_dynamic_runtime_hint()` 纯数据 ECA 推导引擎（零单卡硬编码），仅在战斗态（`state != null`）自动为全库所有依赖当前战斗动态状态的卡牌在描述底部追加醒目实时尾注（有效态亮天蓝 `#38bdf8` / 0 次或未满足态柔灰 `#94a3b8`），完整覆盖状态牌扫描（如散射炮跨手/抽/弃三堆计数与力量加伤预告）、动态段数攻击（终结技/飞镖/弹幕齐射/月面射击/螺旋钻击/辐射/亡魂牵引/猛晃/扯碎）、X 费/X 星及翻倍（旋风斩/天际钻头/星尘/倾泻/萎靡/暴风雨/多重释放/挽歌）、整手消耗/弃牌精确排除自身（恶魔之焰/重振精神/添柴/计算下注/钢铁风暴/暗影步）、牌堆扫描与条件分支（拆卸/怨恨/契约终结/超越光速/主宰/无处可逃/锻打成型/牺牲/死亡之门/华丽收场等），非战斗静态展示保持原描述干净不受影响；② `CardView._set_desc_bbcode()` 结合纯文本字数与换行段数优化自适应字号（`15→10px`），确保追加提示行在 `186×298` 卡框内零裁切；③ `run_tests.gd` 补全 20+ 张代表性动态牌的实时次数与边界回归断言 |
| 2026-12-07 | 1:1 复刻《杀戮尖塔 2》地图手绘规划画笔/橡皮擦与丝滑路线选择体验：① `TouchScrollContainer` 新增 `drag_enabled` 开关、`was_recently_dragged()` 防松手误触守卫及 `scroll_by_delta()` 外部双指滚动接口；② `RunMapView` 新增 `_MapDoodleCanvas`（置顶绘制于节点之上，支持画圈/打叉/连线、3 色笔色朱砂红/鎏金黄/天青蓝、分段精准橡皮擦、30 步撤销栈、一键清空、画笔/橡皮态下双指触屏平滑滚屏，以及 PC 端常规模式右键画笔/中键擦除快捷手势，全程禁用 `antialiased=true` 兼容移动 WebGL2）；③ 地图右侧新增悬浮矢量工具栏 `_MapToolButton`（画笔/橡皮/撤销/清空）与展开色盘、底部激活模式药丸（含一键【完成】），严格阻断触屏吞按钮事件，并按当前幕图指纹实现**同幕跨房间自动保留手绘笔记、换幕自动清空**；④ 节点点击热区外扩 +7px 并绑定悬停/按压缩放反馈与拖拽防误触校验，彻底解决滑屏看图误进房间问题；⑤ `run_tests.gd` 补全画笔/分段橡皮/撤销/清空/同幕保留/换幕清空自动化断言 |
