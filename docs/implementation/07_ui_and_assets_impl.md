# 07 - UI 表现层、三端适配与美术管线实现设计

- **文档状态**：`Phase 1 已定稿（待代码同步）`
- **对应产品文档**：[07_art_and_ui.md](../design/07_art_and_ui.md)

---

## 1. 职责边界
负责 Phase 1 的战前选牌界面、单关战斗界面、卡牌可视化组件、角色立绘与 2D 动效反馈（受击抖动/闪白、攻击前冲、飘字提示）、移动端防误触交互以及 GitHub Pages 美术画廊页面生成。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `CardView` | `game/presentation/components/card_view.gd` | 纯代码/场景复用的暗黑奇幻风格卡牌卡片组件，展示费用徽章、类型色条、标签、消耗标识与实时伤害描述，支持选中高亮抬起状态 |
| `DeckDraftView` | `game/presentation/views/deck_draft_view.gd` | 战前开放选牌界面：展示 8 张首批卡牌目录、当前卡组列表、实时机制标签条与动态演化称号、一键推荐套牌与开战按钮 |
| `CombatView` | `game/presentation/views/combat_view.gd` | 单关战斗界面：渲染战场背景、无名旅者与铁颚守卫立绘及受击/攻击 Tween 动效、血条护甲状态栏、敌人明牌意图、手牌点选出牌区、燃烧契约选牌遮罩、牌堆查看弹窗、战斗日志飘字与胜负结算弹窗 |
| 美术素材资源 | `game/assets/art/` | `hero_wanderer.jpg`、`enemy_maw_guardian.jpg`、`bg_spire_arena.jpg` |
| 审图画廊页 | `tools/gallery.html`（部署到 GitHub Pages） | 手机浏览器可直接查看并逐张放大的美术样板画廊 |

---

## 3. 交互机制
- `CombatView` 仅向 `CombatController` 发起 `play_card`、`submit_hand_selection`、`end_player_turn` 指令，并监听 `events_emitted` 刷新 UI 与播放飘字/抖动动效。
- 手机触屏点选出牌流：第 1 次点击手牌 -> 选中并抬高显示“确认打出”提示；第 2 次点击该手牌或点击“打出所选”按钮 -> 触发 `play_card`。

---

## 4. 实现原则
1. **UI 零规则计算**：卡牌文案中的伤害数值、是否可打出状态全部查询 `CombatController` 与 `DamageCalculator`。
2. **中文字体跨端可靠显示**：在项目资源或 Web 导出配置中确保中文清晰可读（打包轻量开源中文字体或可靠系统/Web 字体回退，杜绝 HTML5 下中文乱码方块！）。
3. **代码化布局防场景文件损坏**：核心 UI 组件在脚本中以清晰的节点构建 + 主题样式配置组装，便于 Git diff 审查、零断裂引用且易于在云端 Headless 中验证加载。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化 UI 表现层、三端适配与美术管线实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 视图组件路径、中文字体防方块原则与点选出牌交互实现 |
