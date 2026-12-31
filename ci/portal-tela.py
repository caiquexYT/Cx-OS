"""Só na imagem de teste: compartilha a tela pelo portal, como faz um programa de gravação (OBS,
navegador), e consome o vídeo até o compartilhamento acabar."""
import subprocess
import sys

import gi

gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

bus = Gio.bus_get_sync(Gio.BusType.SESSION)
eu = bus.get_unique_name()[1:].replace(".", "_")


def pedir(metodo, parametros, ficha):
    caminho = f"/org/freedesktop/portal/desktop/request/{eu}/{ficha}"
    volta = GLib.MainLoop()
    resposta = []

    def chegou(*args):
        resposta.extend(args[5].unpack())
        volta.quit()

    bus.signal_subscribe("org.freedesktop.portal.Desktop", "org.freedesktop.portal.Request", "Response", caminho, None, Gio.DBusSignalFlags.NONE, chegou)
    bus.call_sync("org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop", "org.freedesktop.portal.ScreenCast", metodo, parametros, None, Gio.DBusCallFlags.NONE, -1, None)
    GLib.timeout_add_seconds(30, volta.quit)
    volta.run()
    if not resposta or resposta[0] != 0:
        sys.exit(f"{metodo}: sem permissão {resposta}")
    return resposta[1]


def s(v):
    return GLib.Variant("s", v)


sessao = pedir("CreateSession", GLib.Variant("(a{sv})", ({"handle_token": s("cx1"), "session_handle_token": s("cxs")},)), "cx1")["session_handle"]
pedir("SelectSources", GLib.Variant("(oa{sv})", (sessao, {"handle_token": s("cx2"), "types": GLib.Variant("u", 1)})), "cx2")
no = pedir("Start", GLib.Variant("(osa{sv})", (sessao, "", {"handle_token": s("cx3")})), "cx3")["streams"][0][0]
print("PORTAL-NO:", no, flush=True)
fim = subprocess.run(["timeout", "120", "gst-launch-1.0", "-q", "pipewiresrc", f"path={no}", "!", "videoconvert", "!", "fakesink"]).returncode
print("PORTAL-FIM:", fim, flush=True)
