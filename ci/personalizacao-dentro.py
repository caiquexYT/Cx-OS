#!/usr/bin/env python3
"""Dentro da VM de teste (imagem do ci/leve.sh): os aceites das camadas 1 e 2 da personalização.
Uso: cx-pers ETAPA. Cada conferência imprime PASSOU ou FALHOU. Ajuda de root: cx-pers-root."""
import json
import os
import random
import shutil
import subprocess
import sys
import time
from pathlib import Path

CX = "/etc/xdg/quickshell/cxos/cx.qml"
CONFIG = "/usr/lib/cxos/config"
casa = Path.home()
usuario = casa / ".config/cxos/usuario"
ajustes = usuario / "ajustes.json"
estado = casa / ".local/state/cxos"
roda = Path(f"/run/user/{os.getuid()}")
pronto_marca = roda / "cxos-pronto"

os.environ.update(XDG_RUNTIME_DIR=str(roda), WAYLAND_DISPLAY="wayland-1", DBUS_SESSION_BUS_ADDRESS=f"unix:path={roda}/bus")


def sessao():
    """A entrada automática pode ainda estar subindo quando o teste chega pela porta serial."""
    for _ in range(300):
        instancias = sorted((roda / "hypr").glob("*"), key=lambda p: p.stat().st_mtime)
        if instancias:
            os.environ["HYPRLAND_INSTANCE_SIGNATURE"] = instancias[-1].name
            return
        time.sleep(1)
    sys.exit("o Hyprland não subiu")


def sh(*cmd, check=False):
    return subprocess.run(cmd, capture_output=True, text=True, check=check).stdout.strip()


def raiz(acao):
    sh("sudo", "-n", "/usr/local/bin/cx-pers-root", acao, check=True)


def confere(nome, certo, detalhe=""):
    print(f"PASSOU {nome}" if certo else f"FALHOU {nome} :: {detalhe}", flush=True)


def ipc(*args):
    return sh("qs", "-p", CX, "ipc", "call", *args)


def valor(chave):
    try:
        return json.loads(ipc("aparencia", "valor", chave))
    except ValueError:
        return None


def mudar(chave, v):
    # O espaço evita que o "qs ipc call" leia uma lista [..] como vários argumentos.
    ipc("aparencia", "mudar", chave, " " + json.dumps(v))


def ler():
    return json.loads(ajustes.read_text())["mudancas"]


def ate(condicao, segundos):
    fim = time.time() + segundos
    while time.time() < fim:
        try:
            if condicao():
                return True
        except (OSError, ValueError, KeyError):
            pass
        time.sleep(0.5)
    return False


def na_sessao(comando):
    sh("hyprctl", "dispatch", f'hl.dsp.exec_cmd("{comando}")')


def fechar():
    for nome in ("qs", "quickshell"):
        sh("pkill", "-9", "-x", nome)
    time.sleep(1)


def abrir():
    if pronto_marca.exists():
        pronto_marca.rename(roda / "cxos-pronto.antes")
    na_sessao("/usr/lib/cxos/iniciar")
    certo = ate(pronto_marca.exists, 120)
    time.sleep(3)
    return certo


def reiniciar():
    fechar()
    return abrir()


def padrao(chave):
    return json.loads(Path("/usr/lib/cxos/padroes-1.json").read_bytes())[chave]


def avisos_comecar():
    saida = open("/tmp/avisos.txt", "w")
    return subprocess.Popen(["stdbuf", "-oL", "dbus-monitor", "--session", "interface='org.freedesktop.Notifications',member='Notify'"], stdout=saida)


def avisos():
    return Path("/tmp/avisos.txt").read_text()


def inicio():
    confere("início: a interface abre e avisa que está pronta", ate(pronto_marca.exists, 180))
    confere("início: contador de falhas zerado", ate(lambda: (estado / "tentativas").read_text().strip() == "0", 30))
    confere("início: cópia da última que funcionou", ate((estado / "ultima-boa/ajustes.json").exists, 30))
    confere("início: arquivo da pessoa no formato novo", ajustes.exists() and json.loads(ajustes.read_text())["formato"] == 2)
    erros = sh("hyprctl", "configerrors")
    confere("início: Hyprland sem erro de configuração", erros in ("", "no errors"), erros)


def separacao():
    """1.2: uma atualização que troca o padrão mantém a escolha da pessoa e aplica o novo no resto."""
    mudar("destaque", "#3a6ea8")
    confere("1.2: a escolha fica no arquivo da pessoa", ate(lambda: ler().get("destaque") == "#3a6ea8", 10), ajustes.read_text())
    confere("1.2: o que não foi mudado fica fora do arquivo", "barraCentro" not in ler(), ajustes.read_text())
    antes = ajustes.read_bytes()
    raiz("padrao-novo")  # o "pacote atualizado" troca dois padrões
    confere("1.2: reabriu com o padrão novo instalado", reiniciar())
    confere("1.2: a escolha da pessoa continua (destaque)", valor("destaque") == "#3a6ea8", valor("destaque"))
    confere("1.2: o padrão novo vale no que ela não mudou (barra à esquerda)", valor("barraCentro") is False, valor("barraCentro"))
    confere("1.2: a atualização não reescreveu o arquivo dela", ajustes.read_bytes() == antes)
    ipc("aparencia", "restaurar", "cores")
    confere("1.2: restaurar o item passa a seguir o padrão novo", ate(lambda: valor("destaque") == "#27793f", 10), valor("destaque"))
    raiz("padrao-velho")
    reiniciar()

    # Do formato da 1.1 (todos os valores num arquivo) para o 2 (só o que mudou).
    fechar()
    for origem in (usuario, estado / "aceito"):
        shutil.move(origem, f"/tmp/antes-da-migracao-{origem.name}")
    velho = json.loads(Path("/usr/lib/cxos/padroes-1.json").read_bytes())
    velho.update(destaque="#a8531f", notas="nota da 1.1", modelos=[])
    texto = json.dumps(velho)
    (casa / ".config/cxos/ajustes.json").write_text(texto)
    sh("cxos-migrar", check=True)
    confere("1.2: migração guarda só o que difere", ler() == {"destaque": "#a8531f"}, ajustes.read_text())
    confere("1.2: migração não mexe no arquivo antigo", (casa / ".config/cxos/ajustes.json").read_text() == texto)
    confere("1.2: migração leva as notas", (usuario / "notas.txt").read_text() == "nota da 1.1")
    abrir()
    confere("1.2: o ajuste migrado vale na tela", valor("destaque") == "#a8531f", valor("destaque"))


OPCOES = {
    **{c: [True, False] for c in ("relogioSegundos", "relogioDia", "relogioData", "barraCentro", "mostrarData", "segundos", "ocultarBarra",
                                  "mostrarRecentes", "mostrarPesquisa", "mostrarNotas", "mostrarUso", "sombras", "bordaDestaque",
                                  "botoesEsquerda", "tituloCentro", "barraTopo", "relogio12h")},
    "cantos": ["quadrado", "padrao", "arredondado"], "densidade": ["compacta", "normal", "confortavel"],
    "movimento": ["normal", "reduzido", "nenhum"], "material": ["solido", "tingido", "vidro"],
    "relogioEstilo": ["tracado", "fina", "forte", "mono"], "tema": ["auto", "claro", "escuro"],
    "barraAltura": ["pequena", "normal", "grande"], "tituloAltura": ["pequena", "normal", "grande"],
    "destaque": ["#2b2d31", "#3a6ea8", "#7455b5", "#b8405a", "#a8531f", "#27793f"], "borda": [0, 1, 2, 3], "avisoSegundos": [3, 5, 8, 12],
}


def foto_de_valores():
    return {c: valor(c) for c in OPCOES}


def reversao_mudar():
    """1.3, primeira metade: parte do padrão e faz 100 mudanças, uma a uma."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)
    atual = foto_de_valores()
    Path("/tmp/inicial.json").write_text(json.dumps(atual))
    shutil.copy(ajustes, "/tmp/inicial-ajustes.json")
    confere("1.3: partida sem nenhuma escolha", ler() == {}, ajustes.read_text())
    antes = len(json.loads(sh(CONFIG, "listar")))
    sorte = random.Random(2026)
    for _ in range(100):
        chave = sorte.choice(list(OPCOES))
        atual[chave] = sorte.choice([v for v in OPCOES[chave] if v != atual[chave]])
        mudar(chave, atual[chave])
        time.sleep(0.7)
    time.sleep(2)
    agora = foto_de_valores()
    confere("1.3: as 100 mudanças foram aplicadas", agora == atual, {c: (agora[c], atual[c]) for c in atual if agora[c] != atual[c]})
    novas = len(json.loads(sh(CONFIG, "listar"))) - antes
    confere(f"1.3: histórico guardou as mudanças ({novas} entradas)", novas >= 90, novas)
    ipc("ajustes", "abrir", "historico")
    time.sleep(3)


def reversao_voltar():
    """1.3, segunda metade: "Restaurar tudo" (o mesmo comando do botão) e a comparação byte a byte."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(4)
    inicial = Path("/tmp/inicial-ajustes.json").read_bytes()
    confere("1.3: restaurar tudo volta o arquivo byte a byte", ajustes.read_bytes() == inicial, ajustes.read_text())
    confere("1.3: nenhum tema.json ou hypr.lua sobrou", not (usuario / "tema.json").exists() and not (usuario / "hypr.lua").exists())
    esperado = json.loads(Path("/tmp/inicial.json").read_text())
    agora = foto_de_valores()
    confere("1.3: a tela volta aos valores iniciais", agora == esperado, {c: (agora[c], esperado[c]) for c in agora if agora[c] != esperado[c]})
    # Desfazer em vários passos.
    for chave, v in (("cantos", "quadrado"), ("barraTopo", True), ("destaque", "#7455b5")):
        mudar(chave, v)
        time.sleep(1)
    for _ in range(3):
        sh(CONFIG, "desfazer", check=True)
        time.sleep(1)
    time.sleep(2)
    confere("1.3: desfazer três vezes volta três passos", ler() == {} and valor("cantos") == "padrao" and valor("barraTopo") is False, ajustes.read_text())


def tecla_antes():
    mudar("barraTopo", True)
    confere("1.3: antes do atalho a barra está em cima", ate(lambda: ler().get("barraTopo") is True, 10))
    time.sleep(1)


def tecla_depois():
    confere("1.3: Super+Ctrl+Z desfaz a última mudança", ate(lambda: valor("barraTopo") is False and "barraTopo" not in ler(), 10), ajustes.read_text())


def seguro_preparar():
    """1.4: uma configuração que trava a interface de propósito."""
    mudar("destaque", "#3a6ea8")
    ate(lambda: ler().get("destaque") == "#3a6ea8", 10)
    confere("1.4: estado bom antes (guardado como última que funcionou)", reiniciar() and ate(
        lambda: json.loads((estado / "ultima-boa/ajustes.json").read_text())["mudancas"].get("destaque") == "#3a6ea8", 30))
    raiz("travar")
    fechar()
    ajustes.write_text('{"formato":2,"mudancas":{"destaque":"#a8531f","bloqueioMensagem":"TRAVAR"}}\n')
    if pronto_marca.exists():
        pronto_marca.rename(roda / "cxos-pronto.antes")
    na_sessao("/usr/lib/cxos/iniciar")


def seguro_esperar():
    comeco = time.time()
    entrou = ate(lambda: (estado / "seguro").exists() and pronto_marca.exists(), 420)
    confere(f"1.4: três falhas ligam o modo seguro ({int(time.time() - comeco)} s)", entrou,
            f"tentativas={sh('cat', str(estado / 'tentativas'))}")
    time.sleep(4)
    confere("1.4: o arquivo da pessoa continua igual", "TRAVAR" in ajustes.read_text(), ajustes.read_text())
    copia = Path((estado / "seguro").read_text()) if (estado / "seguro").exists() else Path("/nao")
    confere("1.4: há uma cópia à parte", (copia / "ajustes.json").exists() and "TRAVAR" in (copia / "ajustes.json").read_text(), copia)
    confere("1.4: abriu com o padrão", valor("destaque") == "#2b2d31" and valor("bloqueioMensagem") == "", (valor("destaque"), valor("bloqueioMensagem")))
    confere("1.4: a janela do modo seguro aparece", "Modo seguro" in sh("hyprctl", "clients"), sh("hyprctl", "clients")[:400])


def seguro_depois():
    confere("1.4: 'Voltar à última que funcionou' sai do modo seguro", ate(lambda: not (estado / "seguro").exists() and pronto_marca.exists() and valor("destaque") == "#3a6ea8", 120), valor("destaque"))
    confere("1.4: o arquivo voltou sem a linha que travava", "TRAVAR" not in ajustes.read_text(), ajustes.read_text())
    guardados = [p for p in (estado / "modo-seguro").rglob("ajustes.json") if "TRAVAR" in p.read_text()]
    confere("1.4: a configuração que travava continua guardada", bool(guardados), list((estado / "modo-seguro").iterdir()))
    raiz("destravar")
    reiniciar()


def contraste():
    """1.5: contraste baixo é recusado com mensagem clara e nada muda."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)
    monitor = avisos_comecar()
    time.sleep(1)
    mudar("corTexto", "#101010")
    time.sleep(3)
    monitor.terminate()
    confere("1.5: cor do relógio ilegível não é aplicada", valor("corTexto") == "" and "corTexto" not in ler(), (valor("corTexto"), ajustes.read_text()))
    texto = avisos()
    confere("1.5: o aviso diz o campo e o motivo", "Cor do relógio" in texto and "contraste" in texto, texto[-600:])


def recusas():
    """1.5: tipo e faixa, tema.json e hypr.lua errados; e os certos valem."""
    monitor = avisos_comecar()
    time.sleep(1)
    ajustes.write_text('{"formato":2,"mudancas":{"barraTopo":true,"relogioTamanho":99}}\n')
    time.sleep(3)
    confere("1.5: fora da faixa não aplica nada (nem o item certo)", valor("relogioTamanho") != 99 and valor("barraTopo") is False, (valor("relogioTamanho"), valor("barraTopo")))
    confere("1.5: o aviso nomeia o campo", "Relógio: tamanho" in avisos(), avisos()[-600:])
    hypr = casa / ".config/hypr/cxos-usuario.lua"
    antes = hypr.read_text()
    (usuario / "tema.json").write_text('{"cores":{"escuro":{"texto":"#222222"}}}\n')
    time.sleep(3)
    confere("1.5: tema.json ilegível é recusado", "#222222" not in hypr.read_text() and "rgb(222222)" not in hypr.read_text() and "Texto sobre" in avisos(), avisos()[-600:])
    (usuario / "tema.json").write_text('{"cores":{"escuro":{"cartao":"#101a2e"}}}\n')
    confere("camada 2: tema.json válido troca a cor", ate(lambda: "rgb(101a2e)" in hypr.read_text(), 10), antes[-300:])
    (usuario / "hypr.lua").write_text("hl.config({ general = { border_size = \n")
    time.sleep(5)
    confere("camada 2: hypr.lua com erro é recusado", "hypr.lua" in avisos(), avisos()[-600:])
    (usuario / "hypr.lua").write_text("hl.config({ general = { border_size = 3 } })\n")
    confere("camada 2: hypr.lua válido vale por cima do padrão", ate(lambda: "int: 3" in sh("hyprctl", "getoption", "general:border_size"), 15), sh("hyprctl", "getoption", "general:border_size"))
    monitor.terminate()
    ipc("ajustes", "abrir", "historico")
    time.sleep(3)


EXEMPLO = Path("/usr/share/cxos/exemplos/relogio-mundial")
PROGRAMA = "/usr/lib/cxos/componente"
documentos = casa / "Documentos"


def componentes(*ids):
    mudar("componentes", list(ids))


def estado_de(ident):
    try:
        return json.loads(ipc("componentes", "estado")).get(ident, {})
    except ValueError:
        return {}


def pecas(ident):
    return " ".join(str(p.get("texto", p.get("valor", p.get("nome", "")))) for p in estado_de(ident).get("vista", []))


def rodando(ident):
    return bool(sh("pgrep", "-f", f"cxos/componente rodar {ident}$"))


def pacote(ident, programa, extra=None):
    pasta = Path(f"/tmp/comp-{ident}")
    shutil.rmtree(pasta, ignore_errors=True)
    shutil.copytree(EXEMPLO, pasta)
    ficha = json.loads((pasta / "componente.json").read_text())
    ficha.update(id=ident, nome=ident.capitalize(), **(extra or {}))
    (pasta / "componente.json").write_text(json.dumps(ficha))
    (pasta / "principal.py").write_text(programa)
    documentos.mkdir(exist_ok=True)
    destino = documentos / f"{ident}.cxcomponente"
    sh(PROGRAMA, "empacotar", str(pasta), str(destino), check=True)
    return destino


def instalar(ident, programa):
    sh(PROGRAMA, "instalar", str(pacote(ident, programa)), "--sem-assinatura", check=True)


def comp_exemplo():
    """Camada 3: o exemplo instala com confirmação, roda na caixa, responde ao clique e segue numa API menor nova."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)
    documentos.mkdir(exist_ok=True)
    arquivo = documentos / "relogio-mundial.cxcomponente"
    sh(PROGRAMA, "empacotar", str(EXEMPLO), str(arquivo), check=True)
    info = json.loads(sh(PROGRAMA, "conferir", str(arquivo)))
    confere("1.7: o pacote sem assinatura é mostrado como sem assinatura, com as permissões", info["assinatura"] == "sem" and info["permissoes"], info)
    recusa = sh(PROGRAMA, "instalar", str(arquivo))
    confere("1.7: sem assinatura não instala sem confirmação", "confirme" in recusa, recusa)
    sh(PROGRAMA, "instalar", str(arquivo), "--sem-assinatura", check=True)
    componentes("relogio-mundial")
    confere("1.6: o exemplo aparece na barra", ate(lambda: "Tóquio" in pecas("relogio-mundial"), 20), estado_de("relogio-mundial"))
    ipc("componentes", "clicar", "relogio-mundial", "trocar")
    confere("1.6: o clique chega ao componente", ate(lambda: "Londres" in pecas("relogio-mundial"), 10), pecas("relogio-mundial"))
    pids = sh("pgrep", "-f", "componente-py /componente/principal.py$").split()
    grupo = Path(f"/proc/{pids[-1]}/cgroup").read_text().strip().split("::")[-1] if pids else ""
    limite = Path(f"/sys/fs/cgroup{grupo}/memory.max")
    achado = limite.read_text().strip() if limite.exists() else ""
    confere("1.8: o Linux limita a memória do componente a 100 MB", achado == "104857600", (grupo, achado))
    raiz("api-nova")
    componentes()
    ate(lambda: not rodando("relogio-mundial"), 10)
    componentes("relogio-mundial")
    confere("1.6: o componente da API 1.0 segue funcionando com a 1.1", ate(lambda: "Tóquio" in pecas("relogio-mundial"), 20), estado_de("relogio-mundial"))
    raiz("api-atual")


CURIOSO = """
import json, sys
for linha in sys.stdin:
    try:
        achado = open(%r).read()
    except OSError:
        achado = "bloqueado"
    print(json.dumps({"vista": [{"tipo": "texto", "valor": achado}]}), flush=True)
"""
INQUIETO = """
import time
while True:
    time.sleep(0.016)
"""
OCUPADO = "while True:\n    pass\n"
GULOSO = """
import time
guardado = []
while True:
    guardado.append(bytearray(10 * 1024 * 1024))
    time.sleep(0.05)
"""


def comp_limites():
    """1.7 e 1.8: ler arquivo sem permissão, timer de 16 ms, laço ocupado e memória sem fim."""
    documentos.mkdir(exist_ok=True)
    segredo = documentos / "segredo.txt"
    segredo.write_text("conteúdo particular")
    instalar("curioso", CURIOSO % str(segredo))
    componentes("curioso")
    confere("1.7: o componente não lê um arquivo sem permissão", ate(lambda: pecas("curioso") == "bloqueado", 20), estado_de("curioso"))
    registro = casa / ".local/state/cxos/componentes/curioso.log"
    confere("1.7: a tentativa fica registrada", ate(lambda: f"NEGADO abrir {segredo}" in registro.read_text(), 10))
    for ident, programa in (("inquieto", INQUIETO), ("ocupado", OCUPADO), ("guloso", GULOSO)):
        instalar(ident, programa)
    monitor = avisos_comecar()
    time.sleep(1)
    componentes("inquieto", "ocupado", "guloso")
    comeco = time.time()
    confere("1.8: os três componentes começam a rodar", ate(lambda: all(rodando(i) for i in ("inquieto", "ocupado", "guloso")), 15), sh("pgrep", "-af", "cxos/componente"))
    confere("1.8: o laço ocupado é pausado", ate(lambda: "processador" in estado_de("ocupado").get("pausado", ""), 60), estado_de("ocupado"))
    confere("1.8: quem pede memória sem fim é parado", ate(lambda: bool(estado_de("guloso").get("erro")), 30), estado_de("guloso"))
    confere("1.8: o timer de 16 ms é suspenso", ate(lambda: "acordou" in estado_de("inquieto").get("pausado", ""), 90), estado_de("inquieto"))
    confere(f"1.8: suspenso com aviso ({int(time.time() - comeco)} s)", ate(lambda: "Pausei o componente" in avisos(), 10), avisos()[-400:])
    confere("1.8: nenhum processo dos três continua", ate(lambda: not any(rodando(i) for i in ("inquieto", "ocupado", "guloso")) and not sh("pgrep", "-f", "/componente/principal.py"), 10), sh("pgrep", "-af", "principal.py"))
    monitor.terminate()


def comp_tela():
    """Restaurar tudo desliga os componentes; a página mostra o que cada um pede."""
    componentes("relogio-mundial")
    confere("1.3: um componente ligado roda", ate(lambda: rodando("relogio-mundial") and "Tóquio" in pecas("relogio-mundial"), 20), estado_de("relogio-mundial"))
    sh(CONFIG, "zerar", check=True)
    confere("1.3: restaurar tudo desliga os componentes", ate(lambda: not rodando("relogio-mundial"), 15))
    componentes("relogio-mundial")
    ate(lambda: "Tóquio" in pecas("relogio-mundial"), 20)
    ipc("ajustes", "abrir", "componentes")
    time.sleep(4)


TEMA = "/usr/lib/cxos/tema"


def aplicar_tema(arquivo):
    lido = json.loads(sh(TEMA, "ler", str(arquivo), check=True))
    papel = sh(TEMA, "fundo", str(arquivo)) if lido["fundo"] else ""
    return ipc("aparencia", "tema", json.dumps(lido["tema"]), " " + papel)


def tema_arquivo():
    """1.9: um tema exportado aqui vale numa conta zerada, com a imagem, e um desfazer volta tudo."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)
    documentos.mkdir(exist_ok=True)
    foto = documentos / "praia.jpg"
    sh("ffmpeg", "-loglevel", "error", "-y", "-f", "lavfi", "-i", "gradients=s=1280x800:c0=0x1d3557:c1=0x2a9d8f", "-frames:v", "1", str(foto), check=True)
    aparencia = {"tema": "escuro", "destaque": "#27793f", "cantos": "arredondado", "barraTopo": True, "papel": str(foto)}
    dados = {"cxtema": 1, "nome": "Verde-mar", "autor": "Ana", "versao": "1.0", "licenca": "CC0-1.0",
             "aparencia": {k: v for k, v in aparencia.items() if k != "papel"}, "cores": {"escuro": {"cartao": "#12261f"}}, "raio": {"janela": 20}}
    arquivo = documentos / "verde-mar.cxtema"
    subprocess.run([TEMA, "criar", str(arquivo), str(foto)], input=json.dumps(dados), text=True, check=True)
    foto.rename(documentos / "praia-guardada.jpg")  # a "outra máquina" não tem a foto original
    antes = ajustes.read_bytes()
    erro = aplicar_tema(arquivo)
    confere("1.9: o tema aplica os ajustes", erro == "" and ate(lambda: ler().get("destaque") == "#27793f" and valor("barraTopo") is True, 15), (erro, ajustes.read_text()))
    confere("1.9: a imagem vai junto com o tema", ate(lambda: str(casa / ".local/share/cxos/temas") in str(valor("papel")), 10), valor("papel"))
    hypr = casa / ".config/hypr/cxos-usuario.lua"
    confere("1.9: as cores do tema chegam às janelas", ate(lambda: "rgb(12261f)" in hypr.read_text(), 10))
    time.sleep(4)
    Path("/tmp/antes-do-tema.json").write_bytes(antes)


def tema_desfazer():
    sh(CONFIG, "desfazer", check=True)
    antes = Path("/tmp/antes-do-tema.json").read_bytes()
    confere("1.9: um desfazer volta o tema inteiro", ate(lambda: ajustes.read_bytes() == antes and not (usuario / "tema.json").exists() and valor("papel") == "", 15), ajustes.read_text())
    ruim = {"cxtema": 1, "nome": "Ruim", "autor": "x", "versao": "1", "licenca": "x", "cores": {"escuro": {"texto": "#0b0c0f"}}}
    erro = ipc("aparencia", "tema", json.dumps(ruim), " ")
    confere("1.5: tema com texto da cor do fundo é recusado com mensagem", "contraste" in erro and not (usuario / "tema.json").exists(), erro)


def dev_ligar():
    """Modo desenvolvedor: a cópia da pessoa vale; se ela travar, o modo seguro volta à do sistema."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)
    copia = casa / ".config/cxos/interface"
    sh("/usr/lib/cxos/desenvolvedor", "ligar", check=True)
    atalhos = copia / "cx/Atalhos.qml"
    texto = atalhos.read_text()
    alvo = 'target: "aparencia"'
    atalhos.write_text(texto.replace(alvo, 'function minha(): string { return "minha-mudanca"; }\n\n        ' + alvo))
    fechar()
    abrir()
    confere("código: no modo desenvolvedor abre a cópia da pessoa", (estado / "interface").read_text().strip() == str(copia / "cx.qml"), (estado / "interface").read_text())
    confere("código: a mudança feita na cópia vale", sh("/usr/lib/cxos/ipc", "aparencia", "minha") == "minha-mudanca", sh("/usr/lib/cxos/ipc", "aparencia", "minha"))
    principal = copia / "cx.qml"
    principal.write_text(principal.read_text().replace("ShellRoot {", "ShellRoot {\n    readonly property bool travada: { while (true) {} }\n", 1))
    fechar()
    if pronto_marca.exists():
        pronto_marca.rename(roda / "cxos-pronto.antes")
    na_sessao("/usr/lib/cxos/iniciar")
    confere("código: cópia que trava leva ao modo seguro", ate(lambda: (estado / "seguro").exists() and pronto_marca.exists(), 420))
    time.sleep(3)
    confere("código: o modo seguro usa a interface do sistema", (estado / "interface").read_text().strip() == CX, (estado / "interface").read_text())
    confere("código: a cópia da pessoa continua lá", "travada" in principal.read_text())
    sh("/usr/lib/cxos/desenvolvedor", "desligar", check=True)
    sh(CONFIG, "seguro", "tentar", check=True)
    reiniciar()
    confere("código: desligado, volta a do sistema", (estado / "interface").read_text().strip() == CX and not (estado / "seguro").exists(), (estado / "interface").read_text())


def api_script():
    """1.6: um script usa só os comandos públicos "cxos api"."""
    sh(CONFIG, "zerar", check=True)
    time.sleep(3)

    def api(*args):
        r = subprocess.run(["cxos", "api", *args], capture_output=True, text=True)
        return r.returncode, r.stdout.strip(), r.stderr.strip()

    confere("1.6: o script lê a versão e um ajuste", api("versao")[1] == "1.0" and api("ler", "destaque")[1] == '"#2b2d31"', api("ler", "destaque"))
    r = api("mudar", "destaque", "#3a6ea8")
    confere("1.6: o script muda um ajuste e ele é gravado", r[0] == 0 and ate(lambda: ler().get("destaque") == "#3a6ea8", 10), r)
    r = api("mudar", "corTexto", "#101010")
    time.sleep(2)
    confere("1.6: o comando recusa contraste baixo e diz o motivo", r[0] == 1 and "contraste" in r[2] and "corTexto" not in ler(), r)
    r = api("mudar", "relogioTamanho", "9")
    confere("1.6: o comando recusa valor fora da faixa", r[0] == 1 and "relogioTamanho" not in ler(), r)
    r = api("restaurar", "destaque")
    confere("1.6: o script restaura o padrão", r[0] == 0 and ate(lambda: "destaque" not in ler(), 10), r)
    exemplo = Path("/tmp/barra.sh")
    exemplo.write_text('if [ "$(cxos api ler barraCentro)" = true ]; then cxos api mudar barraCentro false; else cxos api mudar barraCentro true; fi\n')
    sh("sh", str(exemplo), check=True)
    confere("1.6: o exemplo de script do guia funciona", ate(lambda: ler().get("barraCentro") is False, 10), ajustes.read_text())


ETAPAS = {f.__name__.replace("_", "-"): f for f in (inicio, separacao, reversao_mudar, reversao_voltar, tecla_antes, tecla_depois,
                                                     seguro_preparar, seguro_esperar, seguro_depois, contraste, recusas,
                                                     comp_exemplo, comp_limites, comp_tela, tema_arquivo, tema_desfazer, api_script, dev_ligar)}

if __name__ == "__main__":
    etapa = sys.argv[1]
    sessao()
    try:
        ETAPAS[etapa]()
    except Exception as erro:  # sem isto uma falha do teste passaria calada
        confere(f"{etapa}: o teste terminou", False, repr(erro))
