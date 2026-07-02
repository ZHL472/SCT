# -*- coding: utf-8 -*-
import numpy as np
import pytest
from src.quality.frame_scorer import (
    laplacian_sharpness, exposure_score, score_frame, QualityWeights
)


def _make_gray(mean_val, noise_std=10):
    rng = np.random.RandomState(42)
    img = rng.normal(mean_val, noise_std, (480, 640)).clip(0, 255).astype(np.uint8)
    return img


def test_sharpness_high_detail():
    img = np.zeros((100, 100), dtype=np.uint8)
    img[::2, :] = 255  # 高频条纹
    s = laplacian_sharpness(img)
    assert s > 0.5


def test_sharpness_flat():
    img = np.full((100, 100), 128, dtype=np.uint8)
    s = laplacian_sharpness(img)
    assert s < 0.01


def test_exposure_optimal():
    img = _make_gray(128, noise_std=5)
    e = exposure_score(img)
    assert e > 0.9


def test_exposure_overexposed():
    img = _make_gray(240, noise_std=5)
    e = exposure_score(img)
    assert e < 0.2


def test_score_frame_shape():
    frame = np.random.randint(0, 255, (480, 640, 3), dtype=np.uint8)
    q = score_frame(frame)
    assert 0.0 <= q <= 1.0
