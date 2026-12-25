pragma Singleton

// GERADO por design/gerar.py a partir de design/tokens.json. Não edite aqui.
import QtQuick
import Quickshell

Singleton {
    readonly property var claro: ({"fundo": "#f5f6f8", "lateral": "#eceef2", "cartao": "#ffffff", "fundoAlto": "#e8eaef", "linha": "#dfe2e7", "linhaForte": "#868c98", "texto": "#1b1d21", "textoFraco": "#535863", "textoInativo": "#9aa0aa", "sucesso": "#1d7038", "aviso": "#855000", "perigo": "#b3261e"})
    readonly property var escuro: ({"fundo": "#202024", "lateral": "#1a1a1e", "cartao": "#2b2b30", "fundoAlto": "#35353b", "linha": "#404047", "linhaForte": "#7d808a", "texto": "#f2f3f5", "textoFraco": "#b6b9c1", "textoInativo": "#6f727b", "sucesso": "#6fcf8b", "aviso": "#e6b35a", "perigo": "#ff9089"})
    readonly property var destaques: [["#3a6ea8", "blue", "Azul", "#84b1e3"], ["#7455b5", "purple", "Roxo", "#b59be8"], ["#b8405a", "pink", "Rosa", "#f095aa"], ["#a8531f", "orange", "Laranja", "#eb9c69"], ["#27793f", "green", "Verde", "#72c48a"], ["#565f6e", "slate", "Cinza", "#aab3c2"]]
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
