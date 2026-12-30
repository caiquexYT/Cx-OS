"""Exemplo de componente do Cx OS (API 1.0): a hora de outra cidade na barra.

Uma linha JSON chega por evento; a resposta é a lista de peças a desenhar."""
import json
import sys
from datetime import datetime, timedelta, timezone

# Fuso fixo, sem horário de verão: o bastante para o exemplo.
CIDADES = [("Tóquio", 9), ("Londres", 0), ("Nova York", -5)]
escolhida = 0

for linha in sys.stdin:
    evento = json.loads(linha)
    if evento.get("evento") == "clique":
        escolhida = (escolhida + 1) % len(CIDADES)
    nome, fuso = CIDADES[escolhida]
    hora = datetime.now(timezone(timedelta(hours=fuso))).strftime("%H:%M")
    print(json.dumps({"vista": [{"tipo": "simbolo", "nome": "public"}, {"tipo": "botao", "id": "trocar", "texto": f"{nome} {hora}"}]}), flush=True)
