from __future__ import annotations

from dataclasses import dataclass

@dataclass
class AngleReading:
    theta: float = None
    d_theta: float = None
    phi: float = None
    d_phi: float = None

@dataclass
class Balanced:
    pass

@dataclass
class Control:
    u: float = None

@dataclass
class PendulumState:
    theta: float = -3.14159
    d_theta: float = 0.0
    phi: float = 0.0
    d_phi: float = 0.0
