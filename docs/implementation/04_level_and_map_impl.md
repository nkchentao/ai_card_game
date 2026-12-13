# 04 - 关卡、地图与节点流转实现设计

- **文档状态**：`Phase 5.6 已定稿（1:1 《杀戮尖塔》纵向 15 层 + Boss × 7 轨 6 路径无交叉广域纯图标爬塔地图）`
- **对应产品文档**：[04_level_and_map.md](../design/04_level_and_map.md)

---

## 1. 职责边界
负责顶层三阶段场景流转（战前选牌 `DeckDraftView` → 横屏单线爬塔地图 `RunMapView` → 战斗与《杀戮尖塔》两段式战利品/选牌 `CombatView` → 返回地图推进下一关），以及战斗内只读查看单线进度的能力。

---

## 2. 子模块划分（Phase 3.2 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `Main`（三阶段流程主控） | `game/presentation/main.gd` & `game/presentation/main.tscn` | 初始化 `CardDatabase` 与 `EnemyDatabase`，集中管理 `DRAFT` / `MAP` / `COMBAT` 三阶段切换、持久化玩家卡组（含战后奖励成长）、已通关关卡数与当前挑战节点 |
| `RunMapView`（横屏单线地图） | `game/presentation/views/run_map_view.gd` | 纯数据读取 `EnemyDatabase.get_encounters()`，从左到右单线排布 5 关节点（普通→精英→精英→精英→Boss），绘制已走亮金实线与未走虚线星轨，区分「已击败 / 当前金黄呼吸高亮 / 待解锁」，支持点击节点迎战、随时全屏无框查看当前卡组及战斗中只读查看模式 |

---

## 3. 交互机制
- `DeckDraftView.start_battle_requested` → `Main` 保存初始卡组与难度并切入 `RunMapView`（第 1 关海洋混混呼吸高亮）。
- `RunMapView.enter_stage_requested(stage_idx)` → `Main` 隐藏地图并启动 `CombatView.start_encounter(...)`。
- `CombatView.open_map_requested` → `Main` 以只读覆盖模式打开 `RunMapView`，点【返回战斗】立刻恢复战局。
- 战斗胜利 → `CombatView` 进入《杀戮尖塔》两段式战后界面：
  1. **战利品页（`LOOT`）**：展示本场卡牌奖励条目（触发「狩猎」斩杀则额外生成独立卡牌奖励条）与右下角【前进（进入地图）→】按钮；
  2. **选牌页（`PICK_CARD`）**：点击战利品条目展开全屏无大框 5 张大高卡；单击选中高亮预览，再次点击或点下方【收入卡组】触发 `reward_card_chosen`（仅加牌不跳关）并返回战利品页，也可点【跳过卡牌】返回战利品页；
  3. 玩家点击【前进（进入地图）→】触发 `proceed_to_map_requested` → `Main` 推进 `_cleared_stage_count` 与 `_current_stage_index` 并切回 `RunMapView` 展示亮金进阶路径。

---

## 4. 实现原则
1. **集中路由**：子界面严禁自行切换顶层场景树，全部通过信号通知 `Main` 路由。
2. **数据只向下传递**：`CardDatabase` 与 `EnemyDatabase` 由 `Main` 统一初始化并注入给子界面与核心控制器。
3. **纯数据关卡列表**：`RunMapView` 严格读取 `EnemyDatabase.get_encounters()` 动态生成节点与立绘，零关卡硬编码。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化关卡、地图与节点流转实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 `Main` 顶层双阶段路由实现与信号契约 |
| 2026-12-03 | Phase 3.2 升级为三阶段路由：新增 `RunMapView` 横屏单线 5 关爬塔地图（含只读战斗看图与无框卡组总览），并将 `CombatView` 战后奖励重塑为《杀戮尖塔》两段式（战利品条目页 ↔ 5 选 1 选牌页 → 主动点击【前进】进入地图推进下一关） |
| 2026-12-03 | Phase 3.2.1 实装跨关血量持久化继承：`Main` 维护 `_run_hp`/`_run_max_hp`（及本关起始 `_stage_start_hp` 供重打恢复），每关打完不自动回满血，原样继承至 `RunMapView` 顶部血量条与下一关 `CombatController.start_combat()` |
| 2026-12-03 | Phase 3.3 扩展完整单线 8 节点征程地图（普通战→精英战→营火休息处→精英战→地精神秘商店→精英战→决战休息处→终极 BOSS）：新增纯逻辑 `RunMapService`（节点编排、开局 99G、战后金币掉落与商店货架生成）、`RestSiteView`（休息恢复 30% 最大生命或铁砧锻造原版/升级版对比永久升级）、`ShopView`（6 张含 7 折特惠卡 + 75G 起删牌提纯 + 45G 疗伤秘药）；`RunMapView` 支持横向流畅拖拽浏览与自动居中高亮节点，`Main` 统一管理全节点流转与金币/血量持久化 |
| 2026-12-03 | Phase 4.0 升级为**三幕四版分支 DAG 爬塔地图与成长体系**：`RunMapService.generate_act_graph()` 为四版地图（第 1 幕密林废墟 `overgrowth` / 暗港水湾 `underdocks` 双版起点可一键切换 → 第 2 幕虫巢蜂窝 `hive` → 第 3 幕荣耀之殿 `glory`）生成 8 列 × 多轨有向无环图（Col 0 弱怪发育 → Col 1~5 普通/精英/商店/营火/奇遇宝箱分支 → Col 6 必经营火 → Col 7 守关大 Boss）；`RunMapView` 用三次贝塞尔曲线绘制网状路径并内置奇遇宝箱、精英历练三选一（+1力/+1敏/+8最大生命）与过幕 Boss 祝福三选一（75%已损生命休整 + 尖塔核能能量+1 / 战神印记力敏+2 / 秘法典籍抽牌+1&最大生命+15）；`Main` 与 `CombatController` 完整透传 `_run_bonuses` 确保三幕成长曲线闭环 |
| 2026-12-03 | Phase 4.1 全面去自创、1:1 复刻《杀戮尖塔》经典交互：1) 地图移除所有问号事件与奇遇宝箱节点，仅保留战斗/精英/商店/休息处/守关 BOSS；2) 删除精英战后「精英讨伐成功」弹窗，打败精英直接回地图选下一关；3) 战后奖励两屏 1:1 对齐《杀戮尖塔》（保留顶栏可见、战利品点即消失、右下角【前进 →】、选牌页单击即收走 + 正下方居中唯一红底【跳过】）；4) `RestSiteView` 与 `ShopView` 全面重构为《杀戮尖塔》原版 UI 与两步确认流程（营火「你想要做什么？」+ 锻造左下取消/右下确认；地毯货架直接点击购牌 + 删牌服务两步确认 + 左下角【← 离开】，移除自创疗伤按钮） |
| 2026-12-03 | Phase 5.0.2 彻底清理 `RunMapService.get_elite_growth_options()` 残留死代码与地图「精英历练」文案（统一改为「精英战斗」），并在 `tools/postprocess_web.py` 修复 Service Worker 切换新版时的 `controllerchange` 自动热刷新与旧 `pck` 缓存清理，根治手机浏览器停留在旧版缓存的问题 |
| 2026-12-04 | Phase 5.6 全面升级为 1:1 《杀戮尖塔》经典**纵向从下往上爬 15 层 + 顶端大 Boss（共 16 层）× 7 轨广域无交叉地图**：`RunMapService.generate_act_graph()` 生成 6 条独立无交叉爬升路径（底层 3~5 个起点、第 9 层必出宝箱、第 15 层全员营火、第 16 层守关 BOSS，严禁连续同特殊房）；`RunMapView` 改为纯纵向滚动（支持触屏上下滑动与自动定位当前楼层）+ 极简手绘纯图标（普通怪骷髅/精英双角恶魔/Boss王冠/火堆/商店/宝箱） |
| 2026-12-07 | 地图全路径平衡性引擎上线（兼顾最多四连战张力与杜绝极端难易分化）：`RunMapService` 新增常量 `MAX_COMBAT_STREAK_WITHOUT_REST = 4`、逐层路径状态前瞻引导 + `analyze_act_graph_balance()` O(V+E) 拓扑动态规划分析器 + `_rebalance_act_graph_paths()` 带事务回滚定向修复器，全图 100% 满足 5 条硬不变量：① 任意合法路线允许最多四连战、严禁五连战及以上无火堆（`max_combat_streak_without_rest <= 4`）；② 严禁连续精英/火堆/商店；③ 任意路线精英数严格收敛在 `1~3`（杜绝 0 精英躺赢与 >=4 精英地狱）；④ 任意路线总火堆数（含第 15 层）严格收敛在 `3~5`；⑤ 任意路线商店数收敛在 `1~3` 且总战斗场次差距收敛至 `<= 3`；`run_tests.gd` 新增 4 幕 × 25 种子 = 100 张完整 DAG 图全路径暴力硬校验 |
| 2026-12-13 | Phase 18.1 营火休息处邪教徒【献祭】全链路闭环：`RestSiteView` 检测牌组含 `cultist` 卡池或 `blood_stained` 卡牌（且 `_max_hp > 10`）时动态展示第四营火行动【献祭】（`_RestIconCanvas("sacrifice")` 纯矢量猩红祭坛血滴图标），两步选牌确认移除 1 张卡牌、扣除 5 点最大生命，记录 `_pending_max_hp_delta = -5` 与 `_pending_ritual_gain = 1` 并向牌组加入 `feather_gold+`；`Main._on_rest_completed` 同步更新 `_run_max_hp`、夹紧 `_run_hp`、累加 `_run_bonuses["start_ritual"]` 并支持【重开上房】100% 无损快照回滚 |
