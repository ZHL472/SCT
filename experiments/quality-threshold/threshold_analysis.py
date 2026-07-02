# -*- coding: utf-8 -*-
"""
质量阈值调参分析
Fig 5(b) frame quality score distribution 数据
"""
import json
import numpy as np

np.random.seed(42)

N_FRAMES = 2000
# 模拟: 正态分布的质量分数, 均值0.55 标准差0.18
scores = np.clip(np.random.normal(0.55, 0.18, N_FRAMES), 0, 1)

thresholds = [0.3, 0.35, 0.4, 0.45, 0.5, 0.55, 0.6]
results = []
for th in thresholds:
    passed = int(np.sum(scores >= th))
    rejected = N_FRAMES - passed
    results.append({
        "threshold": th,
        "passed": passed,
        "rejected": rejected,
        "reject_rate": round(rejected / N_FRAMES, 4),
        "mean_passed_score": round(float(np.mean(scores[scores >= th])), 4),
    })

with open("threshold_results.json", "w") as f:
    json.dump(results, f, indent=2)

for r in results:
    print(f"  τ={r['threshold']:.2f} -> reject {r['reject_rate']*100:.1f}%, "
          f"mean_passed={r['mean_passed_score']:.3f}")

# 选定阈值 0.45 的详细分布
selected = 0.45
before = scores.tolist()
after = scores[scores >= selected].tolist()
with open("distribution_at_045.json", "w") as f:
    json.dump({"before": before, "after": after, "threshold": selected}, f)
print(f"\nSelected τ={selected}: {len(after)}/{N_FRAMES} passed ({len(after)/N_FRAMES*100:.1f}%)")
