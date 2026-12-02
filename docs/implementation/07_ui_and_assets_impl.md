# 07 - UI 表现层、三端适配与美术管线实现设计

- **文档状态**：`Phase 1.5 已定稿（同步代码升级中）`
- **对应产品文档**：[07_art_and_ui.md](../design/07_art_and_ui.md)

---

## 1. 职责边界
负责战前选牌界面、单关战斗界面、跨端全屏控制、底部半弧形扇面手牌与双模交互控制器、贝塞尔目标瞄准箭头、程序化 2D 战斗特效、高清矢量状态与意图图标、无相框全身角色 Shader 呼吸演出以及美术画廊生成。

---

## 2. 子模块划分（Phase 1.3 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `character_standee.gdshader` | `game/presentation/vfx/character_standee.gdshader` | **2D 全身角色抠图与活体呼吸着色器**：在 GPU 端完成精准绿幕透明抠图 + 边缘绿溢色消除（Despill）+ 按 `UV.y` 脚稳胸动的顶点呼吸起伏与微摆 + 贴合角色剪影的 `hit_flash` 受击白闪 |
| `UnitStageCard` | `game/presentation/components/unit_stage_card.gd` | **无相框全身角色舞台组件**：移除方形立绘框，直接渲染挂载 `character_standee.gdshader` 的全身角色立绘立于柔和地面阴影上；提供锐利四角准星与脚下锁定光环、攻击前冲、受击震动白闪、双层缓冲血条、嵌入蓝盾护甲徽章、下方 `StatusBadgeBar` 与怪物头顶 `IntentBadge` |
| `FullscreenHelper` | `game/presentation/components/fullscreen_helper.gd` | 跨平台一键全屏工具（HTML5 Fullscreen API + 横屏辅助 / 原生窗口全屏） |
| `CombatVFXLayer` | `game/presentation/components/combat_vfx_layer.gd` | 程序化 2D 战斗特效层（斩击刀光、火花、护盾展开、格挡弹反、破盾碎裂飞溅碎片、放血脉动、战意光柱） |
| `StatusBadgeBar` | `game/presentation/components/status_badge_bar.gd` | 血条下方高清矢量状态小图标栏（易伤/力量/撕裂 + 层数数字 + 点击解释） |
| `IntentBadge` | `game/presentation/components/intent_badge.gd` | 怪物头顶明牌意图矢量图标徽章（剑/盾/强化/易伤 + 实时伤害数字） |
| `CardView` | `game/presentation/components/card_view.gd` | 《杀戮尖塔 2》风格手绘卡牌视图：突出左上角多边形费用徽章、弧顶标题栏、大幅彩色卡面插画（`art_path`）、压边类型胶囊（攻击/技能/能力）、下半部文案区与选中态右侧关键词说明卡 |
| `CardFlightLayer` | `game/presentation/components/card_flight_layer.gd` | **卡牌全轨迹飞行演出层**：以独立非阻塞替身卡牌与卡背渲染出牌飞弃牌堆、消耗焚烧飞消耗堆、能力牌飞向英雄吸收、回合结束成串弃牌、洗牌卡背从弃牌堆飞回抽牌堆 |
| `HandArcLayout` | `game/presentation/components/hand_arc_layout.gd` | 底部半弧形扇面手牌与双模出牌控制器：支持按 `uid` 复用已有手牌平滑移位、新抽牌从抽牌堆坐标错峰飞入手牌、并提供出手前精确屏幕坐标快照接口 `snapshot_hand_transforms()` |
| `TargetingArrow` | `game/presentation/components/targeting_arrow.gd` | 二次贝塞尔弧线指向箭头 |
| `FloatingTextLayer` | `game/presentation/components/floating_text_layer.gd` | 战场浮动飘字层 |
| `DeckDraftView` | `game/presentation/views/deck_draft_view.gd` | 战前开放选牌界面 |
| `CombatView` | `game/presentation/views/combat_view.gd` | 单关战斗主界面与事件驱动演出编排 |
| 美术素材资源 | `game/assets/art/` | `hero_wanderer_body.jpg`、`enemy_maw_guardian_body.jpg`、`hero_wanderer.jpg`、`enemy_maw_guardian.jpg`、`bg_spire_arena.jpg` |
| 审图画廊页 | `tools/gallery.html` | 手机浏览器审图画廊 |

---

## 3. 实现原则
1. **UI 零规则计算**：战斗表现层严格被动订阅 `CombatController` 事件。
2. **角色站立感原则**：战场中主角与怪物严禁包裹在方形边框卡片中；统一采用透明去底全身立绘 + 脚底投影 + 脚稳胸动顶点呼吸 Shader。
3. **Shader WebGL2 兼容原则**：`character_standee.gdshader` 严格遵循 Godot 4.3 `canvas_item` + Compatibility（GLES3 / WebGL2）标准语法，不依赖桌面专属特性，确保 Android / iOS / Windows / HTML5 浏览器一致渲染。
4. **轮廓级反馈**：受击闪烁通过 Shader 的 `hit_flash` uniform 作用于角色非透明像素，瞄准反馈通过四角括号与地面光环呈现，彻底消除矩形相框违和感。

---

## 4. 可测试性与验收标准
- 云端 `game/tests/run_tests.gd` 校验：`character_standee.gdshader` 加载编译无报错，全身立绘资源 `hero_wanderer_body.jpg`、`enemy_maw_guardian_body.jpg` 均存在，`UnitStageCard` 无相框舞台实例化与受击白闪调用零报错。
- HTML5 手机浏览器验收：主角与铁颚守卫作为完整去背景人物/巨兽站在尖塔地板阴影上持续自然呼吸，无任何方形外框或绿边残留。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | Phase 1 ~ 1.2 实现设计定稿与同步 |
| 2026-12-02 | Phase 1.3 新增 `character_standee.gdshader`，将 `UnitStageCard` 重构为无相框透明全身角色舞台与四角准星瞄准 |
| 2026-12-02 | Phase 1.4 新增 `CardFlightLayer` 子模块、升级 `HandArcLayout` 错峰抽牌飞入与精确坐标交接、新增 `CombatVFXLayer.play_exhaust_burn()` 焚烧灰烬特效 |
| 2026-12-02 | Phase 1.5 全面转向《杀戮尖塔 2》明亮手绘视觉：接入 8 张专属卡面插画、重做插画卡框与关键词说明气泡、升级无框悬浮意图、紧凑血条状态图标与六边形回合按钮 |
| 2026-12-02 | Phase 1.5.1 修复关键词说明气泡异常纵向拉伸问题，并约束气泡仅在静止选中阅读态显示、拖拽与出牌过程自动隐藏 |
