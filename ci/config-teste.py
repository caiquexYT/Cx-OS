#!/usr/bin/env python3
"""Histórico, desfazer, restaurar e migração (distro/raiz/usr/lib/cxos/config), numa casa de mentira."""
import json
import os
import pathlib
import random
import shutil
import subprocess
import sys
import tempfile

RAIZ = pathlib.Path(__file__).resolve().parent.parent
CONFIG = RAIZ / "distro/raiz/usr/lib/cxos/config"
casa = pathlib.Path(tempfile.mkdtemp())
usuario = casa / ".config/cxos/usuario"
ajustes = usuario / "ajustes.json"


def config(*args, entrada=None):
    return subprocess.run([sys.executable, "-I", CONFIG, *args], input=entrada, capture_output=True, check=True,
                          env={**os.environ, "HOME": str(casa), "XDG_CONFIG_HOME": "", "XDG_STATE_HOME": ""}).stdout.decode()


def gravar(mudancas, motivo="teste", arquivo="ajustes.json"):
    texto = (json.dumps({"formato": 2, "mudancas": mudancas}, sort_keys=True, indent=2, ensure_ascii=False) + "\n").encode()
    config("gravar", arquivo, motivo, entrada=texto)


# Migração do formato 1: só o que difere do padrão da 1.1 fica; o arquivo antigo continua lá.
padroes = json.loads((RAIZ / "distro/raiz/usr/lib/cxos/padroes-1.json").read_text())
velho = dict(padroes, destaque="#3a6ea8", textoEscala=1.0, sombras=True, notas="comprar pão",
             modelos=[{"id": "m1", "nome": "Meu", "valores": {}}])
(casa / ".config/cxos").mkdir(parents=True)
antigo = json.dumps(velho)
(casa / ".config/cxos/ajustes.json").write_text(antigo)
config("migrar")
assert json.loads(ajustes.read_text()) == {"formato": 2, "mudancas": {"destaque": "#3a6ea8", "sombras": True}}
assert (usuario / "notas.txt").read_text() == "comprar pão"
assert json.loads((usuario / "modelos.json").read_text())[0]["id"] == "m1"
assert (casa / ".config/cxos/ajustes.json").read_text() == antigo
config("migrar")  # de novo não muda nada
assert json.loads(config("listar")) == []
# Apagado à mão, o arquivo antigo não volta: é o padrão, e o desfazer traz o que havia.
ajustes.unlink()
config("migrar")
assert json.loads(ajustes.read_text())["mudancas"] == {}
config("desfazer")
assert json.loads(ajustes.read_text())["mudancas"]["destaque"] == "#3a6ea8"

# Cem mudanças aleatórias e "restaurar tudo": volta byte a byte ao estado inicial (de fábrica).
config("zerar")
inicial = ajustes.read_bytes()
random.seed(1)
for i in range(100):
    mudancas = {c: random.random() for c in random.sample(sorted(padroes), 3)}
    gravar(mudancas, f"mudança {i}")
    if i % 25 == 0:
        config("gravar", "tema.json", "tema", entrada=b'{"raio": {"janela": %d}}' % i)
config("zerar")
assert ajustes.read_bytes() == inicial
assert not (usuario / "tema.json").exists()
assert not (usuario / "hypr.lua").exists()

# Desfazer volta uma mudança por vez, inclusive o "restaurar tudo" inteiro de uma vez.
assert config("desfazer").startswith("Desfeito: Restaurar tudo")
assert (usuario / "tema.json").read_bytes() == b'{"raio": {"janela": 75}}'
config("zerar")
gravar({"tema": "claro"}, "um")
um = ajustes.read_bytes()
gravar({"tema": "escuro"}, "dois")
assert config("desfazer").strip() == "Desfeito: dois"
assert ajustes.read_bytes() == um
assert config("desfazer").strip() == "Desfeito: um"
assert ajustes.read_bytes() == inicial

# Voltar a um ponto; e o que estava no arquivo sem ter sido aceito não se perde.
gravar({"a": 1}, "ponto a")
gravar({"a": 2}, "ponto b")
ponto_b = next(e for e in json.loads(config("listar")) if e["motivo"] == "ponto b")
ajustes.write_text("escrito à mão, com erro")
config("voltar", ponto_b["id"])
assert json.loads(ajustes.read_text())["mudancas"] == {"a": 1}
assert any(p.read_text() == "escrito à mão, com erro" for p in (casa / ".local/state/cxos/recusados").iterdir())

# Edição à mão aceita entra no histórico.
ajustes.write_text('{"formato": 2, "mudancas": {"a": 3}}')
config("aceitar", "ajustes.json", "Editado no arquivo")
assert config("desfazer").strip() == "Desfeito: Editado no arquivo"
assert json.loads(ajustes.read_text())["mudancas"] == {"a": 1}

# Modo seguro: guarda o arquivo problemático; "voltar" traz a última que funcionou; "padrão" zera.
config("seguro", "boa")
gravar({"bloqueioMensagem": "TRAVAR"}, "quebra")
guardado = pathlib.Path(config("seguro", "guardar").strip())
assert "TRAVAR" in (guardado / "ajustes.json").read_text()
config("seguro", "voltar")
assert json.loads(ajustes.read_text())["mudancas"] == {"a": 1}
assert not (casa / ".local/state/cxos/seguro").exists()
config("seguro", "guardar")
config("seguro", "padrao")
assert ajustes.read_bytes() == inicial
assert "TRAVAR" in (guardado / "ajustes.json").read_text()

# Um tema troca dois arquivos de uma vez: um desfazer volta os dois.
antes = ajustes.read_bytes()
novo = '{"formato": 2, "mudancas": {"cantos": "quadrado"}}\n'
config("gravar-varios", "Tema aplicado: teste", entrada=json.dumps({"ajustes.json": novo, "tema.json": '{"raio": {"janela": 4}}\n'}).encode())
assert ajustes.read_text() == novo and (usuario / "tema.json").exists()
config("desfazer")
assert ajustes.read_bytes() == antes and not (usuario / "tema.json").exists()

shutil.rmtree(casa)
print("config ok")
