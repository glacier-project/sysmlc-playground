from __future__ import annotations

from dataclasses import dataclass

@dataclass
class AuthResult:
    code: int = None

@dataclass
class SessionReport:
    energy: float = None
    sessions: int = None
