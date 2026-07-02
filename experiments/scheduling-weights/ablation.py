# -*- coding: utf-8 -*-
"""Ablation: drop one sub-score at a time and measure assignment quality."""
import itertools, json, statistics
from pathlib import Path

WEIGHTS_DEFAULT = (0.4, 0.35, 0.25)
FLEET = json.loads((Path(__file__).parent / 'fleet_snapshot.json').read_text())
ORDERS = json.loads((Path(__file__).parent / 'orders_sample.json').read_text())

def score(o, d, w):
    bat = max(0, (d['battery'] - 30) / 70)
    import math
    dist = math.exp(-0.01 * d['dist_to_order'])
    rel = d['success_rate'] * 0.8 + (1 if d['hb_ok'] else 0) * 0.2
    return w[0]*bat + w[1]*dist + w[2]*rel

def run_scenario(label, w):
    assignments = []
    for o in ORDERS:
        best = max(FLEET, key=lambda d: score(o, d, w))
        assignments.append({'order': o['id'], 'drone': best['sn'], 'score': score(o, best, w)})
    avg = statistics.mean(a['score'] for a in assignments)
    print(f"{label:30s}  avg_score={avg:.4f}  n={len(assignments)}")
    return avg

if __name__ == '__main__':
    run_scenario('baseline (0.40/0.35/0.25)', WEIGHTS_DEFAULT)
    run_scenario('no-battery (0.00/0.60/0.40)', (0.0, 0.6, 0.4))
    run_scenario('no-distance (0.55/0.00/0.45)', (0.55, 0.0, 0.45))
    run_scenario('no-reliability (0.55/0.45/0.00)', (0.55, 0.45, 0.0))
    run_scenario('equal (0.33/0.33/0.34)', (0.33, 0.33, 0.34))
