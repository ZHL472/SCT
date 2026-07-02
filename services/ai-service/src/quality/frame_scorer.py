# -*- coding: utf-8 -*-
"""
无参考帧质量评分 (rule-based, NOT neural)
Q_final = w_s·Sharpness + w_e·Exposure - w_m·I(MotionBlur)
"""
import cv2
import numpy as np
from dataclasses import dataclass


@dataclass
class QualityWeights:
    sharpness: float = 0.45
    exposure: float = 0.35
    motion_blur: float = 0.20


def laplacian_sharpness(frame_gray: np.ndarray) -> float:
    """Var(∇²f) 归一化到 [0,1]"""
    lap = cv2.Laplacian(frame_gray, cv2.CV_64F)
    var = lap.var()
    # 经验归一化: scenic footage var 通常在 [5, 800]
    return min(var / 800.0, 1.0)


def exposure_score(frame_gray: np.ndarray) -> float:
    """1 - |μ(f) - 128| / 128"""
    mu = frame_gray.mean()
    return 1.0 - abs(mu - 128.0) / 128.0


def detect_motion_blur(prev_gray: np.ndarray, curr_gray: np.ndarray,
                       tau: float = 12.0) -> bool:
    """基于Farneback光流的运动模糊检测"""
    flow = cv2.calcOpticalFlowFarneback(
        prev_gray, curr_gray, None,
        pyr_scale=0.5, levels=3, winsize=15,
        iterations=3, poly_n=5, poly_sigma=1.2, flags=0
    )
    mag, _ = cv2.cartToPolar(flow[..., 0], flow[..., 1])
    return float(np.mean(mag)) > tau


def score_frame(frame_bgr: np.ndarray, prev_gray: np.ndarray = None,
                weights: QualityWeights = None) -> float:
    if weights is None:
        weights = QualityWeights()

    gray = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2GRAY)
    s = laplacian_sharpness(gray)
    e = exposure_score(gray)
    m = 0.0
    if prev_gray is not None:
        m = 1.0 if detect_motion_blur(prev_gray, gray) else 0.0

    q = weights.sharpness * s + weights.exposure * e - weights.motion_blur * m
    return max(0.0, min(1.0, q))
