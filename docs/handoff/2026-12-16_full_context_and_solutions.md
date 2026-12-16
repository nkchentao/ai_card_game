# 会话全量上下文、用户要求台账与最终解决方案交接存档（2026-12-16）

> **文档用途**：在执行 `/clear` 清理对话上下文前，将本阶段所有用户明确提出的需求、工程红线、最终落地的技术方案、已完成的提交记录，以及**当前正在进行中的“五角色全融合 A10 胜率 ≥ 60% 冲刺”任务状态与接续指令**完整持久化至 GitHub 仓库，确保新会话一读即可 100% 无缝衔接。

---

## 一、项目基础信息与交付环境

| 项目项 | 内容 |
| :--- | :--- |
| 引擎与技术栈 | Godot 4.3 (GDScript + GL Compatibility)，跨平台 Android / iOS / Windows / HTML5 |
| 本地工作区 | `/data/data/com.termux/files/home/ai_card_game`（Android Termux，本地无 `godot` / `python3` / `jq`） |
| GitHub 仓库与分支 | `https://github.com/nkchentao/ai_card_game.git`（`main` 分支） |
| 网页在线试玩地址 | `https://nkchentao.github.io/ai_card_game/` |
| Android APK 永久最新直链 | `https://github.com/nkchentao/ai_card_game/releases/latest/download/ai_card_game.apk`（Release Tag：`latest-apk`） |
| 云端验证体系 | GitHub Actions：51 项 Godot 自动化测试 + Chromium Web E2E + HTML5 部署（`ci_web.yml`）、Android APK 打包与 Release 发布（`build_apk.yml`）、手动触发云端 A10 30 局三幕真实胜率压测（`eval_a10_winrate.yml`） |
| 当前代码最新 HEAD | `d185753`（Web CI `49803001656` ✅、APK Release `49803001615` ✅、`latest-apk` 已覆盖至 `d185753`） |

---

## 二、用户硬性要求与全局工程红线（新会话必须 100% 遵守）

1. **全程简体中文**：沟通、思考总结、文档、代码注释与 Git 提交信息一律使用简体中文。
2. **卡牌数值总表默认冻结**：权威数值表由用户在 Google Sheets 维护（镜像 `docs/data_tables/cards_master.csv`），**严禁擅自改写** `docs/data_tables/cards_master.csv` 与 `game/data/cards_starter.json`，仅当用户明确发出同步/更新指令时才可执行。
3. **发牌探索逻辑绝对不变**：商店和卡牌奖励的三层聚类发牌探索逻辑**严禁改动**（严禁修改 `game/core/discovery/card_reward_service.gd`、`game/core/map/run_map_service.gd` 的既有发牌探索策略）。
4. **牌组形态不限，以高胜率为唯一目标**：五角色全融合混推下，“牌组四不像无所谓，只要能赢就行”；只允许持续优化自动战斗（`CombatAISolver`）与自动选牌/运营决策（`DeckDraftAdvisor`）。
5. **每次代码改动必须同步更新 Android APK**：发版必须核实 `build_apk.yml` 成功且 `gh release view latest-apk` 标题已覆盖至最新 commit SHA。
6. **达标上线后再集中汇报**：在五角色全融合 A10 胜率拉到 **≥ 60.0%（≥ 18/30 胜）** 并且 Web + 最新 APK 全部绿灯同步前，持续自主迭代优化，避免中途频繁汇报打扰用户。
7. **WebGL2 与实事求是铁律**：
   - 所有 Godot `_draw()` 绘图调用严禁传 `antialiased=true`（防止 Android/WebGL2 兼容渲染器黑屏或崩帧）；
   - 严禁篡改官方单元测试断言造假过测；
   - 严格保持 `docs/design/`、`docs/implementation/` 与 `docs/README.md` 双轨文档与代码同步；
   - GitHub Actions 报错邮件通知按用户要求保持静默，避免频繁推送无意义报错邮件。

---

## 三、本轮长对话完整用户需求台账 × 最终解决方案

### 3.1 玩法评估模型、卡牌收益公式与标准模式二原创角色
- **用户提出的要求**：
  1. 以高阶推理能力（Carbon/Pro 思路）重新构思卡牌牌组可玩性评估模型，并参考《杀戮尖塔》1/2 及知名 Mod 以及万智牌/炉石的设计哲学；
  2. 给出从**抽牌、费用、攻击、防御**角度快速判断单张牌抓取增益的简洁公式，并阐明标定系数 `P`（`P=48`）的计算与全牌组平衡区间；
  3. 清空早期质量不佳的模式二卡牌，最终聚焦全力设计 **1 个最好玩、最有希望成功的精品原创角色** 放入标准模式二，总牌数控制在 **70 张以内**，由多套互补机制混搭而非单一固化流派；
  4. 卡牌描述中出现的关键字（如“出窍”“剑匣”等）必须自动飘黄，并在选中/悬停时弹出清晰易懂的独立小卡片解释。
- **最终落地解决方案**：
  - **评估模型**：构建五维真人体感可玩性评估器 v4.0 与 T1–T7 七道防作弊验真门禁（提交 `8b6ff9f` ~ `57cba31`），并在 `docs/` 落盘完整设计文档。
  - **标准模式二新角色【剑匣剑尊·藏锋】**（提交 `ca68c85`、`9c0d6ad`、`fe4924f`）：
    - 共 62 张专属卡牌 + 专属初始宝物【青铜剑穗】，融合四套可自由混搭联动的核心机制：**断剑残片（双数重铸）**、**战场青铜剑匣（飞剑蓄势与触发）**、**出窍（灵体状态爆发）**、**剑痕（易伤/崩裂联动）**。
  - **关键字飘黄与解释卡片**（提交 `df33d39`）：全量卡牌正文自动识别并高亮飘黄关键字，悬停/选中时自动弹出堆叠式独立关键字解释小卡片。

### 3.2 标准模式一全角色复刻（STS2 原版 + 愚者 + 6 热门 Mod）、双入口与历史 Bug 根治
- **用户提出的要求**：
  1. 修复【地狱狂徒】（抽牌自动打出“打击”牌导致抽空/异常）、储君【汇流】（保留效果未生效）、【杠铃】（休息处举重加力量未生效）并全面 Review 所有宝物是否真正生效；
  2. 原汁原味复刻 STS2 原版 5 职业 + **愚者** + 6 大热门 Mod 角色（**邪教徒、工程师、赌徒、符文铁匠、地壳行者、先知**），去掉“不超过储君复杂度”的限制，优先完整复刻；
  3. 补齐各角色专属产品级 UI/机制配合：**邪教徒血染**（费用下方滴血标志，可耗血打出）与**营火献祭**、**愚者实体羽箭与旋律谱架**、**赌徒卡牌四花色与赌金**等；
  4. 在标准模式一跑全卡胜率与协同相关性，聚类总结出 12 位涌现角色，并提供**双按钮入口**：一个进入【聚类角色】，一个进入【原有角色】。
- **最终落地解决方案**：
  - 全 12 职业（原版 5 + 愚者 + 6 Mod）共 796 张卡牌实装并完成 76.8 万场真战协同矩阵重算与 K=12 涌现角色聚类（提交 `16e5b61`、`0a1ca32`、`ae79b03`、`3a6a7f5`）；
  - 专属产品级 UI 标识、赌徒四花色彩金、愚者实体羽箭谱架、邪教徒滴血血染与营火献祭实装（提交 `7010636`、`1d8a796`、`f344967`）；
  - 标准模式一新增【聚类角色 / 原有角色】双按钮入口（提交 `24b9924`）。

### 3.3 局域网联机合作模式修复
- **用户提出的要求**：Android APK 中可以创建房间，但无法编辑输入 IP 与端口加入房间。
- **最终落地解决方案**：升级高对比双栏联机大厅，内置**全触屏大按钮 IP:端口数字小键盘**、剪贴板智能粘贴以及**局域网 UDP 房间自动发现一键直连**，完整支持 2~4 人联机规则。

### 3.4 Steam 商业级美术界面重构与打击感管线
- **用户提出的要求**：
  1. 彻底杜绝廉价程序员占位感与过暗/卡通小人比例，对标《杀戮尖塔 2》Steam 上架级**手绘奇幻质感、鲜亮明快色调、清晰剪影与信息层级**；
  2. 采用**单张高完成度静态立绘 + 全角色通用程序化动作与打击感**（细腻呼吸缩放、脚底接触阴影、前冲 65px 命中回弹、受击闪白 `.gdshader`、顿帧、Camera2D 微震、厚描边弹性伤害跳字）；
  3. 建立通用 `VFXPlayer` 序列帧特效播放器与 `res://assets/` 六大标准目录按 ID 自动匹配绑定管线（缺图平滑回退零报错）。
- **最终落地解决方案**（提交 `256bb2c`、`4e55d15`、`cc2f1de`、`04b8ecf`）：
  - 全面落地鲜亮明快手绘战斗舞台背景、远近景深氛围光效、商业级卡牌多层描边容器与扇形悬停放大动画、重构纤细血条/护甲徽章/意图图标/结束回合按钮；
  - 实装全角色通用战斗表现控制器（呼吸、前冲回弹、受击闪白 shader、顿帧兜底恢复、主相机微震、厚描边跳字）与 `VFXPlayer` 及六大资产自动绑定规范；
  - 注：此前探索的 Blender 三渲二流程已保留独立预览页 `tools/gallery_3d.html` 及工作流 `render_3d_sprites.yml`，未干扰主游戏 2D 手绘管线。

### 3.5 AI 自动战斗托管、全链路决策提示与核心体验打磨
- **用户提出的要求**：
  1. 战斗顶栏右上角增加【AI 托管】开关，一键托管整场战斗；优化托管控血，避免不必要的大量掉血；
  2. 补齐 STS2 **药水系统**、**全三幕先古之民赐福**与**神秘事件（问号房）节点**，把战斗密度拉齐至原版平均水平，并修复问号房结算后无法选下一节点的卡死 Bug；
  3. 在卡牌奖励、商店、神秘事件、休息处（休息/锻造）给出 AI 决策提示，且**严格执行“AI 真正会拿/会做才打标，不会拿的绝不打标”**；
  4. 在地图界面用醒目颜色画笔全程标注 AI 推荐路线直达 Boss；
  5. **神秘事件交互修复**：移除/变化/升级/复制卡牌时必须让玩家手动选择目标卡牌；哪怕是随机选中/变化，也必须向玩家清晰展示具体是哪张牌发生了什么变化；
  6. **商店 UI 修复**：商店内 AI 推荐建议清晰内嵌、绝不裁切，并提示实时行动顺序；
  7. **拾起即生效类宝物可视化**：磨刀石、战纹、先古之民宝物（及空鸟笼、潘多拉魔盒、呼唤铃、炼金箱等 50+ 件拾起即改牌/赠宝/赠药宝物）触发后，必须弹窗实体对照展示具体升级/变化/新增了哪些卡牌、宝物或药水。
- **最终落地解决方案**：
  - STS2 34 瓶药水 + 全三幕先古之民赐福 + Lv.5 对齐进阶 10（A10：敌血 115% / 敌攻 115%）+ 神秘事件地图对齐（`a853ee6`、`e3c7389`、`59e9aa3`）；
  - AI 严格唯一打标体系（`3b46bcb`）、托管控血强化 AI-v21（`3fb4e7e`）、DAG 动态规划电光青荧光推荐路线（`1ff4072`）；
  - 神秘事件全手选（带 AI 唯一红标）与变化对照屏 + 商店内嵌 AI 标签与顶栏行动指引（`408e087`）；
  - 全场景顶层实体对照展示弹窗 [effect_result_overlay.gd](file:///data/data/com.termux/files/home/ai_card_game/game/presentation/components/effect_result_overlay.gd)（带暗金展台主面板、`z_index = 320`）+ [relic_effect_engine.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/combat/relic_effect_engine.gd) 精准记账 `run_state["pickup_detail"]`，完整贯通先古之民、战后战利品、商店、宝箱、神秘事件 5 大入口，并修复宝箱按钮回归与 E2E 校验（`34e0d57`、`b891208`、`d2a3b84`）。

---

## 四、当前最高优先级进行中任务：五角色全融合 A10 胜率冲刺 ≥ 60.0%

### 4.1 明确需求定义
- **全角色范围**：严格限定为《杀戮尖塔 2》五大初始角色——**铁甲战士（`ironclad`）、静默猎手（`silent`）、故障机器人（`defect`）、储君（`regent`）、亡灵契约师（`necrobinder`）**（不含 7 个 Mod 角色）。
- **机制范围**：标准模式一选角开局后，商店与卡牌奖励统一按既有三层聚类探索逻辑从五大角色全融合牌池出牌；**严禁改动发牌逻辑**。
- **目标指标**：在最高难度 **Lv.5（进阶 10 · A10：敌血 115% · 敌攻 115%）** 三幕真实平均路线压测（30 局，5 角色各 6 局）中，将 AI 自动选牌 + AI 自动战斗的真实通关率从全融合初期的 `43.3%` 拉回并稳定至 **≥ 60.0%（≥ 18/30 胜）**（此前单职业模式历史最高基线为 `60.0% = 18/30`）。
- **交付口径**：**达标（≥ 60.0%）且 Web + 最新 Android APK 全部同步上线绿灯后，再向用户正式汇报**。

### 4.2 已完成的迭代轨迹与核心数据

| 阶段 / Commit | 压测 Run ID | 总胜率（30 局） | Act 1 通关率 | Act 2 通关率 | 分角色战绩（每角色 6 局） | 核心改造与关键结论 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 单职业历史基线（AI-v20） | — | **60.0% (18/30)** | — | — | 单职业各自卡池 | 作为五角色全融合混推的目标标杆 |
| 五角色融合首发（`05b87a0`） | `49788832198`（494 场） | **43.3% (13/30)** | 73.3% (22/30) | 60.0% (18/30) | 储君 5/6、铁甲 4/6、亡灵 3/6、静默 1/6、故障 0/6 | `card_synergy_service.gd` 新增 `STS2_FIVE_POOLS` 与 `get_standard_mode1_pools()`；`main.gd` 与 `eval_a10_winrate.gd` 全面启用五角色混池；`deck_draft_advisor.gd` 解除 `score_relic` 单职业绑死；`combat_ai_solver.gd` 补齐跨职业出牌先手序与势能 |
| AI-v22（`a7b3e22`） | `49798419632`（541 场） | **43.3% (13/30)** | **86.7% (26/30)** | **73.3% (22/30)** | 故障 `0/6→3/6 (50%)`、静默 `1/6→2/6 (33%)` | 解放 Boss 进攻权重与瀑布巨兽抢杀、`SIM_TOP_K = 5` 全候选进反事实 Boss 考场、加强 16+ 张精简。**Act 1/2 质变，22 局杀进 Act 3 却在 Act 3 白丢 9 局！** |
| **AI-v23（`d185753`，当前 HEAD）** | **`49803023831`（云端运行中！）** | **待查询** | **待查询** | **待查询** | **待查询** | 见下方 4.3 详细改动；Web（`49803001656`）与 APK（`49803001615`）均已 `success` |

### 4.3 AI-v23（`d185753`）的核心改动明细
1. **`deck_draft_advisor.gd` 精准排雷 5 颗导致 Act 2/3 暴毙的“伪高分卧底自杀卡”**：
   - `neurosurge`（精神过载，0 费 +3 能 +2 抽但每回合给自己叠 3 层灾厄！原落入 `type == "power"` 的 `_:` 分支反被倒加 `+12.5`）→ 严惩 `-34.0`；
   - `collision_course`（碰撞轨迹，往手牌塞 `debris` 碎屑！原落入 `add_named_card_to_hand` `else` 分支反被倒加 `+4.5`）→ `debris` 严惩 `-10.5`；
   - `crash_landing`（迫降，`fill_hand_with_card: debris` 塞满整手碎屑原零惩罚）→ 新增分支严惩 `-28.0`；
   - `gunk_up`（污秽攻击，往弃牌堆塞 `slimed`）加重扣分至 `-12.5`；
   - `fight_me`（与我一战，给敌人 +1 力量）加重敌方力量惩罚从 `-5.2` 至 `-11.5`。
2. **`combat_ai_solver.gd` 分幕分层控血与保命**：
   - 按 Boss 总血量分层校准 `hp_weight`：Act 1 Boss（`<= 320` 血）保持激进 `3.60 / 4.85` 延续 Act 1 86.7% 统治力；Act 2/3 高压终极 Boss（`> 320` 血：女王、实验体、永世沙漏、知识恶魔）拉回稳健控血 `4.85 / 6.30 / 9.40 / 13.8`；
   - Act 3 高血小怪（`alive_hp_sum >= 175`，如猫头鹰法官 266 血 / 青蛙骑士 220 血）解锁残血保命喝药（`hp_ratio < 0.44` 或 `< 0.54`）；
   - 将 `debris` 纳入垃圾牌清理惩罚（`14/12` 分），并对己方 `doom` / `neurosurge` 严惩。

---

## 五、新会话（`/clear` 后）立即可执行的接续操作指南

### 第一步：立即检查 AI-v23 云端 30 局压测（Run `49803023831`）结果
```bash
gh run view 49803023831 --json status,conclusion
```
- 若仍为 `in_progress`：使用 `schedule` 设一次性定时等待，勿轮询。
- 若已 `completed`：执行下述命令提取完整 30 局战绩与法医尸检：
```bash
gh run view 49803023831 --log | grep -E "===|>>>|总战绩|第1幕|真实战斗|阵亡节点|LOSS|WIN|法医尸检" | sed 's/.*\t[0-9TZ:.-]* //'
```

### 第二步：按胜率结果二选一推进
- **分支 A：总胜率已 ≥ 60.0%（≥ 18/30 胜）**
  1. 核实最新 HEAD 的 Web 部署（`ci_web.yml`）与 APK 打包（`build_apk.yml`）均为 `success`，并运行 `gh release view latest-apk --json tagName,name,publishedAt` 确认 APK 标题已覆盖最新 commit SHA；
  2. 按 `AGENTS.md` 同步更新 `docs/README.md` 及对应实现文档的状态；
  3. 向用户正式汇报最终胜率对比表（含五角色明细与优化要点）、Web 试玩地址与最新 Android APK 永久直链。
- **分支 B：总胜率仍 < 60.0%**
  1. 严禁改动发牌逻辑；
  2. 重点精读 Run `49803023831` 阵亡局的法医尸检（阵亡节点、卡组构成、遗物/药水使用情况），排查：
     - 混池中是否仍有漏网的负面副作用卡 / 无效跨职业废卡（如依赖孤立机制却被启发式高估的卡）；
     - Act 3 终极 Boss（女王 / 实验体 / 永世沙漏 / 知识恶魔）与 Act 3 精英/高血小怪的出牌序列、留药/喝药策略；
     - 商店买牌/买药/删牌优先级、营火休息阈值 vs 锻造阈值、高费牌/过厚卡组纪律；
  3. 仅修改白名单文件（`game/core/ai/combat_ai_solver.gd`、`game/core/ai/deck_draft_advisor.gd`，必要时同步 `game/tests/run_tests.gd`），提交推送后手动触发新一轮 30 局云端压测：
     ```bash
     gh workflow run eval_a10_winrate.yml
     ```
  4. 循环迭代（AI-v24、v25…）**直至五角色全融合 A10 真实胜率稳定 ≥ 60.0% 且 Web + APK 同步绿灯**，再向用户一次性正式汇报！

---

## 六、关键代码与文档路径速查索引

- **自动战斗与自动选牌核心（允许调优的白名单）**：
  - [combat_ai_solver.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/ai/combat_ai_solver.gd)
  - [deck_draft_advisor.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/ai/deck_draft_advisor.gd)
- **五角色融合牌池定义与调用入口（发牌探索逻辑严禁改动）**：
  - [card_synergy_service.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/discovery/card_synergy_service.gd)（含 `STS2_FIVE_POOLS`、`get_standard_mode1_pools`）
  - [card_reward_service.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/discovery/card_reward_service.gd)（三层聚类发牌，严禁改动）
  - [main.gd](file:///data/data/com.termux/files/home/ai_card_game/game/presentation/main.gd)（`_get_active_allowed_pools`、全场景结果弹窗挂接）
- **结果展示弹窗与宝物记账**：
  - [effect_result_overlay.gd](file:///data/data/com.termux/files/home/ai_card_game/game/presentation/components/effect_result_overlay.gd)
  - [relic_effect_engine.gd](file:///data/data/com.termux/files/home/ai_card_game/game/core/combat/relic_effect_engine.gd)
  - [run_map_view.gd](file:///data/data/com.termux/files/home/ai_card_game/game/presentation/views/run_map_view.gd)
- **自动化测试与云端 A10 压测**：
  - [run_tests.gd](file:///data/data/com.termux/files/home/ai_card_game/game/tests/run_tests.gd)（51 项核心单测）
  - [eval_a10_winrate.gd](file:///data/data/com.termux/files/home/ai_card_game/game/tests/eval_a10_winrate.gd)（30 局五角色全融合 A10 三幕压测脚本）
  - [AGENTS.md](file:///data/data/com.termux/files/home/ai_card_game/AGENTS.md) / [docs/README.md](file:///data/data/com.termux/files/home/ai_card_game/docs/README.md)
