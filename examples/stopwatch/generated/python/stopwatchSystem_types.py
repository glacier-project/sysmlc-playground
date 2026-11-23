from __future__ import annotations

from dataclasses import dataclass

@dataclass
class ResetCmd:
    pass

@dataclass
class StartCmd:
    pass

@dataclass
class StopCmd:
    pass

@dataclass
class Stopped:
    pass
