#!/usr/bin/env python3
"""A escolha de quem pode ser pausado (N-04), sem Hyprland: rodar com python3 -I ci/congelar-teste.py."""
import importlib.util
import os
from importlib.machinery import SourceFileLoader

aqui = os.path.dirname(os.path.abspath(__file__))
carga = SourceFileLoader("congelar", f"{aqui}/../distro/raiz/usr/lib/cxos/congelar")
c = importlib.util.module_from_spec(importlib.util.spec_from_loader("congelar", carga))
carga.exec_module(c)


def janela(pid, onde, classe="x"):
    return {"pid": pid, "class": classe, "workspace": {"name": onde}}


fora, a_vista = c.minimizados([janela(10, c.GUARDADAS, "Foo"), janela(20, c.GUARDADAS), janela(20, "1"), janela(30, "2"),
                               janela(-1, c.GUARDADAS)])
assert fora == {10: "foo"} and a_vista == {20, 30}, (fora, a_vista)  # quem tem uma janela à vista não pausa
filhos = {10: [11, 30], 11: [12], 30: [31]}
assert sorted(c.arvore(10, a_vista, filhos)) == [10, 11, 12]  # o que ele abriu e está à vista fica de fora
assert c.arvore(10, a_vista | {11}, filhos) == [10]  # o que tem janela própria, mesmo minimizada, cuida de si
feitos = []
m = c.Congelador()
m.devolver = lambda raiz, motivo: feitos.append(raiz) or m.pausados.pop(raiz)
m.pausados = {10: ("u", {"org.gnome.TextEditor", ":1.7"})}
m.chamada("method call time=1 sender=:1.2 -> destination=:1.7 serial=3 path=/x; interface=org.freedesktop.DBus.Properties; member=GetAll")
assert not feitos  # consulta passiva não acorda
m.chamada("method call time=1 sender=:1.2 -> destination=org.gnome.TextEditor serial=4 path=/x; interface=org.freedesktop.Application; member=Activate")
assert feitos == [10]
# o escopo aberto pela interface é usado; se há janela de outro programa nele, não
import io
arquivos = {"/proc/10/cgroup": "0::/user.slice/app.slice/run-r1.scope\n", "/sys/fs/cgroup/g/cgroup.procs": "10\n11\n"}
c.open = lambda p, *a: io.StringIO(arquivos[p])
c.rodar = lambda *a: "/g\n"
assert c.grupo_proprio(10, {30}) == ("run-r1.scope", [10, 11])
assert c.grupo_proprio(10, {11}) is None  # outro programa com janela no mesmo grupo
arquivos["/proc/10/cgroup"] = "0::/user.slice/session-1.scope\n"
assert c.grupo_proprio(10, set()) is None  # aberto por outro caminho: não é um escopo próprio
print("PASSOU: quem pode ser pausado, a árvore do programa e o que acorda")
