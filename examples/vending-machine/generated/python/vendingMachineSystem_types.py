from __future__ import annotations

from enum import Enum
class Product(Enum):
    cola = "cola"
    water = "water"

from dataclasses import dataclass

@dataclass
class Coin:
    value: int = None

@dataclass
class Dispensed:
    product: object = None
    change: int = None

@dataclass
class Selection:
    product: object = None
