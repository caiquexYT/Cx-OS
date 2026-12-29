#!/usr/bin/env python3
"""N-01: tempo entre a tecla (wtype, como um teclado) e o quadro seguinte desenhado pela janela em uso."""
import subprocess
import time

import gi

gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib  # noqa: E402

TOTAL = 60
amostras, perdidas, enviado = [], [], None


def ativar(app):
    janela = Gtk.ApplicationWindow(application=app, title="latencia", default_width=400, default_height=200)
    rotulo = Gtk.Label(label="0")
    janela.set_child(rotulo)
    teclas = Gtk.EventControllerKey()

    def tecla(*_):
        if enviado is None:
            return True
        relogio = janela.get_frame_clock()

        def pintou(_):
            global enviado
            relogio.disconnect(ligacao)
            amostras.append((time.monotonic() - enviado) * 1000)
            enviado = None

        ligacao = relogio.connect("after-paint", pintou)
        rotulo.set_label(str(len(amostras) + 1))
        return True

    def mandar():
        global enviado
        if enviado is not None and time.monotonic() - enviado > 2:
            perdidas.append(enviado)
            enviado = None
        if len(amostras) >= TOTAL or len(perdidas) > 10:
            app.quit()
            return False
        if enviado is None:
            enviado = time.monotonic()
            subprocess.Popen(["wtype", "a"])
        return True

    teclas.connect("key-pressed", tecla)
    janela.add_controller(teclas)
    janela.present()
    GLib.timeout_add(3000, lambda: GLib.timeout_add(250, mandar) and False)  # a janela aparece e ganha o foco


app = Gtk.Application(application_id="org.cxos.latencia")
app.connect("activate", ativar)
app.run(None)
ordem = sorted(amostras) or [9999]
print(f"amostras={len(amostras)} p50={ordem[len(ordem) // 2]:.0f} p95={ordem[int(len(ordem) * 0.95) - 1]:.0f} max={ordem[-1]:.0f} perdidas={len(perdidas)}")
