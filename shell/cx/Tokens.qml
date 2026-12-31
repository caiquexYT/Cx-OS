pragma Singleton

// GERADO por design/gerar.py a partir de design/tokens.json. Não edite aqui.
import QtQuick
import Quickshell

Singleton {
    readonly property var claro: ({"fundo": "#f3f3f3", "lateral": "#eeeeee", "cartao": "#ffffff", "fundoAlto": "#e9e9e9", "linha": "#e0e0e0", "linhaForte": "#868686", "texto": "#1a1a1a", "textoFraco": "#525252", "textoInativo": "#9d9d9d", "sucesso": "#1d7038", "aviso": "#855000", "perigo": "#b3261e"})
    readonly property var escuro: ({"fundo": "#202020", "lateral": "#1c1c1c", "cartao": "#2b2b2b", "fundoAlto": "#333333", "linha": "#3b3b3b", "linhaForte": "#8a8a8a", "texto": "#ffffff", "textoFraco": "#c5c5c5", "textoInativo": "#717171", "sucesso": "#6fcf8b", "aviso": "#e6b35a", "perigo": "#ff9089"})
    readonly property var destaques: [["#2b2d31", "slate", "Preto e branco", "#e8e8ea"], ["#3a6ea8", "blue", "Azul", "#84b1e3"], ["#7455b5", "purple", "Roxo", "#b59be8"], ["#b8405a", "pink", "Rosa", "#f095aa"], ["#a8531f", "orange", "Laranja", "#eb9c69"], ["#27793f", "green", "Verde", "#72c48a"], ["#565f6e", "slate", "Cinza-azulado", "#aab3c2"]]
    readonly property int raioControle: 4
    readonly property int raioJanela: 8
    readonly property int raioDialogo: 8
    readonly property int tempoRapido: 120
    readonly property int tempoPadrao: 200
    readonly property int tempoEnfase: 240
    readonly property int tempoSaida: 150
    readonly property int tempoMaximo: 320
    readonly property string familia: "Open Sans"
    readonly property var densidades: ({"compacta": 0.875, "normal": 1, "confortavel": 1.125})
}
