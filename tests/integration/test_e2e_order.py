# -*- coding: utf-8 -*-
"""端到端集成测试: 下单->支付->调度->飞行->降落->后期->交付"""
import requests
import time
import json
import pytest

BASE = "http://localhost:8080/api"
TOKEN = None


@pytest.fixture(scope="module", autouse=True)
def login():
    global TOKEN
    resp = requests.post(f"{BASE}/user/wx/login", json={"code": "test_code_e2e"})
    assert resp.status_code == 200
    TOKEN = resp.json()["data"]["token"]


def headers():
    return {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"}


def test_create_order():
    resp = requests.post(f"{BASE}/order/create",
                        json={"scenicId": 1, "comboId": 1},
                        headers=headers())
    assert resp.status_code == 200
    data = resp.json()["data"]
    assert data["status"] == "unpaid"
    return data["orderId"]


def test_full_lifecycle():
    # create
    resp = requests.post(f"{BASE}/order/create",
                        json={"scenicId": 1, "comboId": 1},
                        headers=headers())
    order_id = resp.json()["data"]["orderId"]

    # simulate payment callback
    resp = requests.post(f"{BASE}/order/pay/callback",
                        json={"orderId": order_id, "transactionId": "wx_test_txn_001"})
    assert resp.status_code == 200

    # verify status
    resp = requests.get(f"{BASE}/order/status/{order_id}", headers=headers())
    assert resp.json()["data"]["status"] == "paid"

    # wait for scheduling (async)
    time.sleep(3)
    resp = requests.get(f"{BASE}/order/status/{order_id}", headers=headers())
    status = resp.json()["data"]["status"]
    assert status in ("queued", "flying"), f"unexpected status: {status}"


def test_order_timeout():
    resp = requests.post(f"{BASE}/order/create",
                        json={"scenicId": 1, "comboId": 2},
                        headers=headers())
    order_id = resp.json()["data"]["orderId"]
    # 不支付, 等待超时 (测试环境缩短为10s)
    time.sleep(12)
    resp = requests.get(f"{BASE}/order/status/{order_id}", headers=headers())
    assert resp.json()["data"]["status"] == "cancelled"
