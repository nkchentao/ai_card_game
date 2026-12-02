# 07 - UI 表现层、三端适配与美术管线实现设计

- **文档状态**：`Phase 1.2 已定稿（同步代码升级中）`
- **对应产品文档**：[07_art_and_ui.md](../design/07_art_and_ui.md)

---

## 1. 职责边界
负责战前选牌界面、单关战斗界面、跨端全屏控制、底部半弧形扇面手牌与双模交互控制器、贝塞尔目标瞄准箭头、程序化 2D 战斗特效（斩击/火花/护盾/破盾碎裂/战意光柱/屏震）、高清矢量状态与意图图标、双层缓冲血条以及美术画廊生成。

---

## 2. 子模块划分（Phase 1.2 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `FullscreenHelper` | `game/presentation/components/fullscreen_helper.gd` | 跨平台一键全屏工具：在 HTML5 平台通过 `JavaScriptBridge` 调用浏览器 Fullscreen API（兼容 `webkitRequestFullscreen` 并尝试锁定横屏），在桌面/原生端调用 `DisplayServer.window_set_mode` |
| `CombatVFXLayer` | `game/presentation/components/combat_vfx_layer.gd` | **程序化 2D 战斗特效层**：纯矢量/粒子动画绘制弧形刀光斩击（普通/重击双斩）、命中火花飞溅、护盾展开脉冲、格挡弹反波纹、**破盾碎裂飞溅蓝盾碎片**、放血猩红脉动、撕裂/突破金红战意上升光柱 |
| `StatusBadgeBar` | `game/presentation/components/status_badge_bar.gd` | **高清矢量状态小图标栏**：挂载于英雄与怪物血条正下方，矢量绘制易伤（紫红破甲）、力量（炽金怒刃）、撕裂（猩红血契）等小图标，右下角叠加高对比描边层数数字并提供悬浮/点击中文解释 |
| `IntentBadge` | `game/presentation/components/intent_badge.gd` | **怪物头顶意图徽章**：矢量绘制攻击利剑、护盾、强化、减益图标并突出显示实时计算后的预期伤害数字 |
| `UnitStageCard` | `game/presentation/components/unit_stage_card.gd` | **战场单位舞台组件**：封装英雄与怪物的地面投影、持续呼吸待机动画、前冲攻击动画、受击后仰闪白震动、双层缓冲扣血血条、嵌入蓝盾护甲徽章、下方 `StatusBadgeBar`、上方 `IntentBadge` 与红色瞄准准星 |
| `CardView` | `game/presentation/components/card_view.gd` | 暗黑奇幻风格卡牌视图组件，支持中心缩放旋转、三态高光边框与动态伤害展示 |
| `HandArcLayout` | `game/presentation/components/hand_arc_layout.gd` | 底部半弧形扇面手牌控制器：圆弧排布、选中 `1.32×` 放大归正、邻牌避让、拖拽与点选双模出牌 |
| `TargetingArrow` | `game/presentation/components/targeting_arrow.gd` | 二次贝塞尔弧线指向箭头，随指针平滑变形、命中敌人炽红脉冲 |
| `FloatingTextLayer` | `game/presentation/components/floating_text_layer.gd` | 战场浮动飘字层（伤害、格挡、破盾、自残、力量爆发） |
| `DeckDraftView` | `game/presentation/views/deck_draft_view.gd` | 战前开放选牌界面（含顶部全屏按钮、8 卡池、实时机制画像） |
| `CombatView` | `game/presentation/views/combat_view.gd` | 单关战斗编排控制器：连接 `CombatController` 事件与 `UnitStageCard`、`CombatVFXLayer`、`HandArcLayout`、`TargetingArrow`、`FloatingTextLayer` 及全屏震动 |
| 美术素材资源 | `game/assets/art/` | `hero_wanderer.jpg`、`enemy_maw_guardian.jpg`、`bg_spire_arena.jpg` |
| 审图画廊页 | `tools/gallery.html` | 手机浏览器审图画廊 |

---

## 3. 交互机制（Phase 1.2 事件到动画/特效映射）
`CombatView._on_combat_events(events)` 保持纯被动响应 Core 层事件流，按语义触发立体视听反馈：
- `damage_dealt`：
  - 攻击方调用 `UnitStageCard.play_attack_lunge(dir)` 发起前冲挥击；
  - 受击方若 `blocked > 0 && hp_damage == 0` -> 播放 `CombatVFXLayer.play_block_deflect()` 蓝盾弹反波纹 + `格挡!` 飘字；
  - 受击方若 `blocked > 0 && target_block == 0`（特别是 `hp_damage > 0` 格挡不足破防） -> 播放 `CombatVFXLayer.play_shield_shatter()` **破盾碎裂飞溅碎片特效** + `破盾!` 飘字；
  - 若 `hp_damage > 0` -> 播放 `CombatVFXLayer.play_slash_impact(heavy)` 刀光火花 + `UnitStageCard.play_hit_shake()` 后仰白闪 + 屏幕微震 + 双层血条缓冲扣血 + 伤害大字！
- `block_gained` -> 播放 `CombatVFXLayer.play_shield_gain()` 护盾展开光环 + 护甲蓝盾徽章弹跳脉冲。
- `hp_lost`（自残放血） -> 播放 `CombatVFXLayer.play_blood_burst()` 猩红血气脉动 + 英雄受击闪红。
- `energy_changed`（放血 +2 费） -> 左下圆形能量球触发金色放大脉冲光效。
- `status_changed` / `power_activated` -> 刷新 `StatusBadgeBar` 矢量图标与层数，并在触发撕裂/力量翻倍/能力激活时播放 `CombatVFXLayer.play_power_surge()` 战意光柱！

---

## 4. 实现原则
1. **UI 零规则计算**：伤害数值、破盾事实（`blocked > 0 && target_block == 0`）、状态层数均 100% 来源于 `CombatController` 事件与 `DamageCalculator`。
2. **矢量特效零额外带宽负担**：所有斩击、火花、破盾碎片、状态与意图图标均采用 Godot 原生 `_draw()` 抗锯齿矢量 + `Tween` / 轻量帧更新绘制，既清晰锐利如高清矢量图，又不增加 HTML5 首屏下载体积。
3. **舞台单位组件化**：`UnitStageCard` 统一封装英雄和敌人表现，未来扩展多怪物（2~4 只同屏）时只需实例化多个 `UnitStageCard` 即可平滑支持。
4. **全屏调用安全容错**：`FullscreenHelper` 对 Web 浏览器差异（Chrome/Edge/Android WebView/iOS Safari）做完整异常兜底，绝不因浏览器限制导致脚本中断。

---

## 5. 可测试性与验收标准
- 云端 `game/tests/run_tests.gd` 校验：原有 9 项全过 + 新增第 10 项测试验证 `CombatVFXLayer`、`StatusBadgeBar`、`IntentBadge`、`UnitStageCard`、`FullscreenHelper` 的状态渲染与特效触发在 Godot 4.3 Headless 下 0 报错。
- HTML5 手机浏览器验收：可一键切换全屏、攻击带前冲刀光火花屏震、护甲有蓝盾展开光环、格挡不足触发蓝盾炸裂碎片与双层血条扣血、英雄与怪物下方清晰显示易伤/力量/撕裂小图标与层数数字。

---

## 6. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化 UI 表现层、三端适配与美术管线实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 视图组件路径、中文字体防方块原则与点选出牌交互实现 |
| 2026-12-02 | Phase 1.1 新增 `HandArcLayout`、`TargetingArrow`、`FloatingTextLayer` 子模块 |
| 2026-12-02 | Phase 1.2 新增 `FullscreenHelper`、`CombatVFXLayer`、`StatusBadgeBar`、`IntentBadge`、`UnitStageCard`，实现全屏、破盾碎裂、攻击打击感与高清矢量图标 UI |
