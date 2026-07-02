# -*- coding: utf-8 -*-
"""
基于预训练视觉编码器的语义匹配
Sim(c, t) = v_c · v_t / (||v_c|| · ||v_t||)
"""
import numpy as np
import logging
from typing import List, Tuple
from scipy.optimize import linear_sum_assignment

logger = logging.getLogger(__name__)


class SemanticMatcher:
    def __init__(self, encoder, device="cuda:0"):
        self.encoder = encoder
        self.device = device

    def compute_similarity_matrix(self, clips: List[np.ndarray],
                                   slot_refs: List[np.ndarray]) -> np.ndarray:
        clip_vecs = np.stack([self.encoder.encode(c) for c in clips])
        slot_vecs = np.stack([self.encoder.encode(s) for s in slot_refs])

        # cosine similarity
        clip_norm = clip_vecs / (np.linalg.norm(clip_vecs, axis=1, keepdims=True) + 1e-8)
        slot_norm = slot_vecs / (np.linalg.norm(slot_vecs, axis=1, keepdims=True) + 1e-8)
        sim = clip_norm @ slot_norm.T
        return sim

    def match(self, clips: List[np.ndarray], slot_refs: List[np.ndarray],
              durations: List[float] = None,
              max_total_duration: float = None) -> List[Tuple[int, int, float]]:
        """
        max Σ Sim(c_{π(k)}, t_k)  s.t. π injective, Σ Duration ≤ T_max
        使用匈牙利算法求解（忽略duration约束时最优；有约束时近似）
        """
        sim = self.compute_similarity_matrix(clips, slot_refs)
        cost = -sim  # hungarian minimizes
        row_ind, col_ind = linear_sum_assignment(cost)

        assignments = []
        total_dur = 0.0
        for r, c in zip(row_ind, col_ind):
            score = sim[r, c]
            if durations and max_total_duration:
                if total_dur + durations[r] > max_total_duration:
                    continue
                total_dur += durations[r]
            assignments.append((int(r), int(c), float(score)))

        assignments.sort(key=lambda x: x[1])
        logger.info(f"Matched {len(assignments)} clips to {len(slot_refs)} slots, "
                     f"avg_sim={np.mean([a[2] for a in assignments]):.4f}")
        return assignments
