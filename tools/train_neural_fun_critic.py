#!/usr/bin/env python3
"""
模拟人脑「战斗过程 × 认知负荷 × 机制优雅度」爽感神经评估模型（Neural Fun Critic v2）
理论基础（融合 9 大游戏体验与认知科学权威文献）：
  1. BrainExpectationNet（Schultz 1997 / Becker & Cabeza 2024 / Schmidhuber 2010）：
     拟合常规线性回合产出预期，计算逐回合正向预测误差 neural_rpe（多巴胺顿悟 Aha! 尖峰）；
  2. Prefrontal Cognitive Load Gate（Sweller CLT / Cowan 4±1 / Mark Rosewater NWO / Sweetser GameFlow / Ryan SDT-PENS）：
     显式建模手牌认知组块、3+动作缝合度、白卡 NWO 复杂度、文本阅读负荷与前 2 回合上手阻力，
     超过人类工作记忆舒适区时产生前额叶疲劳门控抑制，直接拦截“高连锁但劝退”的缝合怪；
  3. Elegance & Dual-Stream TrajectoryFunCritic（Browne / Burgun Elegance = Depth / Complexity / Yannakakis EDPCG / Christiano BT）：
     31 维逐回合特征 + 16 维整局卡组认知摘要 + 2 层 BiGRU + 认知门控多巴胺注意力池化 +
     Bradley-Terry 成对偏好排序损失 + 6 类体验故障诊断头（新增「复杂劝退」）。
"""
import argparse
import glob
import json
import math
import os
import random
from collections import defaultdict

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F
from torch.utils.data import DataLoader, Dataset

STEP_DIM = 31
OUTCOME_DIM = 16
NUM_CLASSES = 6

COHORT_TO_CLASS = {
    "pos_ironclad": 0,
    "pos_silent": 0,
    "pos_defect": 0,
    "pos_regent": 0,
    "pos_necrobinder": 0,
    "neg_diluted": 1,
    "neg_vanilla": 2,
    "neg_overpowered": 3,
    "neg_slog": 4,
    "neg_bloated_complex": 5,
}

CLASS_NAMES_CN = [
    "高优雅真爽局(STS2黄金心流)",
    "关联割裂(牌间联系弱)",
    "无聊白板(缺乏化学反应)",
    "无脑超模平推(无悬念收菜)",
    "刮痧拖沓折磨(低成长干耗)",
    "复杂劝退(认知过载/机制臃肿)",
]

COHORT_LABELS_CN = {
    "pos_ironclad": "STS2·纯铁甲战士(正)",
    "pos_silent": "STS2·纯静默猎手(正)",
    "pos_defect": "STS2·纯故障机器人(正)",
    "pos_regent": "STS2·纯储君(正)",
    "pos_necrobinder": "STS2·纯亡灵契约师(正)",
    "neg_diluted": "负例·跨职业关联割裂大杂烩",
    "neg_vanilla": "负例·无连锁纯白板数值流",
    "neg_overpowered": "负例·无脑超模满血平推",
    "neg_slog": "负例·拖沓刮痧折磨局",
    "neg_bloated_complex": "负例·高门槛机制臃肿劝退局",
    "eval_mode1_open": "盲测·标准模式一(开放跨职业)",
    "eval_mode2": "盲测·标准模式二(当前待测)",
}

# 用于大脑线性预期子网的 7 维常规基础输入索引（不含关联/连锁，专学“无联动时常规能打多少”）
EXP_INPUT_IDXS = [0, 1, 8, 9, 10, 12, 15]
ACTUAL_OUT_IDX = 13
# 逐回合认知负荷与优雅度通道索引 (22..29)
COG_SLICE_START = 22
COG_SLICE_END = 30
RPE_IDX = 30


class BrainExpectationNet(nn.Module):
    """子网 A：模拟人类对“无联动常规打牌”的线性产出预期，残差即多巴胺 RPE 顿悟尖峰。"""

    def __init__(self, in_dim: int = 7):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(in_dim, 32),
            nn.GELU(),
            nn.Linear(32, 32),
            nn.GELU(),
            nn.Linear(32, 1),
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return self.net(x).squeeze(-1)


class TrajectoryFunCritic(nn.Module):
    """子网 B（v2 双流架构）：BiGRU 多巴胺激励流 × 前额叶认知负荷门控 + 过程/结果融合 + 6 类体验故障诊断。"""

    def __init__(self, step_dim: int = STEP_DIM, outcome_dim: int = OUTCOME_DIM, hidden_dim: int = 64):
        super().__init__()
        self.step_proj = nn.Sequential(
            nn.Linear(step_dim, hidden_dim),
            nn.LayerNorm(hidden_dim),
            nn.GELU(),
        )
        # 前额叶认知负荷门控：把 8 维认知负荷/优雅度特征映射为逐回合畅通门 (0~1)，认知过载时压抑心流增益
        self.prefrontal_gate = nn.Sequential(
            nn.Linear(COG_SLICE_END - COG_SLICE_START, 32),
            nn.GELU(),
            nn.Linear(32, hidden_dim),
            nn.Sigmoid(),
        )
        self.gru = nn.GRU(
            input_size=hidden_dim,
            hidden_size=hidden_dim,
            num_layers=2,
            batch_first=True,
            bidirectional=True,
            dropout=0.15,
        )
        self.attn_score = nn.Sequential(
            nn.Linear(hidden_dim * 2, 48),
            nn.Tanh(),
            nn.Linear(48, 1),
        )
        self.outcome_proj = nn.Sequential(
            nn.Linear(outcome_dim, 40),
            nn.LayerNorm(40),
            nn.GELU(),
        )
        fused_dim = hidden_dim * 2 + 40
        self.shared_head = nn.Sequential(
            nn.Linear(fused_dim, 96),
            nn.LayerNorm(96),
            nn.GELU(),
            nn.Dropout(0.15),
        )
        # Head 1: 标量爽感偏好分 logit（经 Bradley-Terry Pairwise + BCE 训练）
        self.fun_head = nn.Linear(96, 1)
        # Head 2: 6 分类体验风格/烂局故障诊断（含第 5 类：复杂劝退）
        self.diag_head = nn.Linear(96, NUM_CLASSES)
        # 逐回合即时多巴胺头（受前额叶认知负荷调节）
        self.turn_dopamine_head = nn.Sequential(
            nn.Linear(hidden_dim * 2, 32),
            nn.GELU(),
            nn.Linear(32, 1),
        )

    def forward(self, seq: torch.Tensor, mask: torch.Tensor, outcome: torch.Tensor):
        # seq: (B, T, 31), mask: (B, T) bool (True=valid)
        h0 = self.step_proj(seq)
        cog_gate = self.prefrontal_gate(seq[:, :, COG_SLICE_START:COG_SLICE_END])
        h_gated = h0 * (0.45 + 0.55 * cog_gate)
        h_seq, _ = self.gru(h_gated)  # (B, T, 2H)

        # 带掩码的多巴胺注意力池化
        raw_attn = self.attn_score(h_seq).squeeze(-1)  # (B, T)
        raw_attn = raw_attn.masked_fill(~mask, -1e9)
        attn_w = F.softmax(raw_attn, dim=-1)  # (B, T)
        h_proc = torch.sum(h_seq * attn_w.unsqueeze(-1), dim=1)  # (B, 2H)

        h_out = self.outcome_proj(outcome)  # (B, 40)
        fused = self.shared_head(torch.cat([h_proc, h_out], dim=-1))

        fun_logit = self.fun_head(fused).squeeze(-1)  # (B,)
        diag_logits = self.diag_head(fused)  # (B, 6)
        turn_dopa = torch.sigmoid(self.turn_dopamine_head(h_seq).squeeze(-1)) * mask.float()
        return fun_logit, diag_logits, attn_w, turn_dopa


class TrajDataset(Dataset):
    def __init__(self, records, max_turns: int = 20):
        self.records = records
        self.max_turns = max_turns

    def __len__(self):
        return len(self.records)

    def __getitem__(self, idx):
        r = self.records[idx]
        turns = r["turns_rpe"][: self.max_turns]
        t_len = len(turns)
        pad_seq = np.zeros((self.max_turns, STEP_DIM), dtype=np.float32)
        mask = np.zeros((self.max_turns,), dtype=np.bool_)
        if t_len > 0:
            pad_seq[:t_len] = np.asarray(turns, dtype=np.float32)
            mask[:t_len] = True
        outcome = np.asarray(r["outcome"], dtype=np.float32)
        cls_id = COHORT_TO_CLASS.get(r["cohort"], -1)
        is_pos = 1.0 if cls_id == 0 else 0.0
        return pad_seq, mask, outcome, cls_id, np.float32(is_pos), idx


def load_trajectories(shards_glob: str):
    paths = sorted(glob.glob(shards_glob))
    if not paths:
        raise SystemExit(f"未找到轨迹分片: {shards_glob}")
    recs = []
    for p in paths:
        with open(p, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                obj = json.loads(line)
                if obj.get("turns"):
                    recs.append(obj)
    return recs, len(paths)


def fit_and_attach_rpe(records, exp_net: BrainExpectationNet = None, train_exp: bool = True):
    """用白板与低关联回合拟合大脑常规线性预期，并给全部轨迹附加第 23 维 neural_rpe 特征。"""
    if exp_net is None:
        exp_net = BrainExpectationNet(len(EXP_INPUT_IDXS))

    if train_exp:
        xs, ys = [], []
        for r in records:
            if r["cohort"] in ("neg_vanilla", "neg_diluted", "neg_slog"):
                for t in r["turns"]:
                    xs.append([t[i] for i in EXP_INPUT_IDXS])
                    ys.append(t[ACTUAL_OUT_IDX])
        if len(xs) < 100:
            for r in records:
                for t in r["turns"]:
                    xs.append([t[i] for i in EXP_INPUT_IDXS])
                    ys.append(t[ACTUAL_OUT_IDX])
        X_t = torch.tensor(xs, dtype=torch.float32)
        Y_t = torch.tensor(ys, dtype=torch.float32)
        opt = torch.optim.Adam(exp_net.parameters(), lr=3e-3, weight_decay=1e-4)
        exp_net.train()
        bs = 512
        for _ep in range(18):
            perm = torch.randperm(X_t.shape[0])
            for st in range(0, X_t.shape[0], bs):
                idx = perm[st : st + bs]
                pred = exp_net(X_t[idx])
                loss = F.smooth_l1_loss(pred, Y_t[idx])
                opt.zero_grad()
                loss.backward()
                opt.step()

    exp_net.eval()
    with torch.no_grad():
        for r in records:
            turns = r["turns"]
            arr = np.asarray(turns, dtype=np.float32)
            x_in = torch.tensor(arr[:, EXP_INPUT_IDXS], dtype=torch.float32)
            expected = exp_net(x_in).numpy()
            actual = arr[:, ACTUAL_OUT_IDX]
            rpe = np.clip(actual - expected, -1.5, 3.5)
            turns_rpe = np.concatenate([arr, rpe[:, None]], axis=1)
            r["turns_rpe"] = turns_rpe
            r["rpe_mean"] = float(np.mean(rpe))
            r["rpe_peak"] = float(np.max(rpe))
    return exp_net


def compute_auc(y_true: np.ndarray, y_score: np.ndarray) -> float:
    order = np.argsort(y_score)
    ranks = np.empty_like(order, dtype=float)
    ranks[order] = np.arange(1, len(y_score) + 1)
    pos = y_true == 1
    n_pos = int(np.sum(pos))
    n_neg = len(y_true) - n_pos
    if n_pos == 0 or n_neg == 0:
        return 0.5
    return float((np.sum(ranks[pos]) - n_pos * (n_pos + 1) / 2.0) / (n_pos * n_neg))


def train_critic(records, seed: int = 42, epochs: int = 24):
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)

    labeled = [r for r in records if r["cohort"] in COHORT_TO_CLASS]
    random.shuffle(labeled)
    split = int(len(labeled) * 0.82)
    train_recs = labeled[:split]
    val_recs = labeled[split:]

    train_ds = TrajDataset(train_recs)
    val_ds = TrajDataset(val_recs)
    train_loader = DataLoader(train_ds, batch_size=128, shuffle=True)
    val_loader = DataLoader(val_ds, batch_size=256, shuffle=False)

    model = TrajectoryFunCritic(step_dim=STEP_DIM, outcome_dim=OUTCOME_DIM, hidden_dim=64)
    opt = torch.optim.AdamW(model.parameters(), lr=2.2e-3, weight_decay=2e-4)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, T_max=epochs)

    best_auc = -1.0
    best_state = None
    best_acc = 0.0

    for ep in range(epochs):
        model.train()
        for seq, mask, outcome, cls_id, is_pos, _ in train_loader:
            fun_logit, diag_logits, _, turn_dopa = model(seq, mask, outcome)

            # 1) 二分类爽感损失
            loss_bce = F.binary_cross_entropy_with_logits(fun_logit, is_pos)
            # 2) Bradley-Terry 成对偏好排序损失（同 batch 内正样本 vs 负样本两两对比！）
            pos_logits = fun_logit[is_pos > 0.5]
            neg_logits = fun_logit[is_pos < 0.5]
            if pos_logits.numel() > 0 and neg_logits.numel() > 0:
                diff = pos_logits[:, None] - neg_logits[None, :]
                loss_bt = F.softplus(-diff).mean()
            else:
                loss_bt = torch.tensor(0.0)
            # 3) 6 分类体验诊断损失（高优雅真爽 vs 5类烂局，含「复杂劝退」）
            loss_cls = F.cross_entropy(diag_logits, cls_id.long())
            # 4) 逐回合认知门控多巴胺锚点：兴奋度(关联+优雅+RPE) × 认知负荷畅通系数（过载时产生心理疲劳折损）
            raw_excite = (
                0.30 * seq[:, :, 2]
                + 0.35 * torch.clamp(seq[:, :, 28], 0.0, 1.5)
                + 0.35 * torch.clamp(seq[:, :, RPE_IDX], 0.0, 1.5)
            )
            cog_penalty = torch.clamp(1.0 - 0.55 * seq[:, :, 24], 0.15, 1.0)
            turn_target = torch.clamp(raw_excite * cog_penalty, 0.0, 1.0)
            loss_dopa = ((turn_dopa - turn_target) ** 2 * mask.float()).sum() / torch.clamp(mask.float().sum(), min=1.0)

            loss = loss_bce + 0.85 * loss_bt + 0.75 * loss_cls + 0.25 * loss_dopa
            opt.zero_grad()
            loss.backward()
            torch.nn.utils.clip_grad_norm_(model.parameters(), 2.0)
            opt.step()
        sched.step()

        # 验证集评估
        model.eval()
        val_y, val_s = [], []
        cls_correct = cls_tot = 0
        with torch.no_grad():
            for seq, mask, outcome, cls_id, is_pos, _ in val_loader:
                fun_logit, diag_logits, _, _ = model(seq, mask, outcome)
                val_y.append(is_pos.numpy())
                val_s.append(torch.sigmoid(fun_logit).numpy())
                pred_cls = diag_logits.argmax(dim=-1)
                cls_correct += int((pred_cls == cls_id.long()).sum().item())
                cls_tot += int(cls_id.numel())
        auc = compute_auc(np.concatenate(val_y), np.concatenate(val_s))
        acc = cls_correct / max(1, cls_tot)
        if auc > best_auc:
            best_auc = auc
            best_acc = acc
            best_state = {k: v.cpu().clone() for k, v in model.state_dict().items()}

    if best_state is not None:
        model.load_state_dict(best_state)
    return model, {"val_auc": round(best_auc, 4), "val_6class_acc": round(best_acc, 4), "train_size": len(train_recs), "val_size": len(val_recs)}


def evaluate_all_cohorts(model: TrajectoryFunCritic, records):
    ds = TrajDataset(records)
    loader = DataLoader(ds, batch_size=256, shuffle=False)
    model.eval()

    by_cohort = defaultdict(lambda: {
        "fun_scores": [],
        "diag_probs": [],
        "hand_assoc": [],
        "deck_conc": [],
        "chains_per_turn": [],
        "max_chain": [],
        "rpe_peak": [],
        "rpe_mean": [],
        "won": [],
        "turns": [],
        "clutch_rate": [],
        "clunk_rate": [],
        "deck_chunks": [],
        "common_nwo": [],
        "simple1_pct": [],
        "bloat3_pct": [],
        "avg_chars": [],
        "elegance": [],
        "overload_pct": [],
        "samples": [],
    })

    with torch.no_grad():
        for seq, mask, outcome, _, _, idxs in loader:
            fun_logit, diag_logits, attn_w, turn_dopa = model(seq, mask, outcome)
            fun_prob = torch.sigmoid(fun_logit).numpy() * 100.0
            diag_prob = F.softmax(diag_logits, dim=-1).numpy()
            dopa_np = turn_dopa.numpy()
            attn_np = attn_w.numpy()
            for bi, ridx in enumerate(idxs.numpy()):
                r = records[int(ridx)]
                coh = r["cohort"]
                arr = r["turns_rpe"]
                out = r["outcome"]
                n_t = arr.shape[0]
                b = by_cohort[coh]
                b["fun_scores"].append(float(fun_prob[bi]))
                b["diag_probs"].append(diag_prob[bi])
                b["hand_assoc"].append(float(np.mean(arr[:, 2])))
                b["deck_conc"].append(float(np.mean(arr[:, 4])))
                b["chains_per_turn"].append(float(np.mean(arr[:, 5]) * 8.0))
                b["max_chain"].append(float(np.max(arr[:, 7]) * 6.0))
                b["rpe_peak"].append(float(r["rpe_peak"] * 60.0))
                b["rpe_mean"].append(float(r["rpe_mean"] * 60.0))
                b["won"].append(float(out[0]))
                b["turns"].append(float(n_t))
                b["clutch_rate"].append(float(np.mean(arr[:, 17])))
                b["clunk_rate"].append(float(np.mean(arr[:, 20])))
                b["deck_chunks"].append(float(out[10] * 5.0))
                b["common_nwo"].append(float(out[11]))
                b["simple1_pct"].append(float(out[12] * 100.0))
                b["bloat3_pct"].append(float(out[13] * 100.0))
                b["avg_chars"].append(float(out[14] * 30.0))
                b["elegance"].append(float(out[15]))
                b["overload_pct"].append(float(np.mean(arr[:, 24] > 0.05) * 100.0))
                if len(b["samples"]) < 4:
                    curve = [round(float(dopa_np[bi, ti]) * 100.0, 0) for ti in range(min(n_t, 12))]
                    peak_t = int(np.argmax(attn_np[bi, : min(n_t, 20)])) + 1
                    b["samples"].append({
                        "fun_score": round(float(fun_prob[bi]), 1),
                        "diag_top": CLASS_NAMES_CN[int(np.argmax(diag_prob[bi]))],
                        "peak_turn": peak_t,
                        "dopa_curve": curve,
                        "enc": r.get("enc", ""),
                        "won": bool(out[0] > 0.5),
                        "log": r.get("sample_log", ""),
                    })

    summary = {}
    for coh, b in by_cohort.items():
        dp = np.mean(np.stack(b["diag_probs"], axis=0), axis=0)
        summary[coh] = {
            "name": COHORT_LABELS_CN.get(coh, coh),
            "count": len(b["fun_scores"]),
            "fun_score": round(float(np.mean(b["fun_scores"])), 1),
            "fun_p25": round(float(np.percentile(b["fun_scores"], 25)), 1),
            "fun_p75": round(float(np.percentile(b["fun_scores"], 75)), 1),
            "diag_probs": [round(float(x) * 100.0, 1) for x in dp],
            "hand_assoc_density": round(float(np.mean(b["hand_assoc"])) * 100.0, 1),
            "deck_bus_conc": round(float(np.mean(b["deck_conc"])) * 100.0, 1),
            "chains_per_turn": round(float(np.mean(b["chains_per_turn"])), 2),
            "max_card_chain": round(float(np.mean(b["max_chain"])), 2),
            "rpe_peak_val": round(float(np.mean(b["rpe_peak"])), 1),
            "rpe_mean_val": round(float(np.mean(b["rpe_mean"])), 1),
            "win_rate": round(float(np.mean(b["won"])) * 100.0, 1),
            "avg_turns": round(float(np.mean(b["turns"])), 1),
            "clutch_turn_pct": round(float(np.mean(b["clutch_rate"])) * 100.0, 1),
            "clunk_pct": round(float(np.mean(b["clunk_rate"])) * 100.0, 1),
            "deck_chunks": round(float(np.mean(b["deck_chunks"])), 2),
            "common_nwo": round(float(np.mean(b["common_nwo"])), 2),
            "simple1_pct": round(float(np.mean(b["simple1_pct"])), 1),
            "bloat3_pct": round(float(np.mean(b["bloat3_pct"])), 1),
            "avg_chars": round(float(np.mean(b["avg_chars"])), 1),
            "elegance": round(float(np.mean(b["elegance"])), 2),
            "overload_pct": round(float(np.mean(b["overload_pct"])), 1),
            "samples": sorted(b["samples"], key=lambda x: x["fun_score"], reverse=True),
        }
    return summary


def write_report(out_dir: str, label: str, mode: str, n_shards: int, train_metrics: dict, cohort_summary: dict):
    os.makedirs(out_dir, exist_ok=True)
    json_path = os.path.join(out_dir, f"neural_fun_eval_{label}.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(
            {"label": label, "mode": mode, "shards": n_shards, "train_metrics": train_metrics, "cohorts": cohort_summary},
            f,
            ensure_ascii=False,
            indent=2,
        )

    order_keys = [
        "pos_ironclad", "pos_silent", "pos_defect", "pos_regent", "pos_necrobinder",
        "eval_mode1_open", "eval_mode2",
        "neg_bloated_complex", "neg_diluted", "neg_vanilla", "neg_overpowered", "neg_slog",
    ]
    present = [k for k in order_keys if k in cohort_summary] + [k for k in cohort_summary if k not in order_keys]

    lines = [
        f"# 模拟人脑「过程 × 认知负荷 × 优雅度」神经爽感评估报告（Neural Fun Critic v2）— `{label}`",
        "",
        f"- **运行模式**：`{mode}` ｜ 16 核轨迹分片数：`{n_shards}`",
    ]
    if train_metrics:
        acc_val = train_metrics.get("val_6class_acc", train_metrics.get("val_5class_acc", 0))
        lines.append(
            f"- **神经网络验证指标**：成对偏好排序验证集 **AUC = `{train_metrics.get('val_auc', 0):.4f}`** ｜ "
            f"6 类体验故障诊断准确率 = **`{acc_val*100:.1f}%`**"
            f"（训练 `{train_metrics.get('train_size', 0)}` 局 / 验证 `{train_metrics.get('val_size', 0)}` 局）"
        )
    lines.extend([
        "",
        "## 一、神经网络「爽感总分 + 6 类体验故障诊断」核心对比表",
        "| 卡池情景 | 样本局 | **神经爽感分 (0~100)** | 像真爽局% | **复杂劝退%** | **关联割裂%** | **白板无聊%** | **无脑平推%** | **刮痧折磨%** |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = cohort_summary[k]
        dp = s["diag_probs"]
        lines.append(
            f"| **{s['name']}** | {s['count']} | **`{s['fun_score']:.1f}`** ({s['fun_p25']:.0f}~{s['fun_p75']:.0f}) | "
            f"{dp[0]:.1f}% | **{dp[5]:.1f}%** | {dp[1]:.1f}% | {dp[2]:.1f}% | {dp[3]:.1f}% | {dp[4]:.1f}% |"
        )

    lines.extend([
        "",
        "## 二、人类认知负荷、上手门槛与机制优雅度解剖（Sweller CLT / Cowan 4±1 / Rosewater NWO / Browne 优雅度）",
        "| 卡池情景 | **单卡认知组块** | 认知过载回合% | **白卡 NWO 违规度** | 极简1动作% | **3+动作缝合%** | 均字数 | **优雅度 (深度/复杂度)** |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = cohort_summary[k]
        lines.append(
            f"| **{s['name']}** | **{s['deck_chunks']:.2f}** | {s['overload_pct']:.1f}% | "
            f"**{s['common_nwo']:.2f}** | {s['simple1_pct']:.1f}% | **{s['bloat3_pct']:.1f}%** | "
            f"{s['avg_chars']:.1f}字 | **{s['elegance']:.2f}** |"
        )

    lines.extend([
        "",
        "## 三、大脑关联刺激与过程张力微观解剖（神经科学核心指标）",
        "| 卡池情景 | 手牌可见关联密度 | 卡组总线集中度 | 均回合因果连锁 | 单牌最大连锁 | **神经 RPE 顿悟尖峰** | 胜率 | 均回合 | 生死逆转回合 | 卡手率 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = cohort_summary[k]
        lines.append(
            f"| **{s['name']}** | **{s['hand_assoc_density']:.1f}%** | {s['deck_bus_conc']:.1f}% | "
            f"**{s['chains_per_turn']:.2f}** 次 | {s['max_card_chain']:.2f} | **+{s['rpe_peak_val']:.1f}** | "
            f"{s['win_rate']:.1f}% | {s['avg_turns']:.1f} | {s['clutch_turn_pct']:.1f}% | {s['clunk_pct']:.1f}% |"
        )

    lines.append("\n## 四、逐回合神经多巴胺波动曲线抽样（过程复盘）")
    for k in ["eval_mode2", "pos_ironclad", "pos_silent", "neg_bloated_complex"]:
        if k not in cohort_summary:
            continue
        s = cohort_summary[k]
        lines.append(f"\n### {s['name']}（均分 `{s['fun_score']:.1f}`）")
        for idx_s, smp in enumerate(s["samples"][:3], 1):
            curve_str = " → ".join(f"{int(v)}" for v in smp["dopa_curve"])
            res_txt = "胜" if smp["won"] else "负"
            lines.append(
                f"- 样本 #{idx_s}（`{smp['enc']}` · {res_txt} · 神经分 **`{smp['fun_score']}`** · 判定:`{smp['diag_top']}` · 注意力高光回合 `T{smp['peak_turn']}`）"
            )
            lines.append(f"  - 逐回合多巴胺曲线：`{curve_str}`")
            lines.append(f"  - 过程摘要：{smp['log']}")

    md_path = os.path.join(out_dir, f"neural_fun_eval_{label}.md")
    with open(md_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[neural_fun_critic] 报告已生成 -> {md_path}")
    return md_path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=["train", "eval"], required=True)
    ap.add_argument("--shards-glob", required=True)
    ap.add_argument("--model-in", default="models/neural_fun_critic.pt")
    ap.add_argument("--model-out", default="models/neural_fun_critic.pt")
    ap.add_argument("--label", required=True)
    ap.add_argument("--out-dir", default="docs/data_tables")
    ap.add_argument("--epochs", type=int, default=24)
    args = ap.parse_args()

    records, n_shards = load_trajectories(args.shards_glob)
    print(f"[neural_fun_critic] 共加载 {len(records)} 条战斗轨迹（来自 {n_shards} 分片）")

    train_metrics = {}
    if args.mode == "train":
        exp_net = fit_and_attach_rpe(records, exp_net=None, train_exp=True)
        critic, train_metrics = train_critic(records, epochs=args.epochs)
        os.makedirs(os.path.dirname(args.model_out) or ".", exist_ok=True)
        torch.save(
            {
                "exp_net": exp_net.state_dict(),
                "critic": critic.state_dict(),
                "train_metrics": train_metrics,
                "version": "neural_fun_critic_v2",
            },
            args.model_out,
        )
        print(f"[neural_fun_critic] 模型权重已固化保存 -> {args.model_out} | {train_metrics}")
    else:
        ckpt = torch.load(args.model_in, map_location="cpu", weights_only=False)
        exp_net = BrainExpectationNet(len(EXP_INPUT_IDXS))
        exp_net.load_state_dict(ckpt["exp_net"])
        critic = TrajectoryFunCritic(step_dim=STEP_DIM, outcome_dim=OUTCOME_DIM, hidden_dim=64)
        critic.load_state_dict(ckpt["critic"])
        train_metrics = ckpt.get("train_metrics", {})
        fit_and_attach_rpe(records, exp_net=exp_net, train_exp=False)

    summary = evaluate_all_cohorts(critic, records)
    md_path = write_report(args.out_dir, args.label, args.mode, n_shards, train_metrics, summary)
    with open(md_path, "r", encoding="utf-8") as f:
        print(f.read()[:4500])


if __name__ == "__main__":
    main()
