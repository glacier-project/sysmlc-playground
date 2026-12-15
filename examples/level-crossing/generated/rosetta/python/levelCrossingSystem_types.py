from __future__ import annotations

from dataclasses import dataclass

@dataclass
class BarrierFault:
    severity: int = None

@dataclass
class Reopened:
    pass

@dataclass
class Reset:
    pass

@dataclass
class TrainApproaching:
    pass

@dataclass
class TrainPassed:
    pass
