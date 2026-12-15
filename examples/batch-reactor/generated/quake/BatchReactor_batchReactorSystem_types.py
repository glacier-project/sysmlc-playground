from __future__ import annotations

from dataclasses import dataclass

@dataclass
class BatchDone:
    count: int = None
