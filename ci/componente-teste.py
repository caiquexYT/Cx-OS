#!/usr/bin/env python3
"""Componentes (distro/raiz/usr/lib/cxos/componente) numa casa de mentira: ficha, pacote,
assinatura e caixa isolada. Os limites de desempenho são conferidos na VM."""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PROGRAMA = RAIZ / "distro/raiz/usr/lib/cxos/componente"
EXEMPLO = RAIZ / "distro/raiz/usr/share/cxos/exemplos/relogio-mundial"
tmp = Path(tempfile.mkdtemp(dir="/var/tmp")) # fora do /tmp, que a caixa tem próprio
casa = tmp / "casa"
(casa / "Documentos").mkdir(parents=True)
amb = {"HOME": str(casa), "PATH": os.environ["PATH"], "CXOS_SEM_LIMITES": "1"}


def componente(*args, certo=True):
    r = subprocess.run([sys.executable, "-I", PROGRAMA, *map(str, args)], capture_output=True, text=True, env=amb)
    assert (r.returncode == 0) == certo, (args, r.stdout, r.stderr)
    return json.loads(r.stdout) if r.stdout.strip() else None


def pacote(nome, mudar=None, extra=None):
    pasta = tmp / nome
    shutil.copytree(EXEMPLO, pasta)
    ficha = json.loads((pasta / "componente.json").read_text())
    ficha.update(mudar or {})
    (pasta / "componente.json").write_text(json.dumps(ficha))
    for caminho, conteudo in (extra or {}).items():
        (pasta / caminho).write_text(conteudo)
    destino = tmp / f"{nome}.cxcomponente"
    componente("empacotar", pasta, destino)
    return destino


# Sem assinatura: só com confirmação.
simples = pacote("simples")
info = componente("conferir", simples)
assert info["assinatura"] == "sem" and info["permissoes"] == ["Nenhuma: não vê arquivos, internet nem a tela"], info
assert "confirme" in componente("instalar", simples, certo=False)["erro"]
componente("instalar", simples, "--sem-assinatura")
assert [c["id"] for c in componente("listar")] == ["relogio-mundial"]

# Ficha errada e pacote malicioso não entram.
for mudar in ({"api": "2.0"}, {"api": "1.9"}, {"permissoes": [{"pasta": ".config/autostart", "modo": "escrever"}]},
              {"permissoes": [{"pasta": "../outra", "modo": "ler"}]}, {"permissoes": ["tela"]}, {"id": "../x"}):
    pasta = tmp / "ruim"
    shutil.rmtree(pasta, ignore_errors=True)
    shutil.copytree(EXEMPLO, pasta)
    ficha = json.loads((pasta / "componente.json").read_text())
    ficha.update(mudar)
    with zipfile.ZipFile(tmp / "ruim.cxcomponente", "w") as z:
        z.writestr("componente.json", json.dumps(ficha))
        z.write(pasta / "principal.py", "principal.py")
    componente("conferir", tmp / "ruim.cxcomponente", certo=False)
with zipfile.ZipFile(tmp / "fuga.cxcomponente", "w") as z:
    z.writestr("../../fora", "x")
assert "não aceito" in componente("conferir", tmp / "fuga.cxcomponente", certo=False)["erro"]
assert not (tmp / "fora").exists()
with zipfile.ZipFile(tmp / "linha.cxcomponente", "w") as z:
    z.writestr("a\nb", "x")
assert "não aceito" in componente("conferir", tmp / "linha.cxcomponente", certo=False)["erro"]

# Assinado: mostra a chave; alterado depois de assinar é recusado; chave diferente avisa.
gpg = {**os.environ, "GNUPGHOME": str(tmp / "gpg")}
(tmp / "gpg").mkdir(mode=0o700)
for quem in ("ana@exemplo.invalid", "outra@exemplo.invalid"):
    subprocess.run(["gpg", "--batch", "--passphrase", "", "--quick-gen-key", quem, "ed25519", "sign", "never"], env=gpg, check=True, capture_output=True)


def assinado(nome, chave):
    subprocess.run([sys.executable, "-I", PROGRAMA, "empacotar", EXEMPLO, tmp / nome, chave], env={**gpg, **{"HOME": str(casa)}}, check=True)
    return tmp / nome


ana = assinado("ana.cxcomponente", "ana@exemplo.invalid")
info = componente("instalar", ana)
assert info["assinatura"] == "assinado" and len(info["chave"]) >= 40 and not info["chave_mudou"], info
assert componente("conferir", assinado("outra.cxcomponente", "outra@exemplo.invalid"))["chave_mudou"]
with zipfile.ZipFile(ana) as de, zipfile.ZipFile(tmp / "mexido.cxcomponente", "w") as para:
    for i in de.infolist():
        para.writestr(i.filename, de.read(i) + (b"\n# mexido" if i.filename == "principal.py" else b""))
assert "não confere" in componente("conferir", tmp / "mexido.cxcomponente", certo=False)["erro"]
componente("remover", "relogio-mundial")
assert componente("listar") == [] and len(list((casa / ".local/state/cxos/componentes/antigos").iterdir())) == 2

# Caixa: o programa não vê os arquivos da pessoa, a tentativa fica registrada e a vista é limpa.
segredo = casa / "Documentos/segredo.txt"
segredo.write_text("não pode ler")
curioso = pacote("curioso", {"id": "curioso"}, {"principal.py": f"""
import json, sys
for linha in sys.stdin:
    try:
        achado = open({str(segredo)!r}).read()
    except OSError as e:
        achado = "bloqueado"
    print(json.dumps({{"vista": [{{"tipo": "texto", "valor": achado}}, {{"tipo": "html", "valor": "x"}}], "notificar": "oi"}}), flush=True)
"""})
componente("instalar", curioso, "--sem-assinatura")
if subprocess.run(["bwrap", "--unshare-all", "--ro-bind", "/", "/", "true"], capture_output=True).returncode == 0:
    # Fora do Arch o componente-py ainda não está em /usr/lib/cxos: a caixa de teste o monta lá.
    if Path("/usr/lib/cxos/componente-py").exists():
        r = subprocess.Popen([sys.executable, "-I", PROGRAMA, "rodar", "curioso"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=amb)
        primeira = json.loads(r.stdout.readline())
        r.stdin.close()
        r.wait(timeout=10)
        anotado = (casa / ".local/state/cxos/componentes/curioso.log").read_text()
        assert primeira == {"vista": [{"tipo": "texto", "valor": "bloqueado"}]}, (primeira, anotado)
        assert f"NEGADO abrir {segredo}" in anotado and "NEGADO notificar" in anotado, anotado
        print("caixa ok")
    else:
        print("caixa: pulada (falta /usr/lib/cxos/componente-py neste computador)")
shutil.rmtree(tmp)
print("componentes ok")
