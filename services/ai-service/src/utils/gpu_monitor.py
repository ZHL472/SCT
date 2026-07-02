# -*- coding: utf-8 -*-
"""Lightweight GPU utilization monitor for pipeline scheduling."""
import subprocess, json, re, time, threading

_cache = {'ts': 0, 'data': []}
_lock = threading.Lock()
_TTL = 2.0

def _query_nvidia_smi():
    try:
        out = subprocess.check_output(
            ['nvidia-smi', '--query-gpu=index,memory.used,memory.total,utilization.gpu',
             '--format=csv,nounits,noheader'], timeout=5, text=True)
        gpus = []
        for line in out.strip().split('\n'):
            idx, mem_used, mem_total, util = [x.strip() for x in line.split(',')]
            gpus.append({
                'index': int(idx),
                'mem_used_mb': int(mem_used),
                'mem_total_mb': int(mem_total),
                'util_pct': int(util)
            })
        return gpus
    except Exception:
        return []

def get_gpu_stats(force=False):
    with _lock:
        now = time.monotonic()
        if not force and (now - _cache['ts']) < _TTL and _cache['data']:
            return _cache['data']
        data = _query_nvidia_smi()
        _cache['ts'] = now
        _cache['data'] = data
        return data

def pick_free_gpu(min_free_mb=2048):
    stats = get_gpu_stats()
    candidates = [g for g in stats if (g['mem_total_mb'] - g['mem_used_mb']) >= min_free_mb]
    if not candidates:
        return None
    return min(candidates, key=lambda g: g['util_pct'])['index']
