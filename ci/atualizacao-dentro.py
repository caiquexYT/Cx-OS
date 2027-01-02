#!/usr/bin/env python3
"""Dentro da VM de teste (ci/atualizacao.sh): os aceites da atualização (1.1 a 1.4). Uso: cx-atualiza ETAPA.
Os botões são apertados como um leitor de tela os aperta (AT-SPI); a senha é digitada pelo host.
Cada conferência imprime PASSOU ou FALHOU."""
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

CX = "/etc/xdg/quickshell/cxos/cx.qml"
SENHA = "teste123"
casa = Path.home()
estado_arq = casa / ".local/state/cxos/atualizacao.json"
roda = Path(f"/run/user/{os.getuid()}")
os.environ.update(XDG_RUNTIME_DIR=str(roda), WAYLAND_DISPLAY="wayland-1", DBUS_SESSION_BUS_ADDRESS=f"unix:path={roda}/bus")


def sessao():
    for _ in range(300):
        instancias = sorted((roda / "hypr").glob("*"), key=lambda p: p.stat().st_mtime)
        if instancias:
            os.environ["HYPRLAND_INSTANCE_SIGNATURE"] = instancias[-1].name
            return
        time.sleep(1)
    sys.exit("o Hyprland não subiu")


def sh(cmd):
    return subprocess.run(["sh", "-c", cmd], capture_output=True, text=True).stdout.strip()


def root(cmd):
    r = subprocess.run(["sudo", "-S", "-p", "", "sh", "-c", cmd], input=SENHA + "\n", capture_output=True, text=True)
    if r.returncode:
        print(f"(root {cmd!r} saiu {r.returncode}: {r.stderr.strip()[-300:]})", flush=True)
    return r.stdout.strip()


def confere(nome, certo, detalhe=""):
    print(f"PASSOU {nome}" if certo else f"FALHOU {nome} :: {detalhe}", flush=True)


def ipc(*args):
    return sh("qs -p " + CX + " ipc call " + " ".join(f"'{a}'" for a in args))


def estado():
    try:
        return json.loads(ipc("atualizacoes", "estado"))
    except ValueError:
        return {"estado": {}}


def esperar(cond, prazo=60, passo=2):
    fim = time.time() + prazo
    while time.time() < fim:
        if cond():
            return True
        time.sleep(passo)
    return cond()


def shell_pronto():
    sessao_ok = lambda: "cxos-barra" in sh("hyprctl layers")
    if not esperar(sessao_ok, 180):
        sys.exit("a interface não abriu")
    sh("busctl --user set-property org.a11y.Bus /org/a11y/bus org.a11y.Status IsEnabled b true")
    time.sleep(3)


# AT-SPI: os botões visíveis com este nome.
def botoes(nome):
    import gi

    gi.require_version("Atspi", "2.0")
    from gi.repository import Atspi

    achados = []

    def andar(no, fundo=0):
        try:
            if (no.get_name() or "").strip() == nome and no.get_role_name() in ("push button", "button", "toggle button"):
                estados = no.get_state_set()
                if estados.contains(Atspi.StateType.SHOWING):
                    achados.append(no)
            if fundo < 40:
                for i in range(min(no.get_child_count(), 300)):
                    andar(no.get_child_at_index(i), fundo + 1)
        except Exception:
            pass

    mesa = Atspi.get_desktop(0)
    for i in range(mesa.get_child_count()):
        andar(mesa.get_child_at_index(i))
    return achados


def nomes_na_tela():
    import gi

    gi.require_version("Atspi", "2.0")
    from gi.repository import Atspi

    todos = []

    def andar(no, fundo=0):
        try:
            nome = (no.get_name() or "").strip()
            if nome and no.get_state_set().contains(Atspi.StateType.SHOWING):
                todos.append(f"{no.get_role_name()}:{nome[:60]}")
            if fundo < 40:
                for i in range(min(no.get_child_count(), 300)):
                    andar(no.get_child_at_index(i), fundo + 1)
        except Exception:
            pass

    mesa = Atspi.get_desktop(0)
    for i in range(mesa.get_child_count()):
        andar(mesa.get_child_at_index(i))
    return todos


def apertar(nome, prazo=20):
    achados = []

    def achou():
        achados[:] = botoes(nome)
        return bool(achados)

    if not esperar(achou, prazo, 1):
        print("BOTOES: " + " | ".join(n for n in nomes_na_tela() if "button" in n)[:900], flush=True)
        confere(f"botão \"{nome}\" na tela", False)
        return False
    achados[-1].get_action_iface().do_action(0)
    time.sleep(1.5)
    return True


def versao():
    return sh("pacman -Q cxos-desktop | cut -d' ' -f2")


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def acertar(quando):
    root(f"date -s '{quando:%Y-%m-%d %H:%M:%S}' >/dev/null")


def fim_da_instalacao():
    esperar(lambda: estado().get("em") is False and estado().get("codigo") not in (None, ""), 520, 5)
    time.sleep(3)
    return estado().get("codigo")


def repo(qual):
    # O pacman só baixa o índice se ele for mais novo, e o pacote guardado tem o mesmo nome nos três.
    root(f"ln -sfn {qual} /srv/cx/atual; touch /srv/cx/{qual}/cxos.db.tar.gz /srv/cx/{qual}/notas.txt; rm -f /var/cache/pacman/pkg/cxos-desktop-*")


def reabrir_interface():
    # Pelo Hyprland, para nascer na sessão gráfica: aberta pela porta serial, o reinício pediria senha.
    sh('pkill -f "qs -p $(cat ~/.local/state/cxos/interface)"; sleep 1; hyprctl dispatch \'hl.dsp.exec_cmd("/usr/lib/cxos/iniciar")\'')
    time.sleep(3)
    shell_pronto()


def ajustes():
    ipc("ajustes", "abrir", "atualizacoes")
    time.sleep(3)


# 1.4: os outros tipos de falha. caso: (código, pedaço da mensagem no aviso, preparar, desfazer).
FALHAS = {
    "reiniciar": ("reiniciar-antes", "Reinicie o computador antes", "", ""),
    "internet": ("sem-internet", "Não consegui baixar", "ln -sfn nada /srv/cx/atual", ""),
    "espaco": ("sem-espaco", "Falta espaço no disco", "fallocate -l $(($(df -B1 --output=avail /home | tail -1) - 3000000)) /home/cx/enche", "rm -f /home/cx/enche; sync"),
    "arquivo": ("falhou", "A atualização falhou. Nada mudou", "mkdir -p /usr/share/cxos/teste-novidade; touch /usr/share/cxos/teste-novidade/arquivo", "rm -rf /usr/share/cxos/teste-novidade"),
    "ocupado": ("ocupado", "Já há uma atualização", "setsid -f flock /var/lib/cxos/atualizacao/trava sleep 97 >/dev/null 2>&1 </dev/null", "pkill -fx 'sleep 97'"),
    # sem aviso: a página oferece atualizar mesmo assim
    "sem-copia": ("sem-copia", "", "umount /.snapshots", "mount /.snapshots"),
}

etapa = sys.argv[1]
sessao()

if etapa == "inicio":
    shell_pronto()
    for _ in range(5):
        ipc("aparencia", "mudar", "avisoSegundos", "30")
    v = versao()
    (casa / "versao-antes").write_text(v)
    confere("1.1 a checagem diária vem desligada", ipc("aparencia", "valor", "atualizacaoDiaria") == "false", ipc("aparencia", "valor", "atualizacaoDiaria"))
    print(f"VERSAO: {v}")

elif etapa == "desligada":
    ipc("aparencia", "mudar", "atualizacaoHora", "0")
    time.sleep(140)
    banco = Path(f"/tmp/checkup-db-{os.getuid()}")
    sem_busca = "ultimaBusca" not in (estado().get("estado") or {})
    confere("1.1 desligada, não procura e não usa a rede", not banco.exists() and sem_busca, f"{banco.exists()} {estado()}")

elif etapa == "ligar":
    ipc("aparencia", "mudar", "atualizacaoDiaria", "true")
    ok = esperar(lambda: estado().get("avisar") is True, 180, 3)
    confere("1.1 ligada, encontra a versão nova", ok, str(estado()))
    confere("1.1 o aviso pergunta com as quatro opções", esperar(lambda: all(botoes(n) for n in ("Atualizar agora", "Lembrar amanhã", "Ver o que muda", "Não atualizar")), 20),
            " | ".join(nomes_na_tela())[:600])
    confere("1.1 nenhuma janela abriu sozinha", sh("hyprctl clients | grep -c 'class:'") == "0", sh("hyprctl clients"))

elif etapa == "amanha":
    apertar("Lembrar amanhã")
    e = estado()
    confere("1.1 \"Lembrar amanhã\" esconde o aviso", e.get("avisar") is False and e["estado"].get("lembrarEm", 0) > time.time(), str(e))
    agora = datetime.now()
    acertar(agora + timedelta(days=1))
    confere("1.1 no dia seguinte, o sinal volta", esperar(lambda: estado().get("avisar") is True, 150, 5), str(estado()))
    acertar(agora)

elif etapa == "ver":
    # O relógio voltou: "lembrar amanhã" vale de novo; os botões dos Ajustes aparecem mesmo assim.
    ajustes()
    apertar("Ver o que muda")
    ok = esperar(lambda: any("Na tela" in n for n in nomes_na_tela()), 30)
    confere("1.1 \"Ver o que muda\" mostra as notas em linguagem simples", ok, f"{estado()} " + " | ".join(n for n in nomes_na_tela() if "button" not in n)[:600])

elif etapa == "nao":
    apertar("Não atualizar")
    e = estado()
    confere("1.1 \"Não atualizar\" não pergunta de novo para esta versão", e["estado"].get("ignorada") == e["estado"].get("versao") and e.get("avisar") is False
            and esperar(lambda: not botoes("Lembrar amanhã"), 10), str(e))
    ipc("atualizacoes", "procurar")
    time.sleep(20)
    confere("1.1 nem procurando de novo", estado().get("avisar") is False and not botoes("Lembrar amanhã"), str(estado()))

elif etapa in ("sem-assinatura-pedir", "trocado-pedir"):
    repo("sem-assinatura" if etapa.startswith("sem") else "trocado")
    ipc("atualizacoes", "procurar")
    time.sleep(15)
    ajustes()
    apertar("Atualizar agora")

elif etapa in ("sem-assinatura-conferir", "trocado-conferir"):
    nome = "sem assinatura" if etapa.startswith("sem") else "com um byte trocado"
    c = fim_da_instalacao()
    confere(f"1.2 pacote {nome} é recusado, com mensagem clara", c == "assinatura", f"{c} {sh('tail -15 ~/.local/state/cxos/atualizacao.log')}")
    confere(f"1.4 pacote {nome}: nada mudou", versao() == (casa / "versao-antes").read_text() and not Path("/usr/share/cxos/teste-novidade/arquivo").exists(), versao())

# O caso mais raro: a atualização falha no meio e a própria volta também falha (restaurar sem poder rodar).
elif etapa == "parcial-pedir":
    repo("nova")
    root("chmod -x /usr/lib/cxos/restaurar && chattr +i /usr/lib/cxos/restaurar")  # o pacman também não consegue trocá-lo
    ipc("atualizacoes", "procurar")
    time.sleep(15)
    ajustes()
    apertar("Atualizar agora")

elif etapa == "parcial-conferir":
    c = fim_da_instalacao()
    ok = esperar(lambda: any("não deu para voltar sozinho" in n for n in nomes_na_tela()), 10, 1) and c == "parcial"
    confere("1.4 a volta também falhou: a mensagem diz o que fazer", ok, f"{c} {sh('tail -8 ~/.local/state/cxos/atualizacao.log')} " + " | ".join(nomes_na_tela())[:400])
    if not ok:
        print("SAIDA: " + root("grep -iE 'warning|error|restaurar' /var/lib/cxos/atualizacao/saida | head -20; lsattr /usr/lib/cxos/restaurar; ls -l /usr/lib/cxos/; pacman -Qo /usr/lib/cxos/restaurar").replace("\n", " | "))
    # A pessoa volta pelo menu de inicialização; aqui, a mesma cópia pelo mesmo programa.
    root("chattr -i /usr/lib/cxos/restaurar; chmod +x /usr/lib/cxos/restaurar")
    root("/usr/lib/cxos/restaurar $(snapper -c root --csvout list --columns number,description | awk -F, '/Antes de atualizar o Cx OS/{n=$1} END{print n}')")

elif etapa == "parcial-voltou":
    shell_pronto()
    confere("1.4 a volta também falhou: a cópia de antes continua servindo", versao() == (casa / "versao-antes").read_text()
            and not Path("/usr/share/cxos/teste-novidade/arquivo").exists(), versao())
    root("chattr -i /usr/lib/cxos/restaurar; chmod +x /usr/lib/cxos/restaurar")  # a cópia foi feita com ele travado

elif etapa == "meio-pedir":
    repo("nova")
    # Falha no meio da instalação: uma pasta que o pacote novo precisa escrever fica trancada.
    root("mkdir -p /usr/share/cxos/teste-novidade && chattr +i /usr/share/cxos/teste-novidade")
    antes = root("btrfs filesystem usage -b / | awk '/Used:/ {print $2; exit}'")
    inicio = time.time()
    root("snapper -c root create -d medida -c number")
    print(f"MEDIDA: copia_segundos={time.time() - inicio:.2f} usado_antes={antes}")
    ipc("atualizacoes", "procurar")
    time.sleep(15)
    ajustes()
    apertar("Atualizar agora")

elif etapa == "meio-conferir":
    c = fim_da_instalacao()
    confere("1.2 falha no meio: volta para a cópia", c == "revertido", f"{c} {sh('tail -15 ~/.local/state/cxos/atualizacao.log')}")
    ajustes()
    confere("1.3 depois de voltar, pede para reiniciar e não reinicia sozinho", bool(botoes("Reiniciar agora")), " | ".join(nomes_na_tela())[:600])
    (casa / "boot-antes").write_text(boot())

elif etapa.startswith("falha-"):
    caso, fase = etapa[6:].rsplit("-", 1)
    codigo, frase, preparar, desfazer = FALHAS[caso]
    if fase == "pedir":
        if preparar:
            root(preparar)
        ajustes()
        apertar("Atualizar agora" if caso == "reiniciar" else "Tentar de novo")
    else:
        c = fim_da_instalacao()
        mostra = (lambda: any(frase in n for n in nomes_na_tela())) if frase else (lambda: bool(botoes("Atualizar mesmo assim")))
        ok = esperar(mostra, 10, 1) and c == codigo
        confere(f"1.4 {caso}: mensagem clara", ok, f"{c} {sh('tail -8 ~/.local/state/cxos/atualizacao.log')} " + " | ".join(nomes_na_tela())[:400])
        if desfazer:
            root(desfazer)
        if caso == "internet":
            repo("nova")
        if caso != "reiniciar":  # antes de reiniciar, o que está rodando é o sistema descartado
            confere(f"1.4 {caso}: nada mudou", versao() == (casa / "versao-antes").read_text(), versao())

elif etapa == "voltou":
    shell_pronto()
    confere("1.2 depois de reiniciar, o sistema é o de antes", versao() == (casa / "versao-antes").read_text() and not Path("/usr/share/cxos/teste-novidade/arquivo").exists()
            and boot() != (casa / "boot-antes").read_text(), versao())
    root("chattr -i /usr/share/cxos/teste-novidade; rmdir /usr/share/cxos/teste-novidade")
    ajustes()
    confere("1.4 a falha aparece em linguagem simples, com tentar de novo", bool(botoes("Tentar de novo")), " | ".join(nomes_na_tela())[:600])

elif etapa == "denovo-pedir":
    antes = root("btrfs filesystem usage -b / | awk '/Used:/ {print $2; exit}'")
    (casa / "usado").write_text(antes)
    ajustes()
    apertar("Tentar de novo")

elif etapa == "denovo-conferir":
    inicio = time.time()
    c = fim_da_instalacao()
    confere("1.2 atualização normal passa", c == "ok" and versao() != (casa / "versao-antes").read_text(), f"{c} {versao()} {sh('tail -15 ~/.local/state/cxos/atualizacao.log')}")
    usado = root("btrfs filesystem usage -b / | awk '/Used:/ {print $2; exit}'")
    print(f"MEDIDA: usado_depois={usado} a_mais={int(usado or 0) - int((casa / 'usado').read_text() or 0)} (cópia + pacotes novos)")
    print("MUDOU: " + root("head -30 /var/lib/cxos/atualizacao/mudou").replace("\n", "; "))
    # A interface nova entra no lugar da antiga e reabre a página.
    confere("1.3 a interface nova entra sem reiniciar", esperar(lambda: bool(botoes("Esconder")) or bool(botoes("Ver")), 60, 3), " | ".join(nomes_na_tela())[:600])

elif etapa == "nucleo-preparar":
    linha = sh("curl -s --retry 5 --retry-delay 10 https://archive.archlinux.org/packages/l/linux/ | grep -o 'linux-[0-9][^\"<>]*-x86_64\\.pkg\\.tar\\.zst' | sort -uV | "
               "grep -B1 -x \"linux-$(pacman -Q linux | cut -d' ' -f2)-x86_64.pkg.tar.zst\" | head -1")
    print(f"KERNEL mais antigo: {linha}")
    root(f"pacman -U --noconfirm https://archive.archlinux.org/packages/l/linux/{linha} >/dev/null")
    (casa / "boot-antes").write_text(boot())
    ipc("atualizacoes", "procurar")
    time.sleep(15)
    ajustes()
    apertar("Atualizar agora")

elif etapa == "nucleo-conferir":
    c = fim_da_instalacao()
    if c != "ok":
        print("SAIDA: " + root("tail -25 /var/lib/cxos/atualizacao/saida").replace("\n", " | "))
        print("REGISTRO: " + sh("tail -10 ~/.local/state/cxos/atualizacao.log").replace("\n", " | "))
    ajustes()
    confere("1.3 atualização do kernel mostra o aviso com as três opções", c == "ok" and esperar(lambda: all(botoes(n) for n in ("Reiniciar agora", "À noite (23h)", "Quando eu desligar")), 30),
            f"{c} {estado()} {root('cat /var/lib/cxos/atualizacao/reiniciar')}")
    time.sleep(150)
    confere("1.3 nada reinicia sem escolha", boot() == (casa / "boot-antes").read_text())

elif etapa == "adiar":
    ajustes()
    apertar("Quando eu desligar")
    confere("1.3 \"Quando eu desligar\" tira o aviso", estado().get("reinicio") == "nao", str(estado()))
    agora = datetime.now()
    acertar(agora + timedelta(days=3))
    confere("1.3 adiado por até 7 dias: no 3º dia segue quieto", not esperar(lambda: estado().get("reinicio") != "nao", 90, 5), str(estado()))
    acertar(agora + timedelta(days=7, hours=1))
    confere("1.3 depois de 7 dias o aviso volta (sem reiniciar)", esperar(lambda: estado().get("reinicio") == "vencido", 150, 5) and boot() == (casa / "boot-antes").read_text(), str(estado()))
    acertar(agora)

elif etapa == "bateria":
    ipc("atualizacoes", "procurar")
    u = "gdbus call --system -d org.freedesktop.UPower -o /org/freedesktop/UPower -m org.freedesktop.DBus.Mock"
    tela = "/org/freedesktop/UPower/devices/DisplayDevice"
    root("systemctl mask --runtime upower; systemctl stop upower; setsid -f python3 -m dbusmock --system --template upower -p '{\"OnBattery\": true}' >/tmp/upower.log 2>&1; "
         "gdbus wait --system --timeout 20 org.freedesktop.UPower; " + u + ".SetupDisplayDevice 2 2 10.0 10.0 100.0 5.0 1440 0 true battery-low-symbolic 1")
    reabrir_interface()  # a bateria de mentira precisa estar lá quando a interface conecta ao serviço
    # Sem adiamento: o aviso só some por causa da bateria.
    agora = datetime.now()
    acertar(agora + timedelta(days=8))
    confere("1.3 com a bateria no fim, o aviso de reinício espera", esperar(lambda: estado().get("reinicio") == "nao", 90, 5), str(estado()))
    root(u + f".SetDeviceProperties {tela} \"{{'State': <uint32 1>}}\"; " + u.replace("DBus.Mock", "DBus.Mock") + ".UpdateProperties org.freedesktop.UPower \"{'OnBattery': <false>}\"")
    confere("1.3 na tomada, o aviso volta", esperar(lambda: estado().get("reinicio") == "vencido", 90, 5), str(estado()))
    acertar(agora)
    root("pkill -f '[d]busmock --system --template upower'; systemctl unmask --runtime upower; systemctl start upower")
    reabrir_interface()

elif etapa == "noite-aberto":
    hoje = datetime.now().replace(hour=22, minute=58, second=0)
    acertar(hoje)
    sh("setsid -f gnome-text-editor --new-window >/dev/null 2>&1")
    time.sleep(8)
    ajustes()
    apertar("À noite (23h)")
    acertar(hoje.replace(hour=23, minute=0, second=10))
    ok = esperar(lambda: any("não vai reiniciar sozinho" in n for n in nomes_na_tela()), 100, 4)
    time.sleep(70)
    confere("1.3 à noite com programa aberto: avisa e não reinicia", ok and boot() == (casa / "boot-antes").read_text(), " | ".join(nomes_na_tela())[:600])
    sh("pkill -x gnome-text-edit")

elif etapa == "noite-cancelar":
    hoje = datetime.now().replace(hour=22, minute=58, second=0)
    acertar(hoje)
    ajustes()
    apertar("À noite (23h)")
    acertar(hoje.replace(hour=23, minute=0, second=10))
    ok = esperar(lambda: bool(botoes("Não reiniciar")), 100, 3)
    if ok:
        apertar("Não reiniciar")
    time.sleep(90)
    confere("1.3 à noite sem programas: avisa 1 minuto antes, e \"Não reiniciar\" cancela", ok and boot() == (casa / "boot-antes").read_text(), " | ".join(nomes_na_tela())[:600])

elif etapa == "noite-reiniciar":
    hoje = datetime.now().replace(hour=22, minute=58, second=0)
    acertar(hoje)
    ajustes()
    apertar("À noite (23h)")
    acertar(hoje.replace(hour=23, minute=0, second=10))
    print("NOITE: esperando o reinício escolhido")

elif etapa == "noite-depois":
    shell_pronto()
    confere("1.3 à noite sem programas e sem cancelar: reinicia", boot() != (casa / "boot-antes").read_text())
    confere("1.3 depois de reiniciar o aviso acaba", esperar(lambda: estado().get("reinicio") == "nao" and not botoes("Reiniciar agora"), 30), str(estado()))

elif etapa == "anterior-preparar":
    # 2.1: da versão publicada hoje para a de agora. Baixa a publicada e põe no lugar (sem as dependências dela).
    publicado = "https://github.com/caiquexYT/Cx-OS/releases/download"
    nome = sh(f"for r in atualizacoes repo; do curl -fsSL --retry 3 {publicado}/$r/cxos.db | bsdtar -xOf - 2>/dev/null | "
              "awk '/^%FILENAME%/ {getline; if ($0 ~ /^cxos-desktop-[0-9]/) {print r\"/\"$0; exit}}' r=$r | grep . && break; done")
    ok = nome and sh(f"curl -fsSL --retry 3 -o /tmp/publicada.pkg.tar.zst {publicado}/{nome} && echo sim") == "sim"
    root("pacman -U --noconfirm -dd /tmp/publicada.pkg.tar.zst >/dev/null")
    (casa / "publicada").write_text(versao())
    print(f"PUBLICADA: {nome} {versao()}")
    if not ok:
        confere("2.1 baixar a versão publicada", False, nome)
    root("pacman -Syu --noconfirm >/tmp/syu.log 2>&1 || tail -20 /tmp/syu.log >&2")

elif etapa == "anterior-conferir":
    shell_pronto()
    confere("2.1 da versão publicada para a de agora: atualiza e a interface abre", versao() != (casa / "publicada").read_text(),
            f"publicada {(casa / 'publicada').read_text()} agora {versao()}")

else:
    sys.exit(f"etapa desconhecida: {etapa}")
