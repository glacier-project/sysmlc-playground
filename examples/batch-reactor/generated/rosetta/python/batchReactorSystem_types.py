from __future__ import annotations

from dataclasses import dataclass

@dataclass
class Abort:
    pass

@dataclass
class BatchDone:
    count: int = None

@dataclass
class PressureReading:
    bar: float = None

@dataclass
class StartRecipe:
    pass
