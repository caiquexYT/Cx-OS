"""M-12/D-28: o que um leitor de tela consegue ler. Imprime, por programa, os nós e os nomes de controles."""
import gi

gi.require_version("Atspi", "2.0")
from gi.repository import Atspi

CONTROLES = ("push button", "button", "toggle button", "check box", "text", "entry", "menu item", "list item", "slider", "combo box", "label")


def andar(no, nomes, total, fundo=0):
    total[0] += 1
    try:
        nome = (no.get_name() or "").strip()
        if nome and no.get_role_name() in CONTROLES:
            nomes.append(f"{no.get_role_name()}:{nome[:30]}")
        for i in range(min(no.get_child_count(), 200)):
            if fundo < 40:
                andar(no.get_child_at_index(i), nomes, total, fundo + 1)
    except Exception:  # um programa pode sumir no meio
        pass


mesa = Atspi.get_desktop(0)
for i in range(mesa.get_child_count()):
    app = mesa.get_child_at_index(i)
    nomes, total = [], [0]
    andar(app, nomes, total)
    print(f"ATSPI: {app.get_name()} nos={total[0]} com_nome={len(nomes)} ex={' | '.join(nomes[:12])}")
print("ATSPI-FIM")
