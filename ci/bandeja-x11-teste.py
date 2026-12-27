#!/usr/bin/env python3
"""Testa o cxos-bandeja-x11 sem um desktop: um programa X11 de mentira pede a bandeja, e um observador de
mentira faz o papel da barra. Rodar com: xvfb-run dbus-run-session -- python3 ci/bandeja-x11-teste.py"""
import os
import subprocess
import sys
import time

from gi.repository import Gio, GLib
from Xlib import X, display, protocol
from Xlib.ext import shape

PONTE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "distro/raiz/usr/bin/cxos-bandeja-x11")
INTERFACE = "org.kde.StatusNotifierItem"
falhas = []


def confere(nome, ok, detalhe=""):
    print(f"{'PASSOU' if ok else 'ERRO  '} {nome} {detalhe}".rstrip())
    if not ok:
        falhas.append(nome)


def esperar(condicao, prazo=5):
    fim = time.time() + prazo
    while time.time() < fim:
        GLib.MainContext.default().iteration(False)
        if condicao():
            return True
        time.sleep(0.02)
    return False


bus = Gio.bus_get_sync(Gio.BusType.SESSION)
registros, sinais = [], []


def chamada(_c, quem, _p, _i, _m, args, invocacao):
    registros.append((quem, args[0]))
    invocacao.return_value(None)


observador = Gio.DBusNodeInfo.new_for_xml(
    '<node><interface name="org.kde.StatusNotifierWatcher"><method name="RegisterStatusNotifierItem">'
    '<arg type="s" direction="in"/></method></interface></node>').interfaces[0]
bus.register_object("/StatusNotifierWatcher", observador, chamada, None, None)


def nome_observador(metodo, *args):
    bus.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", metodo,
                  GLib.Variant(*args), None, Gio.DBusCallFlags.NONE, -1, None)


nome_observador("RequestName", "(su)", ("org.kde.StatusNotifierWatcher", 0))
bus.signal_subscribe(None, INTERFACE, "NewIcon", None, None, Gio.DBusSignalFlags.NONE, lambda *a: sinais.append(a[1]))

ponte = subprocess.Popen([sys.executable, PONTE], stdout=subprocess.PIPE, text=True)
confere("a ponte liga", ponte.stdout.readline().strip() == "cxos-bandeja-x11: pronta")

# O "programa": uma janelinha vermelha que pede a bandeja.
app = display.Display()
raiz = app.screen().root
janela = raiz.create_window(0, 0, 22, 22, 0, X.CopyFromParent, background_pixel=0xFF0000,
                            event_mask=X.ButtonPressMask | X.ExposureMask)
janela.set_wm_name("Programa de teste")
dono = app.get_selection_owner(app.intern_atom("_NET_SYSTEM_TRAY_S0"))
confere("a ponte é a bandeja do X", dono != X.NONE)
# Um programa que fecha no meio do pedido não pode calar a ponte para os que vêm depois.
dono.send_event(protocol.event.ClientMessage(window=dono, client_type=app.intern_atom("_NET_SYSTEM_TRAY_OPCODE"),
                                             data=(32, [X.CurrentTime, 0, 0x1234567, 0, 0])))
app.flush()
esperar(lambda: False, 0.5)
dono.send_event(protocol.event.ClientMessage(window=dono, client_type=app.intern_atom("_NET_SYSTEM_TRAY_OPCODE"),
                                             data=(32, [X.CurrentTime, 0, janela.id, 0, 0])))
app.flush()

confere("o ícone é registrado na barra", esperar(lambda: registros))
if registros:
    quem, caminho = registros[-1]

    def propriedade(nome):
        return bus.call_sync(quem, caminho, "org.freedesktop.DBus.Properties", "Get", GLib.Variant("(ss)", (INTERFACE, nome)),
                             None, Gio.DBusCallFlags.NONE, 3000, None).unpack()[0]

    def metodo(nome, *args):
        bus.call(quem, caminho, INTERFACE, nome, GLib.Variant(*args), None, Gio.DBusCallFlags.NONE, 3000, None, None)

    def meio():
        pixmaps = propriedade("IconPixmap")
        if not pixmaps:
            return None
        w, h, dados = pixmaps[0]
        i = 4 * (w * (h // 2) + w // 2)
        return w, h, bytes(dados[i:i + 4])

    casa = janela.query_tree().parent
    confere("a janela que hospeda o ícone não recebe cliques", not casa.shape_get_rectangles(shape.SK.Input).rectangles
            and casa.get_wm_class() == ("cxos-bandeja", "cxos-bandeja"), str(casa.get_wm_class()))
    # Sem WM_DELETE_WINDOW, um pedido de fechar (o Hyprland mata a ligação) derruba a ponte.
    confere("um pedido de fechar não derruba a ponte", app.intern_atom("WM_DELETE_WINDOW") in (casa.get_wm_protocols() or []))
    confere("o título é o do programa", propriedade("Title") == "Programa de teste", repr(propriedade("Title")))
    esperar(lambda: (meio() or (0, 0, b""))[2] == b"\xff\xff\x00\x00")
    confere("a imagem do ícone chega em ARGB", (meio() or (0, 0, b""))[2] == b"\xff\xff\x00\x00", str(meio()))

    apertos = []

    def ler_apertos():
        while app.pending_events():
            e = app.next_event()
            if e.type == X.ButtonPress:
                apertos.append(e.detail)
        return apertos

    metodo("Activate", "(ii)", (10, 10))
    esperar(lambda: ler_apertos())
    metodo("ContextMenu", "(ii)", (10, 10))
    esperar(lambda: 3 in ler_apertos())
    confere("clique e botão direito chegam ao programa", apertos[:2] == [1, 3], str(apertos))

    sinais.clear()
    janela.change_attributes(background_pixel=0x0000FF)
    janela.clear_area(0, 0, 0, 0)
    app.flush()
    mudou = esperar(lambda: (meio() or (0, 0, b""))[2] == b"\xff\x00\x00\xff")
    confere("mudança no ícone é avisada", mudou and esperar(lambda: sinais), str(meio()))

    antes = len(registros)
    nome_observador("ReleaseName", "(s)", ("org.kde.StatusNotifierWatcher",))
    esperar(lambda: False, 0.3)
    nome_observador("RequestName", "(su)", ("org.kde.StatusNotifierWatcher", 0))
    confere("a barra reinicia e o ícone volta", esperar(lambda: len(registros) > antes))

    def vivo():
        return bus.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "NameHasOwner",
                             GLib.Variant("(s)", (quem,)), None, Gio.DBusCallFlags.NONE, -1, None).unpack()[0]

    janela.destroy()
    app.flush()
    confere("programa fechado: o ícone sai", esperar(lambda: not vivo()))

ponte.terminate()
ponte.wait()
sys.exit(1 if falhas else 0)
