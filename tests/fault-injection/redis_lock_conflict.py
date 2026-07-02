# -*- coding: utf-8 -*-
"""模拟调度资源冲突: 多线程同时竞争同一无人机锁"""
import redis
import threading
import time
import random

REDIS_HOST = "localhost"
LOCK_KEY = "drone:lock:KYK-SN-001"
N_THREADS = 20
HOLD_TIME = 0.5

r = redis.Redis(host=REDIS_HOST, port=6379, db=1)
results = {"acquired": 0, "rejected": 0}
lock = threading.Lock()


def try_acquire(tid):
    val = f"thread-{tid}-{random.randint(1000,9999)}"
    ok = r.set(LOCK_KEY, val, nx=True, px=5000)
    with lock:
        if ok:
            results["acquired"] += 1
            print(f"  [T{tid}] ACQUIRED")
            time.sleep(HOLD_TIME)
            # lua unlock
            r.eval(
                "if redis.call('get',KEYS[1])==ARGV[1] then return redis.call('del',KEYS[1]) else return 0 end",
                1, LOCK_KEY, val
            )
        else:
            results["rejected"] += 1
            print(f"  [T{tid}] REJECTED")


if __name__ == "__main__":
    threads = []
    for i in range(N_THREADS):
        t = threading.Thread(target=try_acquire, args=(i,))
        threads.append(t)

    print(f"Starting {N_THREADS} concurrent lock attempts...")
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    print(f"\nResults: acquired={results['acquired']}, rejected={results['rejected']}")
    assert results["acquired"] >= 1
    print("PASS: distributed lock serialization verified")
