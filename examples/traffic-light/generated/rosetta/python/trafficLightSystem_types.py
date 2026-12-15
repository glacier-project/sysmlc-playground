from __future__ import annotations

from enum import Enum
class LightColor(Enum):
    red = "red"
    green = "green"
    yellow = "yellow"

from dataclasses import dataclass

@dataclass
class PedestrianRequest:
    pass

@dataclass
class WalkOn:
    pass
