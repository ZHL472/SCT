# -*- coding: utf-8 -*-
import logging
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Optional

from .stage import PipelineStage

logger = logging.getLogger(__name__)


@dataclass
class PipelineContext:
    order_id: str
    raw_dir: Path
    output_dir: Path
    template_id: Optional[str] = None
    quality_threshold: float = 0.45
    max_duration: int = 120  # seconds


class ProductionPipeline:
    """
    Ingest -> Filter -> Edit -> Render
    四阶段全自动后期管线
    """

    def __init__(self, ingest, quality_filter, editor, renderer):
        self._stages = [
            ("ingest", ingest),
            ("filter", quality_filter),
            ("edit", editor),
            ("render", renderer),
        ]

    def run(self, ctx: PipelineContext) -> dict:
        t0 = time.monotonic()
        result = {"order_id": ctx.order_id, "stages": {}}
        payload = {"ctx": ctx}

        for name, stage in self._stages:
            ts = time.monotonic()
            try:
                payload = stage.execute(payload)
                elapsed = time.monotonic() - ts
                result["stages"][name] = {
                    "status": "ok",
                    "elapsed_ms": round(elapsed * 1000, 1),
                }
                logger.info(f"[{ctx.order_id}] stage={name} done in {elapsed:.2f}s")
            except Exception as e:
                elapsed = time.monotonic() - ts
                result["stages"][name] = {
                    "status": "error",
                    "elapsed_ms": round(elapsed * 1000, 1),
                    "error": str(e),
                }
                logger.exception(f"[{ctx.order_id}] stage={name} failed")
                result["success"] = False
                result["total_ms"] = round((time.monotonic() - t0) * 1000, 1)
                return result

        result["success"] = True
        result["total_ms"] = round((time.monotonic() - t0) * 1000, 1)
        result["output_path"] = str(payload.get("output_path", ""))
        return result
