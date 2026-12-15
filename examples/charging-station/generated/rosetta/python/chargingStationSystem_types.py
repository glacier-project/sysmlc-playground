from __future__ import annotations

from dataclasses import dataclass

@dataclass
class AuthResult:
    code: int = None

@dataclass
class PlugIn:
    pass

@dataclass
class Reset:
    pass

@dataclass
class SessionReport:
    energy: float = None
    sessions: int = None

@dataclass
class StopRequest:
    pass
