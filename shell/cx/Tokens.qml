pragma Singleton

// GERADO por design/gerar.py a partir de design/tokens.json. Não edite aqui.
import QtQuick
import Quickshell

Singleton {
    readonly property var claro: ({"fundo": "#f5f6f8", "lateral": "#eceef2", "cartao": "#ffffff", "fundoAlto": "#e8eaef", "linha": "#dfe2e7", "linhaForte": "#868c98", "texto": "#1b1d21", "textoFraco": "#535863", "textoInativo": "#9aa0aa", "sucesso": "#1d7038", "aviso": "#855000", "perigo": "#b3261e"})
    readonly property var escuro: ({"fundo": "#0b0c0f", "lateral": "#101114", "cartao": "#16171b", "fundoAlto": "#1f2025", "linha": "#2a2b31", "linhaForte": "#74767e", "texto": "#f2f3f5", "textoFraco": "#a9abb3", "textoInativo": "#5f626a", "sucesso": "#6fcf8b", "aviso": "#e6b35a", "perigo": "#ff9089"})
    readonly property var estilos: ({"fluent": {"raio": {"controle": 4, "janela": 8, "dialogo": 8}, "cor": {"claro": {"fundo": "#f3f3f3", "lateral": "#eeeeee", "cartao": "#ffffff", "fundoAlto": "#e9e9e9", "linha": "#e0e0e0", "linhaForte": "#868686", "texto": "#1a1a1a", "textoFraco": "#525252", "textoInativo": "#9d9d9d"}, "escuro": {"fundo": "#202020", "lateral": "#1c1c1c", "cartao": "#2b2b2b", "fundoAlto": "#333333", "linha": "#3b3b3b", "linhaForte": "#8a8a8a", "texto": "#ffffff", "textoFraco": "#c5c5c5", "textoInativo": "#717171"}}}, "adwaita": {"raio": {"controle": 9, "janela": 15, "dialogo": 18}, "cor": {"claro": {"fundo": "#fafafb", "lateral": "#ebebed", "cartao": "#ffffff", "fundoAlto": "#e6e6e9", "linha": "#dcdcdf", "linhaForte": "#77767b", "texto": "#1d1d20", "textoFraco": "#4f4f53", "textoInativo": "#9a9996"}, "escuro": {"fundo": "#222226", "lateral": "#2e2e32", "cartao": "#36363a", "fundoAlto": "#414145", "linha": "#4a4a4f", "linhaForte": "#9a9996", "texto": "#ffffff", "textoFraco": "#d0cfcc", "textoInativo": "#77767b"}}}, "breeze": {"raio": {"controle": 5, "janela": 6, "dialogo": 7}, "cor": {"claro": {"fundo": "#eff0f1", "lateral": "#e3e5e7", "cartao": "#fcfcfc", "fundoAlto": "#e2e4e6", "linha": "#cfd2d4", "linhaForte": "#757c80", "texto": "#232629", "textoFraco": "#4b5258", "textoInativo": "#a0a1a3"}, "escuro": {"fundo": "#1b1e20", "lateral": "#202326", "cartao": "#2a2e32", "fundoAlto": "#31363b", "linha": "#3b4045", "linhaForte": "#7f8c8d", "texto": "#fcfcfc", "textoFraco": "#bdc3c7", "textoInativo": "#6e7175"}}}})
    readonly property var destaques: [["#2b2d31", "slate", "Preto e branco", "#e8e8ea"], ["#3a6ea8", "blue", "Azul", "#84b1e3"], ["#7455b5", "purple", "Roxo", "#b59be8"], ["#b8405a", "pink", "Rosa", "#f095aa"], ["#a8531f", "orange", "Laranja", "#eb9c69"], ["#27793f", "green", "Verde", "#72c48a"], ["#565f6e", "slate", "Cinza-azulado", "#aab3c2"]]
    readonly property int raioControle: 8
    readonly property int raioJanela: 12
    readonly property int raioDialogo: 16
    readonly property int tempoRapido: 120
    readonly property int tempoPadrao: 200
    readonly property int tempoEnfase: 240
    readonly property int tempoSaida: 150
    readonly property int tempoMaximo: 320
    readonly property string familia: "Inter"
    readonly property var densidades: ({"compacta": 0.875, "normal": 1, "confortavel": 1.125})
}
