from __future__ import annotations

from enum import Enum
class CellStatus(Enum):
    offline = "offline"
    standby = "standby"
    running = "running"
    recovering = "recovering"
    failed = "failed"

from dataclasses import dataclass

@dataclass
class BatchReport:
    pieces: int = None
    wear: float = None

@dataclass
class DoorClosed:
    pass

@dataclass
class DoorOpened:
    pass

@dataclass
class EStop:
    pass

@dataclass
class PowerOn:
    pass

@dataclass
class Reset:
    pass

@dataclass
class Shutdown:
    pass

@dataclass
class StartBatch:
    pass

@dataclass
class ToolChanged:
    pass

@dataclass
class VibrationSpike:
    level: int = None
