# -*- coding: utf-8 -*-
import cv2
import logging
from pathlib import Path
from typing import List, Tuple
from .frame_scorer import score_frame, QualityWeights

logger = logging.getLogger(__name__)


def filter_video(video_path: str, threshold: float = 0.45,
                 sample_interval: int = 5,
                 weights: QualityWeights = None) -> Tuple[List[dict], dict]:
    """
    对视频逐帧采样打分，返回合格帧区间和统计信息
    """
    cap = cv2.VideoCapture(video_path)
    if not cap.isOpened():
        raise IOError(f"Cannot open video: {video_path}")

    fps = cap.get(cv2.CAP_PROP_FPS)
    total = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
    step = max(1, int(fps * sample_interval / 30))

    scores = []
    prev_gray = None
    idx = 0

    while True:
        ret, frame = cap.read()
        if not ret:
            break
        if idx % step == 0:
            q = score_frame(frame, prev_gray, weights)
            scores.append({"frame_idx": idx, "time_s": idx / fps, "score": q})
            prev_gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        idx += 1

    cap.release()

    passed = [s for s in scores if s["score"] >= threshold]
    rejected = len(scores) - len(passed)
    stats = {
        "total_sampled": len(scores),
        "passed": len(passed),
        "rejected": rejected,
        "reject_rate": rejected / max(len(scores), 1),
        "mean_score": sum(s["score"] for s in scores) / max(len(scores), 1),
    }
    logger.info(f"Filtered {video_path}: {stats}")
    return passed, stats
