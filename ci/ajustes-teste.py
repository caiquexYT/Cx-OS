#!/usr/bin/env python3
"""Cada ajuste com efeito fora da interface chega lá quando só a propriedade muda, como nos botões dos
painéis (o comando "aparencia mudar" reaplica tudo e esconderia um aviso esquecido). Precisa do PySide6."""
import os
import pathlib
import shutil
import sys
import tempfile

os.environ["QT_QPA_PLATFORM"] = "offscreen"
from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlComponent, QQmlEngine

raiz = pathlib.Path(__file__).resolve().parent.parent
# Só o que Preferencias.qml usa do Quickshell: os comandos e os arquivos gravados ficam numa lista.
falsos = {
    "Quickshell": {
        "singleton Quickshell": 'QtObject { property var feito: []\nfunction env(n) { return n === "HOME" ? "/home/teste" : ""; }\n'
        'function shellPath(p) { return "/cx/" + p; }\nfunction execDetached(c) { feito.push(c.join(" ")); } }',
        "Singleton": "QtObject { default property list<QtObject> filhos }",
        "SystemClock": "QtObject { enum Precisao { Hours }\nproperty int precision\nproperty int hours: 12 }",
    },
    "Quickshell/Io": {
        "FileView": "QtObject { property string path; property bool blockLoading; property bool blockWrites; property bool preload; property bool printErrors; property bool watchChanges; property bool blockAllReads\n"
        "signal fileChanged; signal loadFailed\n"
        "default property list<QtObject> filhos; signal saved; signal loaded; signal adapterUpdated\n"
        'function setText(t) { Quickshell.feito.push("gravar " + path + " " + t); }\nfunction text() { return ""; } function reload() {} function writeAdapter() {} }',
        "Process": "QtObject { property bool running; property var command; property var stdout; property bool stdinEnabled\n"
        "signal exited(int codigo); signal started; function write(t) {} }",
        "JsonAdapter": "QtObject {}",
        "StdioCollector": "QtObject { property string text; property bool waitForEnd; signal streamFinished }",
    },
    "Quickshell/Services/UPower": {"singleton UPower": "QtObject { property bool onBattery: false; property var displayDevice: null }"},
}

CASOS = r"""
import QtQuick
import Quickshell
import qs.cx

QtObject {
    property string resultado: ""
    Component.onCompleted: {
        Preferencias.pronto = true;
        const roxo = Tokens.destaques[2];
        // chave, valor, o que deve sair ao mudar, o que deve sair ao voltar ao de fábrica
        const casos = [
            ["tema", "claro", ["color-scheme default", "cx_claro = true"], ["color-scheme prefer-dark", "cx_claro = false"]],
            ["destaque", roxo[0], ["accent-color " + roxo[1]], ["accent-color slate"]],
            ["altoContraste", true, ["high-contrast true"], ["high-contrast false"]],
            ["textoEscala", 1.5, ["text-scaling-factor 1.5"], ["text-scaling-factor 1"]],
            ["cursorTamanho", 48, ["cursor-size 48", "setcursor Adwaita 48", "cx_cursor = 48"], ["cursor-size 24", "cx_cursor = 24"]],
            ["fonte", "Noto Serif", ["font-name Noto Serif 11", 'cx_fonte = "Noto Serif"'], ["font-name Open Sans 11", 'cx_fonte = "Open Sans"']],
            ["temaIcones", "Adwaita", ["icon-theme Adwaita", 'cx_icones = "Adwaita"'], ["icon-theme Papirus", 'cx_icones = "Papirus"']],
            ["material", "vidro", ["cx_opaco = false"], ["cx_opaco = true"]],
            ["movimento", "nenhum", ['cx_movimento = "nenhum"'], ['cx_movimento = "normal"']],
            ["cantos", "quadrado", ['cx_cantos = "quadrado"'], ['cx_cantos = "padrao"']],
            ["sombras", true, ["cx_sombras = true"], ["cx_sombras = false"]],
            ["opacidadeJanelas", 0.8, ["cx_opacidade = 0.8"], ["cx_opacidade = 1"]],
            ["borda", 3, ["cx_borda = 3"], ["cx_borda = 1"]],
            ["bordaDestaque", true, ['cx_borda_cor = "'], ["cx_borda_cor = nil"]],
            ["tituloAltura", "grande", ["cx_titulo = 44"], ["cx_titulo = 36"]],
            ["botoesEsquerda", true, ['cx_botoes = "left"'], ['cx_botoes = "right"']],
            ["tituloCentro", true, ["cx_titulo_centro = true"], ["cx_titulo_centro = false"]],
            ["papel", "/home/teste/foto.jpg", ["gblur"], []]
        ];
        const falhas = [];
        for (const [chave, valor, ida, volta] of casos) {
            for (const [v, textos] of [[valor, ida], [Preferencias.fabrica[chave], volta]]) {
                Quickshell.feito = [];
                Preferencias[chave] = v;
                // o último arquivo gravado é o que vale
                const arquivo = Quickshell.feito.filter(f => f.indexOf("cxos-usuario.lua") >= 0).slice(-1)[0] ?? "";
                const comandos = Quickshell.feito.filter(f => f.indexOf("gravar ") !== 0).join("\n");
                for (const t of textos) {
                    const onde = t.indexOf("cx_") === 0 ? arquivo : comandos;
                    if (onde.indexOf(t) < 0)
                        falhas.push(chave + " = " + v + ": faltou " + t);
                }
            }
        }
        resultado = falhas.length ? falhas.join("\n") : "OK " + casos.length;
    }
}
"""

with tempfile.TemporaryDirectory() as d:
    d = pathlib.Path(d)
    for modulo, tipos in falsos.items():
        pasta = d / modulo
        pasta.mkdir(parents=True, exist_ok=True)
        qmldir = [f"module {modulo.replace('/', '.')}"]
        for nome, corpo in tipos.items():
            curto = nome.split()[-1]
            unico = nome.startswith("singleton ")
            cabeca = ("pragma Singleton\n" if unico else "") + "import QtQuick\n" + ("import Quickshell\n" if curto == "FileView" else "")
            (pasta / f"{curto}.qml").write_text(cabeca + corpo + "\n")
            qmldir.append(f"{'singleton ' if unico else ''}{curto} 1.0 {curto}.qml")
        (pasta / "qmldir").write_text("\n".join(qmldir) + "\n")
    cx = d / "qs" / "cx"
    cx.mkdir(parents=True)
    for nome in ("Preferencias", "Tokens"):
        shutil.copy(raiz / "shell" / "cx" / f"{nome}.qml", cx / f"{nome}.qml")
    shutil.copy(raiz / "shell" / "cx" / "Regras.js", cx / "Regras.js")
    (cx / "qmldir").write_text("module qs.cx\nsingleton Preferencias 1.0 Preferencias.qml\nsingleton Tokens 1.0 Tokens.qml\n")

    app = QGuiApplication(sys.argv[:1])
    motor = QQmlEngine()
    motor.addImportPath(str(d))
    c = QQmlComponent(motor)
    c.setData(CASOS.encode(), QUrl.fromLocalFile(str(d / "teste.qml")))
    o = c.create()
    if o is None:
        sys.exit("FALHOU não carregou: " + c.errorString())
    r = o.property("resultado")
    if not r.startswith("OK "):
        sys.exit("FALHOU ajustes com efeito fora da interface:\n" + (r or "o teste parou no meio (erro de QML acima)"))
    print(f"PASSOU {r[3:]} ajustes aplicam o efeito só com a mudança da propriedade, na ida e na volta")
