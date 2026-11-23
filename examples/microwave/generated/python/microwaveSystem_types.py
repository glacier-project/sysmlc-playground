from __future__ import annotations

from dataclasses import dataclass

@dataclass
class DoorOpen:
    pass

@dataclass
class Finished:
    pass

@dataclass
class PauseCmd:
    pass

@dataclass
class ResumeCmd:
    pass

@dataclass
class StartCmd:
    pass
