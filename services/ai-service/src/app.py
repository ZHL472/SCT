# -*- coding: utf-8 -*-
from flask import Flask, request, jsonify
import logging
import yaml
from pathlib import Path

logger = logging.getLogger(__name__)


def create_app():
    app = Flask(__name__)

    conf_path = Path(__file__).parent.parent / "conf" / "pipeline.yaml"
    with open(conf_path) as f:
        config = yaml.safe_load(f)
    app.config["PIPELINE"] = config

    @app.route("/health", methods=["GET"])
    def health():
        return jsonify({"status": "ok"})

    @app.route("/api/ai/process", methods=["POST"])
    def process_order():
        data = request.get_json()
        order_id = data.get("orderId")
        raw_keys = data.get("rawFileKeys", [])
        template_id = data.get("templateId")

        if not order_id or not raw_keys:
            return jsonify({"code": 400, "msg": "missing params"}), 400

        # 异步提交到处理队列
        from .pipeline.runner import PipelineContext
        ctx = PipelineContext(
            order_id=str(order_id),
            raw_dir=Path(f"/tmp/raw/{order_id}"),
            output_dir=Path(f"/tmp/output/{order_id}"),
            template_id=template_id,
        )
        # TODO: submit to celery/thread pool
        logger.info(f"Queued processing for order {order_id}")
        return jsonify({"code": 0, "msg": "queued", "data": {"orderId": order_id}})

    return app
