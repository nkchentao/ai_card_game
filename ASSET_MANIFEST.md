# 游戏美术资产目录规范与自动绑定清单（ASSET_MANIFEST.md）

本清单定义项目所有 2D 美术资源的标准存放路径、文件命名规则、推荐分辨率、色彩明度规范以及运行时自动绑定与零报错回退策略（由 `res://core/data/asset_registry.gd` 统一接管）。

---

## 一、六大标准目录与命名规范

| 标准目录 (`res://...`) | 用途说明 | 命名规则 | 推荐尺寸与格式 | 透明通道与对齐基准 |
| :--- | :--- | :--- | :--- | :--- |
| `res://assets/characters/` | 玩家英雄单张高完成度全身静态立绘 | `<role_id>.png`（如 `classic_ironclad.png`、`cangqiong.png`、`mode2_cangfeng.png`） | **768×768 ~ 1024×1024**，PNG（优先）或 JPG | 优先 RGBA 透明底；白底图自动通过 `character_standee.gdshader` 无损抠底。角色**朝右**，脚底居中贴近画布底边（留 4%~6% 边距）以便对齐接触阴影与呼吸轴心。 |
| `res://assets/monsters/` | 敌人 / 精英 / Boss 单张高完成度全身静态立绘 | `<enemy_id>.png`（如 `fuzzy_wurm_crawler.png`、`nibbit.png`、`leaf_slime_m.png`） | **640×640 ~ 1024×1024**，PNG（优先） | 优先 RGBA 透明底或纯白底自动抠底。怪物**朝左**面对玩家，脚底居中贴近底边。 |
| `res://assets/cards/` | 卡牌卡面插画（宽画幅手绘插图） | `<card_id>.png`（如 `strike_ironclad.png`、`bash.png`） | **512×384**（4:3 比例），PNG / JPG | 无透明要求，画面主体居中偏上，避免四周留黑边。 |
| `res://assets/ui/` | 卡牌底框、能量宝石、血条槽、意图图标、装饰角标 | 按功能语义命名，如 `card_frame_attack.png`、`energy_orb.png`、`intent_attack.png`、`btn_end_turn.png` | 边框支持 9-Slice（`128×128` / `256×256`）；图标 `128×128`，PNG | 必须 RGBA 透明底，边缘抗锯齿干净。 |
| `res://assets/backgrounds/` | 战斗舞台背景（含分幕主题背景） | `<act_id>_bright.png` 或 `<bg_id>.png`（如 `overgrowth_bright.png`、`spire_arena_bright.png`） | **1920×1080**（16:9 横屏），PNG / JPG | 底部 32%~38% 为清晰明亮的战斗站立地面，中上部保持通透景深，不抢前景角色与手牌焦点。 |
| `res://assets/vfx/<vfx_name>/` | `VFXPlayer` 通用序列帧特效 | 每个特效一个子目录，内含按序号排列的帧图：`frame_01.png`、`frame_02.png` ... | 单帧 **512×512**（正方形），PNG | 推荐 RGBA 透明底或纯黑底（`#000000`，配合 `VFXPlayer` 加法混合渲染）。 |

---

## 二、统一视觉与色调标准（对标《杀戮尖塔 2》Steam 商业质感）

1. **鲜亮明快基调**：平均明度（Luminance）建议落在 `0.48 ~ 0.72` 区间，暗部采用暖棕/深蓝紫/墨绿着色，**严禁大面积死黑或脏灰**。
2. **手绘轮廓线一致**：角色与怪物采用清晰深褐/深炭色手绘勾线（2px~4px 视觉线宽），内部为水彩/厚涂明暗过渡与鲜明色块对比。
3. **动态表现零逐帧依赖**：所有角色与怪物一律使用**单张高完成度静态立绘**，由通用控制器（`UnitCombatAnimator` / `UnitStageCard`）自动驱动：
   - 细腻呼吸起伏（`0.98 ~ 1.02` 循环 Tween，脚底锁定轴心 + 柔和椭圆接触阴影）；
   - 攻击前冲 `65px`（`0.08s`）命中 + 弹性回位（`0.15s`）；
   - 受击闪白着色器（`flash_modifier = 1.0` 并在 `0.08s` 内渐隐）。

---

## 三、按 ID 自动绑定与零报错回退策略（`AssetRegistry`）

运行期所有资源加载均通过 `AssetRegistry` 统一解析，严禁直接硬编码裸路径触发 `ERR_FILE_NOT_FOUND`：

1. **角色立绘解析顺序**：
   `res://assets/characters/<role_id>.png` → `.jpg` → 旧版目录 `res://assets/art/heroes_classic/` / `heroes/` / `heroes_mode2/` → 显式传入的 `fallback_path` → 默认 `hero_wanderer_body.jpg`。
2. **怪物立绘解析顺序**：
   `res://assets/monsters/<enemy_id>.png` → 去除 `_s` / `_m` / `_l` 体型后缀后的主 ID（如 `leaf_slime_s` 自动复用 `leaf_slime_m.png`）→ `.jpg` → 旧版 `res://assets/art/monsters/<enemy_id>.svg` → 默认怪物立绘。
3. **卡牌插画解析顺序**：
   `res://assets/cards/<card_id>.png` → `.jpg` → 旧版 `res://assets/art/cards/<card_id>.png` → 若均不存在，返回 `null`，由 `CardView` **平滑回退到带统一手绘质感画框、徽章纹饰与清晰标题文字的精致临时卡面**，控制台 **0 报错、0 警告**。
4. **序列帧特效解析顺序（`VFXPlayer`）**：
   扫描 `res://assets/vfx/<vfx_name>/` 下按字典序排列的 `.png` 序列帧并动态构建 `SpriteFrames` 交由 `AnimatedSprite2D` 播放（播完自动 `queue_free()`）；若目录为空或暂缺贴图，自动回退为高质感发光渐变 `GPUParticles2D` 爆发粒子并在播完后自动销毁，控制台 **0 报错**。

---

## 四、当前内置标准 VFX 预设名称（`vfx_name`）

| `vfx_name` | 触发场景 | 默认配色与形态 | 序列帧 / 粒子状态 |
| :--- | :--- | :--- | :--- |
| `slash_arc` | 普攻 / 斩击 / 单体武器伤害 | 金红暖光手绘剑气弧光 | 已内置 4 帧序列帧 + 粒子增效 |
| `heavy_cleave` | 重击 / 群体横扫 / 终结技 | 炽金赤焰双弧重劈 + 冲击火花 | 复用增强序列帧 / 高质感粒子占位 |
| `shield_burst` | 获得护甲 / 格挡抵伤 | 天蓝暖金六角圣盾波纹 | 高质感发光渐变 `GPUParticles2D` |
| `power_aura` | 能力牌 / 蓄力 / 增益启动 | 琥珀星芒上升流光环 | 高质感发光渐变 `GPUParticles2D` |
| `poison_burst` | 施毒 / 腐蚀 / 异常状态 | 翡翠荧光毒雾气泡爆散 | 高质感发光渐变 `GPUParticles2D` |
| `hit_spark` | 通用命中爆点 / 怪物反击 | 暖白金橘星爆冲击点 | 高质感发光渐变 `GPUParticles2D` |
