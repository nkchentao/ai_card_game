# 07 - UI 表现层、三端适配与美术管线实现设计

- **文档状态**：`Phase 1.1 已定稿（同步代码升级中）`
- **对应产品文档**：[07_art_and_ui.md](../design/07_art_and_ui.md)

---

## 1. 职责边界
负责战前选牌界面、单关战斗界面、底部半弧形扇面手牌与双模交互控制器、贝塞尔目标瞄准箭头、战场浮动飘字与 2D 动效反馈、三端屏幕适配以及美术画廊生成。

---

## 2. 子模块划分（Phase 1.1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `CardView` | `game/presentation/components/card_view.gd` | 暗黑奇幻风格卡牌视图组件，支持 `pivot_offset` 中心缩放旋转、三态边框高光（普通 / 选中 / 瞄准释放就绪 / 能量不足），并转发按下/拖动/抬起与点击事件 |
| `HandArcLayout` | `game/presentation/components/hand_arc_layout.gd` | **底部半弧形扇面手牌控制器**：负责 1~10 张手牌的圆弧坐标与倾角计算、选中牌 `1.32×` 平滑放大归正、邻牌自动避让位移、拖拽状态机（区分单击选中与拖拽出牌）、非指向牌拖过释放线判定与指向牌悬停瞄准切换 |
| `TargetingArrow` | `game/presentation/components/targeting_arrow.gd` | **二次贝塞尔弧线指向箭头**：在拖拽单体指向牌时从悬停卡牌顶中绘制到手指/鼠标的动态弧线箭节与旋转箭头尖端，支持“未命中（暖金）/ 命中目标（炽红脉冲）”双状态视觉 |
| `FloatingTextLayer` | `game/presentation/components/floating_text_layer.gd` | **战场浮动飘字层**：响应战斗事件在英雄/敌人上方生成彩色大号上浮飘字（伤害、格挡、自残失血、撕裂+力量、能力激活），替代常驻中间日志框 |
| `DeckDraftView` | `game/presentation/views/deck_draft_view.gd` | 战前开放选牌界面：展示 8 张首批卡牌目录、当前卡组列表、实时机制标签条与动态演化称号、一键推荐套牌与开战按钮 |
| `CombatView` | `game/presentation/views/combat_view.gd` | 单关战斗主界面：编排通透尖塔战场、英雄/怪物立绘与红色四角瞄准准星、明牌意图、四角能量/牌堆/结束回合按钮、接入 `HandArcLayout` / `TargetingArrow` / `FloatingTextLayer`、燃烧契约选牌遮罩、折叠式战报弹窗与胜负结算弹窗 |
| 美术素材资源 | `game/assets/art/` | `hero_wanderer.jpg`、`enemy_maw_guardian.jpg`、`bg_spire_arena.jpg` |
| 审图画廊页 | `tools/gallery.html` | 手机浏览器可直接查看并逐张放大的美术样板画廊 |

---

## 3. 交互机制（Phase 1.1 双模出牌与瞄准状态流）
1. **`HandArcLayout` 对外信号协议**：
   - `card_selected(card_uid: int)` —— 玩家轻点选中某张牌（进入放大检视态；若为攻击牌，通知 `CombatView` 点亮敌人可点选提示）
   - `selection_cleared()` —— 取消选中，恢复弧形手牌
   - `card_play_requested(card_uid: int, target_enemy_index: int)` —— 玩家通过拖拽释放或点选确认完成出牌，由 `CombatView` 转交 `CombatController.play_card()`
   - `targeting_started(card_uid: int, origin_global: Vector2)` / `targeting_moved(pointer_global: Vector2)` / `targeting_ended()` —— 驱动 `TargetingArrow` 实时绘制与 `CombatView` 敌人准星命中检测
   - `play_zone_highlight_changed(active: bool, card_name: String)` —— 驱动非指向牌拖入释放区时的中央“松手打出”光环提示
2. **输入冲突与防误触机制**：
   - 以 `DRAG_THRESHOLD = 18.0 px` 区分“轻点选中放大”与“按住拖拽出牌”，完美兼容手机触控（`emulate_mouse_from_touch = true`）与 PC 鼠标；
   - 指向牌开始拖拽时，卡牌平滑移动至底部中央上方固定预览位，避免手指遮挡卡面数值与文字；
   - 任意时间点击战场空白区（未处于确认打出状态）或拖回底部松手均可零成本取消。

---

## 4. 实现原则
1. **UI 零规则计算**：卡牌文案中的伤害数值、是否可打出状态全部查询 `CombatController` 与 `DamageCalculator`。
2. **手牌几何与战斗逻辑解耦**：`HandArcLayout` 与 `TargetingArrow` 为纯表现交互组件，不持有 `CombatController`，仅通过注入的纯数据字典与回调/信号通信，便于后续支持多敌人目标与千卡扩展。
3. **中文字体跨端可靠显示**：CI 构建期自动拉取 `NotoSansSC` 开源字体并打包进 HTML5 `.pck`，杜绝方块乱码。
4. **纯逻辑与布局公式可无头单测**：`HandArcLayout.compute_card_transforms()` 提供纯数学静态/实例计算方法，可在云端 Godot Headless 测试中直接断言弧形排布与选中归正逻辑。

---

## 5. 可测试性与验收标准
- 云端 `game/tests/run_tests.gd` 新增验证：`HandArcLayout` 弧形布局计算（居中对称、左右倾角镜像、选中牌缩放放大且倾角归零、邻牌向两侧让位）与 `TargetingArrow` / `FloatingTextLayer` / `CombatView` 实例化无报错。
- HTML5 手机浏览器实测：底部呈半弧形手牌、点击放大清晰可读、拖拽攻击牌拉出红金贝塞尔箭头指向敌人亮红准星松手打出、拖拽技能/能力牌到战场松手打出、拖回底部取消回弹。

---

## 6. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化 UI 表现层、三端适配与美术管线实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 视图组件路径、中文字体防方块原则与点选出牌交互实现 |
| 2026-12-02 | Phase 1.1 新增 `HandArcLayout`、`TargetingArrow`、`FloatingTextLayer` 子模块，对齐《杀戮尖塔》手机版半弧形手牌与拖拽/点选双模出牌交互 |
