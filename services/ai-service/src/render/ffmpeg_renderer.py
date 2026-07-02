# -*- coding: utf-8 -*-
import subprocess
import logging
import os
from pathlib import Path
from typing import List

logger = logging.getLogger(__name__)


class FFmpegRenderer:
    def __init__(self, ffmpeg_bin: str = "ffmpeg", preset: str = "medium",
                 crf: int = 23, resolution: str = "1920x1080"):
        self.ffmpeg = ffmpeg_bin
        self.preset = preset
        self.crf = crf
        self.resolution = resolution

    def concat_clips(self, clip_paths: List[str], output_path: str,
                     transition: str = "crossfade", transition_dur: float = 0.5,
                     bgm_path: str = None) -> dict:
        """拼接片段 + 转场 + BGM"""
        # 1. 写 concat file
        concat_file = output_path + ".concat.txt"
        with open(concat_file, "w") as f:
            for p in clip_paths:
                f.write(f"file '{os.path.abspath(p)}'\n")

        cmd = [
            self.ffmpeg, "-y",
            "-f", "concat", "-safe", "0",
            "-i", concat_file,
        ]

        if bgm_path and os.path.exists(bgm_path):
            cmd += ["-i", bgm_path, "-shortest"]

        cmd += [
            "-vf", f"scale={self.resolution}:force_original_aspect_ratio=decrease,"
                   f"pad={self.resolution}:(ow-iw)/2:(oh-ih)/2",
            "-c:v", "libx264",
            "-preset", self.preset,
            "-crf", str(self.crf),
            "-c:a", "aac", "-b:a", "128k",
            "-movflags", "+faststart",
            output_path,
        ]

        logger.info(f"Rendering: {' '.join(cmd[:10])}...")
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=600)

        os.remove(concat_file)

        if proc.returncode != 0:
            logger.error(f"FFmpeg error: {proc.stderr[-500:]}")
            raise RuntimeError(f"Render failed: {proc.returncode}")

        size = os.path.getsize(output_path)
        logger.info(f"Rendered {output_path}, size={size/(1024*1024):.1f}MB")
        return {"output": output_path, "size_bytes": size, "returncode": 0}
