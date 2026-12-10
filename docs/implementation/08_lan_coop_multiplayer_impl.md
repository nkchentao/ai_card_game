# 08 · 局域网联机合作模式实现设计文档（How）

> **模块编号**：08  
> **对应产品文档**：[08_lan_coop_multiplayer.md](../design/08_lan_coop_multiplayer.md)  
> **核心铁律**：纯逻辑核心与网络/表现层严格分离；房主权威状态机（Host-Authoritative）防状态分歧；零破坏原有单人标准/套牌模式全部 35 项测试。

---

## 1. 子模块划分与文件路径

| 层级 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| 数据层 | `game/data/cards_coop.json` | 20 张《杀戮尖塔 2》官方联机专属协作卡牌（`pack_id = "core_coop"`, `pool = "coop"`），含完整升级版与 20 张独立矢量 SVG 牌画（`game/assets/art/cards/coop_*.svg`） |
| 核心引擎层 | `game/core/coop/coop_player_state.gd` | 单名联机队员的独立战斗状态（UnitState、独立牌堆、能量/星星/充能球/奥斯提、阵亡倒地 `is_downed`、回合锁定 `turn_ended`、联机专属光环如 `tank`/`sneaky`/`hibernate`/`soulbound`/`concoct`/`underworld`） |
| 核心引擎层 | `game/core/coop/coop_combat_state.gd` | 2~4 人同步战斗总状态容器（全部队员状态数组、共享敌人数组、全队共享计数器 `team_exhaust_count` / `team_turn_attack_damage`、随机数生成器与当前阶段） |
| 核心引擎层 | `game/core/coop/coop_combat_controller.gd` | 纯逻辑、零 UI 依赖、房主权威多英雄同步战斗引擎：官方 HP/Block/特性倍率缩放、同步出牌（支持 `ally`/`all_allies` 目标）、全员结束回合闸门（支持取消结束）、敌人全体同步行动、阵亡倒地与战后 1 HP 自动复活、状态快照序列化/反序列化 |
| 核心引擎层 | `game/core/coop/coop_run_rules.gd` | 纯逻辑联机大局仲裁器：共享地图投票与确定性平局裁决、宝箱 N 份奖励冲突检测与石头剪刀布（RPS）多轮决胜机、营火 Mend 治疗队友 30% 最大生命结算、跨幕全队回血 |
| 网络层 | `game/core/net/lan_network_service.gd` | Godot 4.3 原生 `ENetMultiplayerPeer` 局域网房主权威通信层：房主监听指定端口并自动探测本机局域网私有 IPv4 反馈给 UI；队员输入 IP + 端口一键直连；统一 JSON RPC 消息分发（大厅/选角/准备/发车/出牌/结束回合/Ping/地图投票/画线/营火/宝箱石头剪刀布/商店/全状态同步）；同步内置纯内存本地多端仿真传输（供自动化测试与 Web 端 AI 队友演练） |
| 表现层 | `game/presentation/views/coop_lobby_view.gd` | 局域网联机大厅：创建房间（醒目展示本机 IP + 端口 + 一键复制）/ 加入房间（输入 IP + 端口直连）/ Web 浏览器端 AI 队友演练快捷入口；2~4 人席位卡 + 12 涌现角色点选（允许重复）+ 准备/难度/发车 |
| 表现层 | `game/presentation/views/coop_combat_view.gd` | 2~4 人同步联机战场 UI：本地英雄完整手牌与操控 + 同屏队友立绘/血条/护甲/能量/手牌数/就绪钩标 + 拖拽指向队友（`ally` 卡高亮存活队友框）+ 快捷 Ping 轮盘 + 查看队友卡组 + 战后 1 HP 复活提示与各自 5 选 1 奖励 |
| 表现层 | `game/presentation/views/coop_overlay_widgets.gd` | 联机专属复用浮层：地图投票头像徽章与多人同色画线画布（`CoopMapDrawLayer`）、营火 Mend 选队友治疗面板、宝箱多选 + 石头剪刀布实时对决弹窗（`CoopRpsModal`） |
| 路由与首页 | `game/presentation/views/home_view.gd`、`game/presentation/main.gd` | 首页扩展三大模式入口（标准模式 / 套牌模式 / 联机模式）；`Main` 接入联机大局路由与网络消息回调 |

---

## 2. 房主权威网络架构与同步原则（Host-Authoritative）

1. **为什么选房主权威而非纯帧同步？**
   - 联机模式支持全员**同时自由出牌**，玩家 A 和玩家 B 可能在同一毫秒点击出牌；
   - 采用房主权威模式：客户端只向房主发送**轻量意图指令**（例如 `play_card(uid, enemy_idx, ally_idx)`、`toggle_end_turn`、`vote_node(node_id)`、`rps_pick(rock|paper|scissors)`、`draw_stroke(points)`），由房主的 `CoopCombatController` / `CoopRunRules` 串行权威结算，并将精简事件包 + 校验快照即时广播给全部客户端。
   - **彻底杜绝并发出牌导致的 RNG 漂移与状态不同步！**
2. **本机局域网 IP 探测策略**：
   - 调用 `IP.get_local_addresses()` 过滤回环 (`127.*`) 与 IPv6，按优先级挑选局域网私有 IPv4：`192.168.*` > `10.*` > `172.16-31.*` > 其他非回环 IPv4；如存在多张网卡，同时在副标签列出备选 IP。
   - 默认监听端口 `24789`（UDP/ENet），支持用户在 `1024~65535` 范围内自由修改；建房失败时自动提示端口占用并支持一键换端口。
3. **跨平台构建与验证**：
   - **Android APK / Windows EXE**：通过 GitHub Actions 云端自动导出可下载安装包，真机同一 Wi-Fi / 热点下通过 IP + 端口直连零延迟开黑；
   - **Web（GitHub Pages）**：通过内置本地内存回环 + AI 队友演练模式，无需安装即可在手机浏览器完整体验全部 2~4 人《杀戮尖塔 2》联机规则。

---

## 3. 敌人缩放与联机机制实现原则

1. **敌人缩放公式**（严格在 `CoopCombatController.start_combat()` 生成敌人时执行一次，不修改 `EnemyDefinition` 模板）：
   - `act_mult`: `act_index == 0 -> 1.1`, `act_index == 1 -> 1.2`, `act_index >= 2 -> (1.3 if is_boss else 1.2)`
   - `scaled_hp = maxi(1, int(floor(float(base_hp) * float(player_count) * act_mult)))`
   - 敌人自身行动获得格挡（`gain_block`）时乘以 `float(player_count) * act_mult`（向下取整）；
   - 敌人开局及意图施加的防御/阈值类特性（`artifact`, `plating`, `buffer`, `slippery`, `plow`, `skittish`, `metallicize`）乘以 `(2 * player_count - 1)`。
2. **单人模式绝对隔离**：
   - `cards_coop.json` 的卡池标识为 `"coop"`，`CardSynergyService.STANDARD_ALLOWED_POOLS` 与 `ALL_PLAYABLE_POOLS` 均**不包含** `"coop"`；
   - 仅当进入联机模式时，将允许卡池设为 `ALL_PLAYABLE_POOLS + ["coop"]`，确保单人标准模式与套牌模式 0 污染。
3. **验证标准**：
   - 新增自动化测试套件覆盖：
     1. 20 张 `cards_coop.json` 零错误加载、SVG 插画存在、单人模式 100% 隔离不发放；
     2. `CoopCombatController` 2P / 3P / 4P 敌人 HP/Block/Artifact/Plow 精确公式断言；
     3. 同步出牌实时易伤联动、取消结束回合、全员结束统一触发敌人全体攻击、阵亡倒地与战后 `1 HP` 自动复活、全员倒地团灭；
     4. 全部核心联机卡牌实机结算校验（`tank` 承伤+50%/队友-50%、`sneaky` 队友攻击自己+1甲、`legion_of_bone` 全队召唤奥斯提、`blaze` 给队友+5力、`midnight` 全队消耗减费、`outrage` 洗入全队弃牌、`hibernate` 冰霜给全队加甲、`underworld` 队友伤害转灾厄、`constellation` 队友回能抽牌加甲等）；
     5. `CoopRunRules` 地图投票+确定性平局裁决、营火 Mend 精准回复队友 30% 最大生命、宝箱多人冲突触发石头剪刀布并最终无重复分配；
     6. `LanNetworkService` 双端（Host + Client）本地环回连接、大厅选角准备、同步出牌状态一致性集成测试。

---

## 4. 变更记录

| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-06 | Phase 8.0 实现设计文档定稿：定义 `cards_coop.json`、多英雄同步战斗引擎、大局仲裁器、ENet 局域网 IP:Port 房主权威通信层及全套测试验收标准 |
| 2026-12-07 | 按当前阶段要求，先将 20 张多人联机专属卡牌从全游戏所有卡牌奖励、商店、宝箱与战斗内自动生牌范畴中彻底剔除（`CardSynergyService.is_eligible_offer_card()`、`COOP_ALLOWED_POOLS` 与 `CombatController.pick_random_card_def()` 全部无条件拦截 `multiplayer_only / coop`），联机卡牌数据资产保留供后续按需开启 |
| 2026-12-10 | Phase 16.1 根治 Android APK 移动端联机大厅无法输入 IP:端口加入房间问题 + 新增局域网 UDP 房间自动发现：① 重构 `CoopLobbyView` 顶部连接区为高对比独立双卡片（左琥珀框【创建房间】、右亮天蓝发光框【房主 IP / 端口 / `✎ 输入IP:端口` / `加入房间 →`】），彻底消除单行挤占隐形问题；② 新增内置全触屏大按钮「输入房主局域网 IP 地址与端口」数字小键盘覆盖层（`_ip_keypad_overlay`，`z_index=220`），零依赖安卓横屏系统输入法，支持点击双焦点槽自由编辑 IP 与端口、一键粘贴识别剪贴板 `IP:端口`、一键填入本机 Wi-Fi 网段前缀（`192.168.x.`）及常见内网段快捷键；③ `LanNetworkService` 新增 `DISCOVERY_PORT = 24790` 局域网 UDP 自动广播与扫描发现（`export_presets.cfg` 同步开启 `change_wifi_multicast_state`），同一 Wi-Fi / 热点下大厅自动浮现附近房间一键直连按钮 |
