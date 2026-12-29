#!/usr/bin/env python3
"""A conta do consumo por programa (N-09): python3 -I ci/consumo-teste.py."""
import importlib.util
import os
from importlib.machinery import SourceFileLoader

aqui = os.path.dirname(os.path.abspath(__file__))
carga = SourceFileLoader("consumo", f"{aqui}/../distro/raiz/usr/lib/cxos/consumo")
c = importlib.util.module_from_spec(importlib.util.spec_from_loader("consumo", carga))
carga.exec_module(c)
t = c.TIQUES

e = c.somar({}, {"1:5": ("a", 100 * t)}, "2026-12-20")
assert e["dias"] == {}  # a primeira amostra só marca o ponto de partida
e = c.somar(e, {"1:5": ("a", 103 * t), "2:9": ("b", 2 * t)}, "2026-12-20")
assert e["dias"] == {"2026-12-20": {"a": 3.0, "b": 2.0}}, e["dias"]  # processo novo conta inteiro
e = c.somar(e, {"1:5": ("a", 104 * t)}, "2026-12-26")
assert set(e["dias"]) == {"2026-12-20", "2026-12-26"}
e = c.somar(e, {"1:5": ("a", 104 * t)}, "2026-12-27")
assert "2026-12-20" not in e["dias"]  # mais velho que 7 dias sai
print("PASSOU: a soma por dia e os 7 dias")
