pragma Singleton

// Os mesmos valores para todas as superfícies (D8, D9). Cores, raios e tempos vêm de
// design/tokens.json (Tokens.qml é gerado); aqui se escolhe o tema, o material e o movimento.
import QtQuick
import Quickshell
import qs.cx
import "Regras.js" as Regras

Singleton {
    readonly property bool escuro: Preferencias.escuro
    // Os de design/tokens.json com o que o tema.json da pessoa trocar.
    readonly property var cores: Preferencias.cores
    readonly property var tema: Preferencias.temaUsuario
    readonly property color fundo: cores.fundo
    readonly property color lateral: cores.lateral
    readonly property color cartao: cores.cartao
    readonly property color fundoAlto: cores.fundoAlto
    readonly property color linha: Preferencias.altoContraste ? texto : cores.linha
    readonly property color linhaForte: Preferencias.altoContraste ? texto : cores.linhaForte
    readonly property color texto: Preferencias.altoContraste ? (escuro ? "#ffffff" : "#000000") : cores.texto
    readonly property color textoFraco: Preferencias.altoContraste ? texto : cores.textoFraco
    readonly property color textoInativo: cores.textoInativo
    readonly property color sucesso: cores.sucesso
    readonly property color aviso: cores.aviso
    readonly property color perigo: cores.perigo
    // "Preto e branco" (o padrão): preto no tema claro, branco no escuro.
    readonly property bool neutro: Preferencias.destaque === Tokens.destaques[0][0]
    readonly property color destaque: neutro && escuro ? Tokens.destaques[0][3] : Preferencias.destaque
    // Sobre o destaque: letra branca ou escura, a que se lê melhor (vale para qualquer cor escolhida).
    readonly property color destaqueContraste: Regras.sobre(`${destaque}`)
    // No escuro o destaque clareia; uma cor fora da lista é ajustada até o texto se ler no cartão.
    readonly property var pronta: Tokens.destaques.find(d => d[0] === Preferencias.destaque)
    readonly property color destaqueTexto: !pronta ? Regras.legivel(`${destaque}`, `${cartao}`, 4.5) : escuro ? pronta[3] : Qt.darker(destaque, 1.2)
    readonly property color foco: escuro || Regras.contraste(`${destaque}`, `${cartao}`) < 3 ? destaqueTexto : destaque
    readonly property color selecao: Qt.alpha(destaque, escuro ? 0.35 : 0.16)
    // Barra e menu: sólido (padrão), tingido pela cor do papel de parede, ou vidro (desfocado).
    readonly property color superficie: escuro ? cores.lateral : cores.fundo
    readonly property color vidro: Preferencias.materialAtivo === "vidro" ? Qt.alpha(superficie, Preferencias.opacidadeVidro) : Preferencias.materialAtivo === "tingido" ? Qt.tint(superficie, Qt.alpha(Preferencias.corPapel, 0.14)) : superficie
    readonly property real fator: Preferencias.cantos === "quadrado" ? 0.25 : Preferencias.cantos === "arredondado" ? 1.5 : 1
    readonly property var raios: Tokens.estilos[Preferencias.estilo]?.raio ?? ({})
    readonly property int raio: (tema.raio?.controle ?? raios.controle ?? Tokens.raioControle) * fator
    readonly property int raioJanela: (tema.raio?.janela ?? raios.janela ?? Tokens.raioJanela) * fator
    readonly property int raioDialogo: (tema.raio?.dialogo ?? raios.dialogo ?? Tokens.raioDialogo) * fator
    // Densidade: 0,875 compacta, 1 normal, 1,125 confortável.
    readonly property real densidade: tema.densidade?.[Preferencias.densidade] ?? Tokens.densidades[Preferencias.densidade] ?? 1
    readonly property int duracao: Preferencias.movimentoAtivo === "nenhum" ? 0 : Preferencias.movimentoAtivo === "reduzido" ? (tema.movimento?.rapido ?? Tokens.tempoRapido) : (tema.movimento?.padrao ?? Tokens.tempoPadrao)
    // Símbolos da interface: Material Symbols (desenho e preenchimento) ou a fonte do visual pronto
    // (ferramentas/fontes-icones.py), que troca os mesmos nomes por outros desenhos.
    readonly property var visuais: ({ fluent: "Cx Fluent", adwaita: "Cx Adwaita", breeze: "Cx Breeze" })
    readonly property string simbolos: visuais[Preferencias.estilo] ?? "Material Symbols " + (({ arredondado: "Rounded", reto: "Sharp" })[Preferencias.simbolos] ?? "Outlined")
    readonly property var eixosSimbolos: ({ FILL: Preferencias.simbolosCheios ? 1 : 0 })
    readonly property font fonte: Qt.font({ family: Preferencias.fonte, pixelSize: 13 })

    readonly property FontLoader fonteFluent: FontLoader { source: Quickshell.shellPath("assets/fontes/cx-fluent.otf") }
    readonly property FontLoader fonteAdwaita: FontLoader { source: Quickshell.shellPath("assets/fontes/cx-adwaita.otf") }
    readonly property FontLoader fonteBreeze: FontLoader { source: Quickshell.shellPath("assets/fontes/cx-breeze.otf") }
}
