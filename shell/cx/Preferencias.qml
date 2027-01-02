pragma Singleton

// Escolhas da pessoa, em ~/.config/cxos/usuario/: ajustes.json guarda só o que difere do padrão,
// tema.json troca cores e cantos, hypr.lua traz regras próprias. Cada mudança passa por Regras.js e
// entra no histórico (/usr/lib/cxos/config). Daqui saem os arquivos que o Hyprland
// (~/.config/hypr/cxos-usuario.lua) e o hypridle (~/.config/hypr/hypridle.conf) leem.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.cx
import "Regras.js" as Regras

Singleton {
    id: root

    // No pendrive o usuário não tem senha, então a tela nunca trava (ficaria sem destravar).
    readonly property bool aoVivo: Quickshell.env("CXOS_AO_VIVO") === "1"
    property bool temWindows: false // Windows no menu de arranque da placa-mãe (UEFI)
    function reiniciarNoWindows() {
        Quickshell.execDetached(["pkexec", "/usr/lib/cxos/windows", "reiniciar"]);
    }
    readonly property string config: `${Quickshell.env("HOME")}/.config`
    readonly property string comando: `qs -p ${Quickshell.shellPath("cx.qml")} ipc call`

    property alias tema: dados.tema // "auto" (claro de dia, escuro das 18h às 6h), "claro" ou "escuro"
    readonly property bool escuro: tema === "escuro" || (tema === "auto" && (hora.hours < 6 || hora.hours >= 18))
    property alias papel: dados.papel
    property alias animarFundo: dados.animarFundo
    property alias corFundo: dados.corFundo // vazio = a cor de destaque
    property alias corTexto: dados.corTexto // vazio = conforme o tema
    property alias mostrarDiaHora: dados.mostrarDiaHora
    property alias relogioDia: dados.relogioDia
    property alias relogioData: dados.relogioData
    property alias relogioHora: dados.relogioHora
    property alias relogioSegundos: dados.relogioSegundos
    property alias relogioEstilo: dados.relogioEstilo // "tracado", "fina", "forte" ou "mono"
    property alias relogioTamanho: dados.relogioTamanho
    property alias relogioOpacidade: dados.relogioOpacidade
    property alias relogioSombra: dados.relogioSombra
    property alias relogioX: dados.relogioX // fração da tela: centro do relógio
    property alias relogioY: dados.relogioY // fração da tela: topo do relógio
    property alias relogioTravado: dados.relogioTravado

    function restaurarRelogio() {
        restaurarParte("relogio");
    }
    property alias material: dados.material // "solido", "tingido" ou "vidro"
    property alias movimento: dados.movimento // "normal", "reduzido" ou "nenhum"
    property alias densidade: dados.densidade // "compacta", "normal" ou "confortavel"
    property alias cantos: dados.cantos // "quadrado", "padrao" ou "arredondado"
    property alias sombras: dados.sombras
    property alias desenho: dados.desenho // "auto", "placa" ou "processador"
    property alias bandeja: dados.bandeja // ícones de programas do Windows na barra
    property alias economiaBateria: dados.economiaBateria // 0 = sem economia automática

    // Níveis de leveza (Ajustes > Desempenho). Cada chave também tem o seu próprio controle.
    readonly property var niveis: ({
            "completo": { animarFundo: true, movimento: "normal", material: "solido", sombras: false, mostrarDiaHora: true, desenho: "auto", bandeja: true, economiaBateria: 20 },
            "leve": { animarFundo: false, movimento: "reduzido", material: "solido", sombras: false, opacidadeJanelas: 1, mostrarNotas: false, mostrarUso: false, mostrarCalendario: false, mostrarMusica: false, mostrarFotos: false, desenho: "auto", bandeja: true, economiaBateria: 40 },
            "maximo": { animarFundo: false, movimento: "nenhum", material: "solido", sombras: false, opacidadeJanelas: 1, mostrarDiaHora: false, mostrarNotas: false, mostrarUso: false, mostrarCalendario: false, mostrarMusica: false, mostrarFotos: false, desenho: "auto", bandeja: false, economiaBateria: 100 }
        })
    readonly property string nivel: ["maximo", "leve", "completo"].find(n => Object.keys(niveis[n]).every(c => root[c] === niveis[n][c])) ?? ""

    function aplicarNivel(nome) {
        for (const c in niveis[nome])
            root[c] = niveis[nome][c];
    }

    // Há placa de vídeo com 3D? null até saber.
    property var temPlaca: null
    readonly property var peloProcessador: desenho === "processador" ? true : desenho === "placa" ? false : temPlaca === null ? null : !temPlaca
    property alias barraTopo: dados.barraTopo
    // Economia automática: bateria baixa ou pouca memória livre desligam o vidro e encurtam o movimento.
    property bool poucaMemoria: false
    readonly property bool economia: economiaBateria > 0 && (poucaMemoria || (UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) * 100 <= economiaBateria))
    readonly property string materialAtivo: economia && material === "vidro" ? "solido" : material
    readonly property string movimentoAtivo: economia && movimento === "normal" ? "reduzido" : movimento
    readonly property bool reduzirMovimento: movimentoAtivo !== "normal"
    property color corPapel: destaque // cor média do papel de parede, para o material tingido
    property alias teclado: dados.teclado
    property alias bloquearMin: dados.bloquearMin
    property alias telaMin: dados.telaMin
    property alias telas: dados.telas
    property alias atalhos: dados.atalhos
    property alias destaque: dados.destaque
    property alias altoContraste: dados.altoContraste
    property alias cursorTamanho: dados.cursorTamanho
    property alias textoEscala: dados.textoEscala
    property alias luzNoturna: dados.luzNoturna
    property alias temperaturaNoturna: dados.temperaturaNoturna
    property alias suspenderMin: dados.suspenderMin
    property alias naoPerturbe: dados.naoPerturbe
    property alias blocos: dados.blocos // ordem das configurações rápidas
    property alias componentes: dados.componentes // componentes de outras pessoas ligados (camada 3)
    property alias historicoCopia: dados.historicoCopia
    property alias avisoSegundos: dados.avisoSegundos
    property alias mostrarNotas: dados.mostrarNotas
    property alias mostrarUso: dados.mostrarUso
    property alias notasX: dados.notasX
    property alias notasY: dados.notasY
    property alias usoX: dados.usoX
    property alias usoY: dados.usoY
    property alias notas: dados.notas // texto da pessoa: fica fora dos modelos
    property alias bloqueioFundo: dados.bloqueioFundo
    property alias bloqueioData: dados.bloqueioData
    property alias bloqueioAvatar: dados.bloqueioAvatar
    property alias bloqueioRelogio: dados.bloqueioRelogio
    property alias bloqueioMensagem: dados.bloqueioMensagem
    property alias somConjunto: dados.somConjunto
    property alias somEntrada: dados.somEntrada
    property alias somAvisos: dados.somAvisos
    property alias somCaptura: dados.somCaptura
    property alias somVolume: dados.somVolume
    property alias somErro: dados.somErro
    property alias simbolos: dados.simbolos
    property alias simbolosCheios: dados.simbolosCheios
    property alias temaIcones: dados.temaIcones
    property alias mostrarCalendario: dados.mostrarCalendario
    property alias mostrarMusica: dados.mostrarMusica
    property alias mostrarFotos: dados.mostrarFotos
    property alias fotosMinutos: dados.fotosMinutos
    property alias widgetsOpacidade: dados.widgetsOpacidade
    property alias calendarioX: dados.calendarioX
    property alias calendarioY: dados.calendarioY
    property alias musicaX: dados.musicaX
    property alias musicaY: dados.musicaY
    property alias fotosX: dados.fotosX
    property alias fotosY: dados.fotosY
    property alias barraCentro: dados.barraCentro
    property alias mostrarPesquisa: dados.mostrarPesquisa
    property alias mostrarData: dados.mostrarData
    property alias segundos: dados.segundos
    property alias relogio12h: dados.relogio12h
    property alias ocultarBarra: dados.ocultarBarra
    property alias fixados: dados.fixados
    property alias mostrarRecentes: dados.mostrarRecentes
    property alias entrada: dados.entrada
    property alias inicio: dados.inicio
    property alias barraAltura: dados.barraAltura // "pequena", "normal" ou "grande"
    property alias iconeTamanho: dados.iconeTamanho
    property alias fonte: dados.fonte
    property alias opacidadeVidro: dados.opacidadeVidro
    property alias opacidadeJanelas: dados.opacidadeJanelas
    property alias borda: dados.borda // largura da borda das janelas, em pontos
    property alias bordaDestaque: dados.bordaDestaque
    property alias tituloAltura: dados.tituloAltura
    property alias botoesEsquerda: dados.botoesEsquerda
    property alias tituloCentro: dados.tituloCentro
    property alias modeloAtual: dados.modeloAtual
    property alias modelos: dados.modelos // [{ id, nome, valores }]
    // Captura e gravação de tela.
    property alias capModo: dados.capModo // "retangulo", "livre", "janela" ou "tela"
    property alias capFormato: dados.capFormato // "png" ou "jpg"
    property alias capSalvar: dados.capSalvar
    property alias capCopiar: dados.capCopiar
    property alias capPasta: dados.capPasta // vazio = Imagens/Cx OS/Capturas de tela
    property alias capAtraso: dados.capAtraso
    property alias gravFps: dados.gravFps
    property alias gravQualidade: dados.gravQualidade
    property alias gravAltura: dados.gravAltura // 0 = a resolução da tela
    property alias gravCodec: dados.gravCodec
    property alias gravFormato: dados.gravFormato
    property alias gravSistema: dados.gravSistema
    property alias gravMic: dados.gravMic
    property alias gravPasta: dados.gravPasta // vazio = Vídeos/Cx OS/Gravações de tela
    property alias fundoLigado: dados.fundoLigado // gravação em segundo plano, desligada por padrão
    property alias fundoSegundos: dados.fundoSegundos
    property alias textoIdioma: dados.textoIdioma
    property alias atualizacaoDiaria: dados.atualizacaoDiaria
    property alias atualizacaoHora: dados.atualizacaoHora
    property alias notch: dados.notch
    property alias notchMonitor: dados.notchMonitor
    property alias notchOutros: dados.notchOutros
    property alias notchLayout: dados.notchLayout
    property alias notchRecorteLargura: dados.notchRecorteLargura
    property alias notchRecorteAltura: dados.notchRecorteAltura
    property alias notchTamanho: dados.notchTamanho
    property alias notchCor: dados.notchCor
    property alias notchMidia: dados.notchMidia
    property alias notchBateria: dados.notchBateria
    property alias notchGravacao: dados.notchGravacao
    property alias notchUrgente: dados.notchUrgente
    property alias notchMidiaSegundos: dados.notchMidiaSegundos
    property alias notchBateriaSegundos: dados.notchBateriaSegundos
    property alias notchUrgenteSegundos: dados.notchUrgenteSegundos
    property alias notchTelaCheia: dados.notchTelaCheia
    property alias notchBloqueio: dados.notchBloqueio
    readonly property int tituloPixels: ({ pequena: 30, normal: 36, grande: 44 })[tituloAltura] ?? 36
    readonly property var fontes: ["Open Sans", "Inter", "Noto Sans", "Noto Serif", "Noto Sans Mono"] // todas vêm instaladas

    // Valores de fábrica dos atalhos que a pessoa pode trocar (hyprland.lua usa os mesmos).
    readonly property var atalhosPadrao: ({
            arquivos: "SUPER + E",
            bloquear: "SUPER + L",
            area: "SUPER + D",
            desfazer: "SUPER + CTRL + Z",
            visaoGeral: "SUPER + Tab",
            ajustes: "SUPER + I",
            captura: "SUPER + SHIFT + S",
            capturaPrint: "Print",
            telaInteira: "SUPER + Print",
            janelaAtiva: "ALT + Print",
            janelaEscolher: "SUPER + ALT + Print",
            gravarArea: "SUPER + SHIFT + R",
            painelGravacao: "SUPER + G",
            gravacaoRapida: "SUPER + ALT + R",
            microfoneGravacao: "SUPER + ALT + M",
            ultimosMomentos: "SUPER + ALT + G",
            textoImagem: "SUPER + SHIFT + T",
            notch: "SUPER + J"
        })

    // Cor de destaque: valor usado pela interface e o nome que os apps (libadwaita) entendem (design/tokens.json).
    readonly property var destaques: Tokens.destaques

    // Temas: os valores de fábrica da aparência e da barra. Só estas chaves entram em presets,
    // "desfazer" e arquivos de tema (que são só dados: nada é executado).
    readonly property var aparenciaPadrao: ({ tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: false, altoContraste: false, textoEscala: 1, barraCentro: true, barraTopo: false, mostrarPesquisa: true, papel: "" })
    // Os presets não trocam o papel de parede nem a barra.
    readonly property var presets: ({
            "padrao": { tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: false, altoContraste: false, textoEscala: 1 },
            "leve": { material: "solido", movimento: "nenhum", densidade: "compacta", cantos: "quadrado", sombras: false },
            "acessivel": { material: "solido", movimento: "nenhum", altoContraste: true, textoEscala: 1.25 }
        })
    // Modelos visuais (Super+C): tudo o que muda o visual. Estes são os valores de fábrica.
    readonly property var fabrica: ({ tema: "escuro", destaque: "#2b2d31", altoContraste: false, papel: "", animarFundo: true, corFundo: "",
            mostrarDiaHora: true, relogioDia: true, relogioData: true, relogioHora: true, relogioSegundos: false, relogio12h: false,
            relogioEstilo: "tracado", relogioTamanho: 1, relogioOpacidade: 1, relogioSombra: true, relogioX: 0.5, relogioY: 0.37, relogioTravado: false, corTexto: "",
            barraTopo: false, barraCentro: true, barraAltura: "normal", iconeTamanho: "normal", mostrarPesquisa: true, mostrarData: true, segundos: false, ocultarBarra: false, mostrarRecentes: true,
            cantos: "padrao", sombras: false, material: "solido", opacidadeVidro: 0.85, opacidadeJanelas: 1, movimento: "normal", densidade: "normal",
            borda: 1, bordaDestaque: false, tituloAltura: "normal", botoesEsquerda: false, tituloCentro: false,
            fonte: "Open Sans", textoEscala: 1, cursorTamanho: 24, avisoSegundos: 5,
            mostrarNotas: false, mostrarUso: false, notasX: 0.84, notasY: 0.08, usoX: 0.015, usoY: 0.08,
            bloqueioFundo: "area", bloqueioData: true, bloqueioAvatar: true, bloqueioRelogio: "normal", bloqueioMensagem: "",
            somConjunto: "nenhum", somEntrada: true, somAvisos: true, somCaptura: true, somVolume: true, somErro: true,
            simbolos: "fluent", simbolosCheios: false, temaIcones: "Papirus",
            mostrarCalendario: false, mostrarMusica: false, mostrarFotos: false, fotosMinutos: 5, widgetsOpacidade: 1,
            calendarioX: 0.84, calendarioY: 0.45, musicaX: 0.015, musicaY: 0.36, fotosX: 0.015, fotosY: 0.58,
            notch: true, notchMonitor: "", notchOutros: [], notchLayout: "barra", notchRecorteLargura: 200, notchRecorteAltura: 32, notchTamanho: "normal", notchCor: "preto",
            notchMidia: true, notchBateria: true, notchGravacao: true, notchUrgente: true, notchMidiaSegundos: 4, notchBateriaSegundos: 4, notchUrgenteSegundos: 0,
            notchTelaCheia: false, notchBloqueio: "app" })
    function valorValido(chave, v) {
        return chave in fabrica && typeof v === typeof fabrica[chave] && Regras.validar(chave, v) === "";
    }

    // Cada parte do editor de modelos (e dos Ajustes) volta sozinha ao valor de fábrica.
    readonly property var partes: ({
            cores: ["tema", "destaque", "altoContraste"],
            fundo: ["papel", "corFundo", "animarFundo"],
            relogio: ["mostrarDiaHora", "relogioDia", "relogioData", "relogioHora", "relogioSegundos", "relogio12h", "relogioEstilo", "relogioTamanho", "relogioOpacidade", "relogioSombra", "relogioX", "relogioY", "relogioTravado", "corTexto"],
            widgets: ["mostrarNotas", "mostrarUso", "mostrarCalendario", "mostrarMusica", "mostrarFotos", "fotosMinutos", "widgetsOpacidade", "notasX", "notasY", "usoX", "usoY", "calendarioX", "calendarioY", "musicaX", "musicaY", "fotosX", "fotosY"],
            bloqueio: ["bloqueioFundo", "bloqueioData", "bloqueioAvatar", "bloqueioRelogio", "bloqueioMensagem"],
            sons: ["somConjunto", "somEntrada", "somAvisos", "somCaptura", "somVolume", "somErro"],
            icones: ["simbolos", "simbolosCheios", "temaIcones"],
            barra: ["barraTopo", "barraCentro", "barraAltura", "iconeTamanho", "mostrarPesquisa", "mostrarData", "segundos", "ocultarBarra", "mostrarRecentes", "avisoSegundos"],
            janelas: ["cantos", "sombras", "material", "opacidadeVidro", "opacidadeJanelas", "borda", "bordaDestaque", "tituloAltura", "botoesEsquerda", "tituloCentro", "movimento", "densidade"],
            letras: ["fonte", "textoEscala", "cursorTamanho"],
            apps: ["fixados", "blocos", "inicio"],
            leveza: ["desenho", "bandeja", "economiaBateria"],
            componentes: ["componentes"],
            notch: ["notch", "notchMonitor", "notchOutros", "notchLayout", "notchRecorteLargura", "notchRecorteAltura", "notchTamanho", "notchCor", "notchMidia", "notchBateria", "notchGravacao",
                "notchUrgente", "notchMidiaSegundos", "notchBateriaSegundos", "notchUrgenteSegundos", "notchTelaCheia", "notchBloqueio"],
            avisos: ["naoPerturbe"],
            atualizacoes: ["atualizacaoDiaria", "atualizacaoHora"],
            energia: ["bloquearMin", "telaMin", "suspenderMin"],
            tela: ["telas", "luzNoturna", "temperaturaNoturna"],
            tecladoMouse: ["teclado", "entrada"],
            atalhos: ["atalhos"],
            captura: ["capModo", "capFormato", "capSalvar", "capCopiar", "capPasta", "capAtraso", "textoIdioma", "historicoCopia",
                "gravFps", "gravQualidade", "gravAltura", "gravCodec", "gravFormato", "gravSistema", "gravMic", "gravPasta", "fundoLigado", "fundoSegundos"],
            acessibilidade: ["altoContraste", "textoEscala", "cursorTamanho", "movimento", "avisoSegundos"]
        })

    function aparenciaAtual() {
        const atual = {};
        for (const c of Object.keys(aparenciaPadrao))
            atual[c] = root[c];
        return atual;
    }

    function aplicarAparencia(valores) {
        for (const c of Object.keys(aparenciaPadrao)) {
            if (c in valores && valorValido(c, valores[c]))
                root[c] = valores[c];
        }
        aplicarTema();
        aplicarAcessibilidade();
    }

    // Um ajuste pelo nome (comando "aparencia mudar"): o que não passa na regra é ignorado.
    function definir(chave, valor) {
        if (Regras.DADOS.includes(chave) || Regras.validar(chave, valor) !== "")
            return false;
        root[chave] = valor;
        aplicarTudo();
        return true;
    }

    // Escuro e Claro não mexem no que é acessibilidade: letra grande continua grande.
    readonly property var acessibilidade: ["altoContraste", "textoEscala", "cursorTamanho", "movimento", "avisoSegundos"]

    function semAcessibilidade(valores) {
        const v = Object.assign({}, valores);
        for (const c of acessibilidade)
            delete v[c];
        return v;
    }

    readonly property var modelosProntos: [
        { id: "escuro", nome: qsTr("Escuro"), valores: semAcessibilidade(fabrica) },
        { id: "claro", nome: qsTr("Claro"), valores: semAcessibilidade(Object.assign({}, fabrica, { tema: "claro" })) }
    ]
    readonly property var todosModelos: modelosProntos.concat(modelos)
    property bool aplicando: false

    function modelo(id) {
        return todosModelos.find(m => m.id === id) ?? null;
    }

    function meuModelo(id) {
        return modelos.some(m => m.id === id);
    }

    function valoresAtuais() {
        const v = {};
        for (const c of Object.keys(fabrica))
            v[c] = root[c];
        return v;
    }

    // Aplica um modelo inteiro; o que ele não tiver (ou vier inválido) fica de fábrica.
    function aplicarModelo(id) {
        const m = modelo(id);
        if (!m)
            return;
        porModelo = true;
        // O que a pessoa mudou em cima do Escuro ou do Claro não se perde na troca.
        const base = modelosProntos.find(p => p.id === modeloAtual);
        if (base && id !== modeloAtual && Object.keys(base.valores).some(c => root[c] !== base.valores[c])) {
            const atual = valoresAtuais();
            if (!modelos.some(x => JSON.stringify(x.valores) === JSON.stringify(atual)))
                guardarModelo(qsTr("Antes da troca"), atual);
        }
        aplicando = true;
        modeloAtual = id;
        for (const c of Object.keys(fabrica)) {
            if (c in m.valores && valorValido(c, m.valores[c]))
                root[c] = m.valores[c];
            else if (!acessibilidade.includes(c))
                root[c] = fabrica[c];
        }
        aplicando = false;
        aplicarTema();
        aplicarAcessibilidade();
        salvar();
    }

    // Um modelo seu em uso guarda cada mudança (em salvar, depois de conferida); Escuro e Claro nunca mudam.
    function guardarModelo(nome, valores) {
        const id = "m" + Date.now() + Math.floor(Math.random() * 1000);
        modelos = modelos.concat([{ id: id, nome: nome, valores: valores }]);
        return id;
    }

    function criarModelo() {
        modeloAtual = guardarModelo(qsTr("Meu modelo %1").arg(modelos.length + 1), valoresAtuais());
        return modeloAtual;
    }

    function duplicarModelo(id) {
        const m = modelo(id);
        return m ? guardarModelo(qsTr("%1 (cópia)").arg(m.nome), Object.assign({}, m.valores)) : "";
    }

    function renomearModelo(id, nome) {
        const n = nome.trim().slice(0, 40);
        if (n)
            modelos = modelos.map(m => m.id === id ? { id: m.id, nome: n, valores: m.valores } : m);
    }

    function apagarModelo(id) {
        const atual = modeloAtual === id;
        modelos = modelos.filter(m => m.id !== id);
        if (atual)
            aplicarModelo("escuro");
    }

    // O que é da pessoa não vai num arquivo exportado: a foto leva o nome de usuário no caminho e a
    // mensagem do bloqueio costuma ter telefone ou endereço. Ao importar, as suas continuam.
    readonly property var pessoais: ["papel", "bloqueioMensagem"]
    function paraExportar(valores) {
        const v = Object.assign({}, valores);
        for (const c of pessoais)
            delete v[c];
        return v;
    }

    // Arquivo de modelo (só dados): devolve o id ou "" se não for um modelo válido.
    function importarModelo(texto) {
        ultimoErro = "";
        try {
            const d = JSON.parse(texto);
            if (d.cxos !== "modelo" || typeof d.nome !== "string" || typeof d.valores !== "object")
                return "";
            const nome = d.nome.trim().slice(0, 40) || qsTr("Importado");
            const errado = Object.keys(fabrica).find(c => !pessoais.includes(c) && c in d.valores && !valorValido(c, d.valores[c]));
            if (errado) {
                ultimoErro = Regras.validar(errado, d.valores[errado]) || qsTr("%1: tipo errado").arg(nomeDe(errado));
                return "";
            }
            const valores = {};
            for (const c of Object.keys(fabrica))
                valores[c] = !pessoais.includes(c) && c in d.valores && valorValido(c, d.valores[c]) ? d.valores[c] : pessoais.includes(c) || acessibilidade.includes(c) ? root[c] : fabrica[c];
            const problema = novosProblemas(Object.assign(tudo(), valores), aceito)[0];
            if (problema) {
                ultimoErro = problema.texto;
                return "";
            }
            const igual = modelos.find(m => m.nome === nome && JSON.stringify(m.valores) === JSON.stringify(valores));
            return igual ? igual.id : guardarModelo(nome, valores);
        } catch (e) {
            return "";
        }
    }

    function mudar(chave, objeto) {
        root[chave] = Object.assign({}, root[chave], objeto);
    }


    function mudarEntrada(objeto) {
        mudar("entrada", objeto);
        aplicarHyprland();
    }

    // Ids gravados sem ".desktop"; comparar ignora maiúsculas (o mesmo app aparece das duas formas).
    function fixado(id) {
        return fixados.some(f => f.toLowerCase() === id.toLowerCase());
    }

    function fixar(id, sim) {
        const outros = fixados.filter(f => f.toLowerCase() !== id.toLowerCase());
        fixados = sim ? outros.concat([id]) : outros;
    }

    function aplicarLuz() {
        const liga = luzNoturna ? `exec hyprsunset --temperature ${temperaturaNoturna}` : "true";
        Quickshell.execDetached(["sh", "-c", `pkill -x hyprsunset; sleep 0.3; ${liga}`]);
    }

    function aplicarAcessibilidade() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "text-scaling-factor", `${textoEscala}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "cursor-size", `${cursorTamanho}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.a11y.interface", "high-contrast", `${altoContraste}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "font-name", `${fonte} 11`]);
        Quickshell.execDetached(["hyprctl", "setcursor", "Adwaita", `${cursorTamanho}`]);
    }

    function atalho(nome) {
        return atalhos[nome] ?? atalhosPadrao[nome];
    }

    // Texto Lua. As chaves e valores vêm só de listas fixas da própria interface.
    function lua(objeto) {
        if (typeof objeto === "object")
            return `{ ${Object.entries(objeto).map(([c, v]) => `[${JSON.stringify(c)}] = ${lua(v)}`).join(", ")} }`;
        return JSON.stringify(objeto);
    }

    function rgb(cor) {
        return `rgb(${cor.slice(1)})`;
    }

    function aplicarHyprland() {
        usuario.setText(["-- Gerado pelos Ajustes do Cx OS.", `cx_atalhos = ${lua(atalhos)}`, `cx_telas = ${lua(telas)}`, `cx_teclado = ${lua(teclado)}`, `cx_claro = ${!escuro}`, `cx_opaco = ${materialAtivo !== "vidro"}`, `cx_movimento = ${lua(movimentoAtivo)}`, `cx_entrada = ${lua(entrada)}`, `cx_cantos = ${lua(cantos)}`, `cx_sombras = ${sombras}`, `cx_bandeja = ${bandeja}`, `cx_cursor = ${cursorTamanho}`, `cx_fonte = ${lua(fonte)}`, `cx_opacidade = ${opacidadeJanelas}`, `cx_borda = ${borda}`, `cx_borda_cor = ${bordaDestaque ? lua((escuro && destaque === destaques[0][0] ? destaques[0][3] : destaque).slice(1)) : "nil"}`, `cx_titulo = ${tituloPixels}`, `cx_botoes = ${lua(botoesEsquerda ? "left" : "right")}`, `cx_titulo_centro = ${tituloCentro}`, `cx_icones = ${lua(temaIcones)}`, `cx_cores = ${lua({ barra: rgb(cores.cartao), texto: rgb(cores.texto), botao: rgb(cores.fundoAlto), borda: rgb(cores.linha) })}`, ""].join("\n"));
    }

    function aplicarTema() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", escuro ? "prefer-dark" : "default"]);
        gtk.setText(`[Settings]\ngtk-application-prefer-dark-theme=${escuro}\ngtk-decoration-layout=:\n`);
        const nome = destaques.find(d => d[0] === destaque)?.[1] ?? "blue";
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "accent-color", nome]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", temaIcones]);
        aplicarHyprland();
        // Os ícones da própria interface só mudam quando ela abre de novo.
        reabrirSePreciso();
    }

    // Tema de ícones e modo de desenho só valem quando a interface abre: reabre se mudaram.
    // Quem abre a interface escolhe o desenho (/usr/lib/cxos/iniciar); ela só troca quando a pessoa muda o ajuste.
    property bool reabrindo: false
    property string desenhoAplicado: ""
    function reabrirSePreciso() {
        const software = Quickshell.env("QT_QUICK_BACKEND") === "software";
        const mudouDesenho = desenhoAplicado !== "" && desenho !== desenhoAplicado;
        const quer = mudouDesenho ? peloProcessador ?? software : software;
        if (mudouDesenho)
            guardarDesenho();
        if (reabrindo || temaIcones === (Quickshell.env("QS_ICON_THEME") || "Papirus") && quer === software)
            return;
        reabrindo = true;
        Quickshell.execDetached(["sh", "-c", 'sleep 0.5; qs -p "$1" kill; sleep 0.5; export QS_ICON_THEME="$0"; if [ "$2" = software ]; then export QT_QUICK_BACKEND=software; else unset QT_QUICK_BACKEND; fi; exec qs -p "$1" -n -d', temaIcones, Quickshell.shellPath("cx.qml"), quer ? "software" : ""]);
    }

    // Lido pelo /usr/lib/cxos/iniciar no próximo login.
    function guardarDesenho() {
        Quickshell.execDetached(["sh", "-c", 'd=${XDG_STATE_HOME:-$HOME/.local/state}/cxos; mkdir -p "$d" && echo "$0" >"$d/desenho"', desenho]);
    }

    function aplicarBandeja() {
        aplicarHyprland();
        // O [3] impede o padrão de casar com o próprio sh.
        Quickshell.execDetached(["sh", "-c", bandeja ? "pgrep -f 'python[3].*cxos-bandeja-x11' >/dev/null && exit; { command -v wine || flatpak info com.usebottles.bottles; } >/dev/null 2>&1 && exec cxos-bandeja-x11" : "pkill -f 'python[3].*cxos-bandeja-x11'"]);
    }

    onDesenhoChanged: if (aoVivoNaTela) reabrirSePreciso()
    onBandejaChanged: if (aoVivoNaTela) aplicarBandeja()

    Process {
        running: true
        command: ["/usr/lib/cxos/tem-placa"]
        onExited: codigo => root.temPlaca = codigo === 0
    }

    function aplicarEnergia() {
        const ouvinte = (minutos, faz, desfaz) => minutos ? `listener {\n    timeout = ${minutos * 60}\n    on-timeout = ${faz}\n${desfaz ? `    on-resume = ${desfaz}\n` : ""}}\n` : "";
        const tela = acao => `hyprctl dispatch 'hl.dsp.dpms({ action = "${acao}" })'`;
        hypridle.setText(`general {\n    lock_cmd = ${comando} lock lock\n    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = ${tela("on")}\n}\n` + ouvinte(bloquearMin, "loginctl lock-session", "") + ouvinte(telaMin, tela("off"), tela("on")) + ouvinte(suspenderMin, "systemctl suspend", ""));
    }

    Component.onCompleted: {
        padroes = tudo(); // antes de ler qualquer arquivo
        aceito = padroes;
        preparar.running = true;
        desfocar();
    }

    // ---- Arquivos da pessoa, histórico e validação ----

    readonly property string pastaPessoa: `${config}/cxos/usuario`
    readonly property string estadoCx: `${Quickshell.env("HOME")}/.local/state/cxos`
    readonly property string programa: "/usr/lib/cxos/config"
    // Modo seguro: não lê nem grava os arquivos da pessoa.
    readonly property bool seguro: Quickshell.env("CXOS_SEGURO") === "1"
    readonly property var chaves: Object.keys(Regras.campos).filter(c => !Regras.DADOS.includes(c))
    property var padroes: ({})
    property var mudancas: ({}) // o que está no ajustes.json
    property var excecoes: ({}) // contraste baixo aceito de propósito: { chave: valor }
    property var aceito: ({}) // todos os valores do último estado válido
    property var temaUsuario: ({})
    property string noDisco: ""
    property var noDiscoTema: null
    property bool carregando: false
    property bool porModelo: false
    property string ultimoErro: ""
    readonly property var cores: Object.assign({}, escuro ? Tokens.escuro : Tokens.claro, (temaUsuario.cores ?? {})[escuro ? "escuro" : "claro"] ?? {})

    function tudo() {
        const v = {};
        for (const c of chaves)
            v[c] = root[c];
        return v;
    }

    function nomeDe(chave) {
        return qsTranslate("Regras", Regras.nomeDe(chave));
    }

    function avisar(titulo, texto) {
        Quickshell.execDetached(["notify-send", "-a", "Cx OS", titulo, texto]);
    }

    function novosProblemas(depois, antes) {
        const velhos = Regras.problemasDeContraste(antes).map(p => p.chave);
        return Regras.problemasDeContraste(depois).filter(p => !velhos.includes(p.chave) && excecoes[p.chave] !== depois[p.chave]);
    }

    // Motivo para recusar um conjunto de valores, ou "".
    function conferir(valores) {
        const erros = Object.keys(valores).filter(c => chaves.includes(c)).map(c => Regras.validar(c, valores[c])).filter(m => m);
        return erros.concat(novosProblemas(Object.assign(tudo(), valores), aceito).map(p => p.texto)).join("; ");
    }

    // Qualquer mudança na tela: espera o controle parar, confere e grava só o que mudou.
    readonly property string estadoAtual: JSON.stringify(tudo())
    onEstadoAtualChanged: if (pronto && !carregando && !seguro) salvarDepois.restart()

    Timer {
        id: salvarDepois

        interval: 400
        onTriggered: root.salvar()
    }

    function salvar() {
        salvarDepois.stop();
        const agora = tudo();
        const mudou = chaves.filter(c => JSON.stringify(agora[c]) !== JSON.stringify(aceito[c]));
        const modelo = porModelo;
        porModelo = false;
        if (!mudou.length)
            return;
        const problemas = novosProblemas(agora, aceito);
        const erros = mudou.map(c => Regras.validar(c, agora[c])).filter(m => m);
        if (erros.length || problemas.length) {
            recusar(mudou, agora, erros.concat(problemas.map(p => p.texto)), erros.length ? [] : problemas);
            return;
        }
        const novas = Object.assign({}, mudancas);
        for (const c of mudou)
            novas[c] = agora[c];
        if (modelo) { // um modelo grava só o que difere do padrão
            for (const c of Object.keys(fabrica))
                if (JSON.stringify(agora[c]) === JSON.stringify(padroes[c]))
                    delete novas[c];
        }
        mudancas = novas;
        aceito = agora;
        if (!modelo && meuModelo(modeloAtual))
            modelos = modelos.map(m => m.id === modeloAtual ? { id: m.id, nome: m.nome, valores: valoresAtuais() } : m);
        const nomes = mudou.slice(0, 3).map(c => nomeDe(c)).join(", ");
        gravar(qsTr("Mudou: %1").arg(mudou.length > 3 ? nomes + "…" : nomes));
    }

    function porValores(valores) {
        carregando = true;
        for (const c in valores)
            root[c] = valores[c];
        carregando = false;
    }

    // Volta o que estava; se foi só contraste, oferece aplicar mesmo assim.
    function recusar(mudou, tentado, mensagens, problemas) {
        const antes = {};
        for (const c of mudou)
            antes[c] = aceito[c];
        porValores(antes);
        aplicarTudo();
        if (!problemas.length) {
            avisar(qsTr("Não apliquei a mudança"), mensagens.join("\n"));
            return;
        }
        forcar.tentado = {};
        for (const c of mudou)
            forcar.tentado[c] = tentado[c];
        forcar.excecoes = {};
        for (const p of problemas)
            forcar.excecoes[p.chave] = tentado[p.chave];
        forcar.running = false;
        forcar.command = ["notify-send", "-a", "Cx OS", "-t", "30000", "-A", qsTr("sim=Aplicar mesmo assim"), qsTr("Não apliquei: ficaria difícil de ler"), mensagens.join("\n")];
        forcar.running = true;
    }

    Process {
        id: forcar

        property var tentado: ({})
        property var excecoes: ({})

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "sim")
                    return;
                root.excecoes = Object.assign({}, root.excecoes, forcar.excecoes);
                root.porValores(forcar.tentado);
                root.aplicarTudo();
                root.salvar();
            }
        }
    }

    function gravar(motivo) {
        if (seguro)
            return;
        const texto = Regras.escrever(mudancas, excecoes);
        if (texto === noDisco)
            return;
        fila = { texto: texto, motivo: motivo };
        escrever();
    }

    property var fila: null
    function escrever() {
        if (escritor.running || !fila)
            return;
        noDisco = fila.texto;
        escritor.command = [programa, "gravar", "ajustes.json", fila.motivo];
        escritor.entrada = fila.texto;
        fila = null;
        escritor.stdinEnabled = true;
        escritor.running = true;
    }

    Process {
        id: escritor

        property string entrada

        onStarted: {
            write(entrada);
            stdinEnabled = false;
        }
        onExited: codigo => {
            if (codigo !== 0)
                root.avisar(qsTr("Não consegui gravar"), qsTr("A mudança vale até sair. Confira o espaço no disco."));
            root.escrever();
            if (!running)
                arquivo.reload();
        }
    }

    function registrar(nome, motivo) {
        Quickshell.execDetached([programa, "aceitar", nome, motivo]);
    }

    // Um conteúdo de ajustes.json: do começo da sessão, editado à mão ou vindo do histórico.
    function carregar(texto, jaAceito) {
        const r = Regras.ler(texto);
        if (r.erros.length) {
            avisar(qsTr("Não apliquei o ajustes.json"), r.erros.join("\n"));
            return false;
        }
        const novo = {};
        for (const c of chaves)
            novo[c] = c in r.mudancas ? r.mudancas[c] : padroes[c];
        excecoes = r.excecoes;
        if (!jaAceito) {
            const problemas = novosProblemas(novo, aceito);
            if (problemas.length) {
                avisar(qsTr("Não apliquei o ajustes.json"), problemas.map(p => p.texto).join("\n"));
                return false;
            }
        }
        salvarDepois.stop();
        porValores(novo);
        mudancas = r.mudancas;
        aceito = tudo();
        if (r.avisos.length)
            avisar(qsTr("Há linhas que não conheço no ajustes.json"), r.avisos.join("\n"));
        return true;
    }

    function lido(texto) {
        if (seguro || texto === noDisco || escritor.running)
            return;
        noDisco = texto;
        if (!texto)
            return;
        copiaAceita.reload();
        const jaAceito = copiaAceita.text() === texto;
        if (carregar(texto, jaAceito)) {
            if (!jaAceito)
                registrar("ajustes.json", qsTr("Editado no arquivo"));
            aplicarTudo();
        }
    }

    function aplicarTudo() {
        aplicarTema();
        aplicarAcessibilidade();
        aplicarEnergia();
        aplicarLuz();
    }

    // Restaurar o padrão: tira a escolha do arquivo (e o padrão novo de uma atualização passa a valer).
    function restaurar(lista, motivo) {
        salvar();
        const novas = Object.assign({}, mudancas);
        const volta = {};
        for (const c of lista) {
            delete novas[c];
            volta[c] = padroes[c];
        }
        porValores(volta);
        mudancas = novas;
        aceito = tudo();
        gravar(motivo);
        aplicarTudo();
    }

    function restaurarParte(nome) {
        if (partes[nome])
            restaurar(partes[nome], qsTr("Restaurar: %1").arg(partes[nome].map(c => nomeDe(c)).slice(0, 2).join(", ") + (partes[nome].length > 2 ? "…" : "")));
    }

    function restaurarItem(chave) {
        restaurar([chave], qsTr("Restaurar: %1").arg(nomeDe(chave)));
    }

    // Estes dois mudam os arquivos; a interface vê a mudança e aplica.
    function desfazer() {
        salvar();
        Quickshell.execDetached([programa, "desfazer", "--avisar"]);
    }

    function voltar(id) {
        salvar();
        Quickshell.execDetached([programa, "voltar", id]);
    }

    // O que um tema.json de pacote traz; "erro" diz por que não pode ser aplicado.
    function analisarTema(dados) {
        const t = Regras.lerPacoteDeTema(dados, { claro: Tokens.claro, escuro: Tokens.escuro });
        return Object.assign(t, { erro: t.erros.join("; ") || conferir(t.aparencia) });
    }

    // Um tema troca os ajustes e o tema.json de uma vez, numa entrada só do histórico. Os arquivos
    // são gravados pela ferramenta; a interface vê a mudança e aplica.
    function aplicarTemaDeArquivo(valores, arquivoTema, nome) {
        salvar();
        const texto = Regras.escrever(Object.assign({}, mudancas, valores), excecoes);
        gravadorDeTema.entrada = JSON.stringify({ "ajustes.json": texto, "tema.json": arquivoTema });
        gravadorDeTema.command = [programa, "gravar-varios", qsTr("Tema aplicado: %1").arg(nome)];
        gravadorDeTema.stdinEnabled = true;
        gravadorDeTema.running = true;
    }

    Process {
        id: gravadorDeTema

        property string entrada

        onStarted: {
            write(entrada);
            stdinEnabled = false;
        }
    }

    function restaurarTudo() {
        salvar();
        Quickshell.execDetached([programa, "zerar"]);
    }

    FileView {
        id: arquivo

        path: `${root.pastaPessoa}/ajustes.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: if (root.pronto) root.lido(text())
    }

    FileView {
        id: copiaAceita

        path: `${root.estadoCx}/aceito/ajustes.json`
        blockLoading: true
        blockAllReads: true
        printErrors: false
    }

    // Começo da sessão: o arquivo da pessoa; se não valer, a última cópia aceita.
    function comecar() {
        if (seguro)
            return;
        const texto = arquivo.text();
        const anteriorAceito = copiaAceita.text();
        if (anteriorAceito) {
            const r = Regras.ler(anteriorAceito);
            if (!r.erros.length) {
                carregando = true;
                for (const c of chaves)
                    root[c] = c in r.mudancas ? r.mudancas[c] : padroes[c];
                carregando = false;
                mudancas = r.mudancas;
                excecoes = r.excecoes;
                aceito = tudo();
            }
        }
        noDisco = texto;
        if (texto && texto !== anteriorAceito && carregar(texto, false))
            registrar("ajustes.json", qsTr("Editado no arquivo"));
        const m = arquivoModelos.text();
        if (m) {
            try {
                carregando = true;
                modelos = JSON.parse(m).filter(x => x && typeof x.id === "string" && typeof x.nome === "string" && typeof x.valores === "object");
            } catch (e) {
                avisar(qsTr("Não li os modelos salvos"), e.message);
            }
            carregando = false;
        }
        carregando = true;
        notas = arquivoNotas.text();
        carregando = false;
        const t = copiaTema.text();
        if (t) {
            const r = Regras.lerTema(t, { claro: Tokens.claro, escuro: Tokens.escuro });
            temaUsuario = r.tema;
        }
    }

    FileView {
        id: copiaTema

        path: `${root.estadoCx}/aceito/tema.json`
        blockLoading: true
        printErrors: false
    }

    // Modelos e notas são dados da pessoa: ficam à parte e nenhum "restaurar" os toca.
    onModelosChanged: if (pronto && !carregando && !seguro) arquivoModelos.setText(JSON.stringify(modelos, null, 2) + "\n")
    onNotasChanged: if (pronto && !carregando && !seguro) arquivoNotas.setText(notas)

    FileView {
        id: arquivoModelos

        path: `${root.pastaPessoa}/modelos.json`
        blockLoading: true
        blockWrites: true
        printErrors: false
    }

    FileView {
        id: arquivoNotas

        path: `${root.pastaPessoa}/notas.txt`
        blockLoading: true
        blockWrites: true
        printErrors: false
    }

    // tema.json (camada 2): tudo ou nada; o que não passa fica como estava.
    function lerTema(texto) {
        if (seguro || texto === noDiscoTema)
            return;
        noDiscoTema = texto;
        if (texto) {
            const r = Regras.lerTema(texto, { claro: Tokens.claro, escuro: Tokens.escuro });
            if (r.erros.length) {
                avisar(qsTr("Não apliquei o tema.json"), r.erros.join("\n"));
                return;
            }
            temaUsuario = r.tema;
        } else {
            temaUsuario = {};
        }
        registrar("tema.json", qsTr("Editado: tema.json"));
        if (pronto)
            aplicarTema();
    }

    FileView {
        id: arquivoTema

        path: `${root.pastaPessoa}/tema.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: if (root.pronto) root.lerTema(text())
        onLoadFailed: if (root.pronto && root.noDiscoTema) root.lerTema("")
    }

    // hypr.lua (camada 2): só a versão que o próprio Hyprland aceita é carregada (a cópia aceita).
    property var noDiscoHypr: null
    function lerHypr(texto) {
        if (seguro || texto === noDiscoHypr)
            return;
        noDiscoHypr = texto;
        copiaHypr.reload();
        if (texto === copiaHypr.text())
            return;
        if (!texto) {
            Quickshell.execDetached(["sh", "-c", `${programa} aceitar hypr.lua "Apagado: hypr.lua" && hyprctl reload`]);
            return;
        }
        conferirHypr.running = false;
        conferirHypr.running = true;
    }

    Process {
        id: conferirHypr

        command: ["Hyprland", "--verify-config", "--config", `${root.pastaPessoa}/hypr.lua`]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.includes("config ok"))
                    Quickshell.execDetached(["sh", "-c", `${root.programa} aceitar hypr.lua "Editado: hypr.lua" && hyprctl reload`]);
                else
                    root.avisar(qsTr("Não apliquei o hypr.lua"), text.slice(text.indexOf("Config parsing result:") + 22).trim().slice(0, 400));
            }
        }
    }

    FileView {
        id: copiaHypr

        path: `${root.estadoCx}/aceito/hypr.lua`
        blockLoading: true
        blockAllReads: true
        printErrors: false
    }

    FileView {
        id: arquivoHypr

        path: `${root.pastaPessoa}/hypr.lua`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: if (root.pronto) root.lerHypr(text())
        onLoadFailed: if (root.pronto && root.noDiscoHypr) root.lerHypr("")
    }

    // Tela de bloqueio: a foto escolhida é desfocada uma vez, aqui, e não em tempo real.
    readonly property string papelDesfocado: `${Quickshell.env("HOME")}/.local/state/cxos/desfocado.jpg`
    onPapelChanged: desfocar()

    function desfocar() {
        if (papel)
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "${2%/*}" && ffmpeg -loglevel error -y -i "$1" -vf "scale=640:-2,gblur=sigma=10" -frames:v 1 "$2.tmp.jpg" && mv "$2.tmp.jpg" "$2"', "sh", papel, papelDesfocado]);
    }

    property bool pronto: false
    // Carregando um arquivo, tudo é aplicado uma vez no fim (aplicarTudo).
    readonly property bool aoVivoNaTela: pronto && !carregando
    onEscuroChanged: if (aoVivoNaTela) aplicarTema()
    onMovimentoAtivoChanged: if (aoVivoNaTela) aplicarHyprland()
    onMaterialAtivoChanged: if (aoVivoNaTela) aplicarHyprland()
    onCantosChanged: if (aoVivoNaTela) aplicarHyprland()
    onSombrasChanged: if (aoVivoNaTela) aplicarHyprland()
    onFonteChanged: if (aoVivoNaTela) { aplicarAcessibilidade(); aplicarHyprland(); }
    onTextoEscalaChanged: if (aoVivoNaTela) aplicarAcessibilidade()
    onCursorTamanhoChanged: if (aoVivoNaTela) { aplicarAcessibilidade(); aplicarHyprland(); }
    onAltoContrasteChanged: if (aoVivoNaTela) aplicarAcessibilidade()
    onDestaqueChanged: if (aoVivoNaTela) aplicarTema()
    onTemaIconesChanged: if (aoVivoNaTela) aplicarTema()
    onOpacidadeJanelasChanged: if (aoVivoNaTela) aplicarHyprland()
    onBordaChanged: if (aoVivoNaTela) aplicarHyprland()
    onBordaDestaqueChanged: if (aoVivoNaTela) aplicarHyprland()
    onTituloPixelsChanged: if (aoVivoNaTela) aplicarHyprland() // não onTituloAlturaChanged: os pixels ainda seriam os de antes
    onBotoesEsquerdaChanged: if (aoVivoNaTela) aplicarHyprland()
    onTituloCentroChanged: if (aoVivoNaTela) aplicarHyprland()
    property bool manterAcordado: false // "Não suspender" das configurações rápidas; vale até sair

    // Bateria baixa: um aviso calmo em 15% e outro em 7%, uma vez por descarga.
    readonly property int nivelBateria: {
        const p = Math.round((UPower.displayDevice?.percentage ?? 1) * 100);
        // isLaptopBattery: sem ele, a carga ainda não lida (0) avisaria "Bateria em 0%".
        return !UPower.onBattery || !UPower.displayDevice?.isLaptopBattery || p > 15 ? 100 : p > 7 ? 15 : 7;
    }
    property int bateriaAvisada: 100
    onNivelBateriaChanged: {
        if (nivelBateria < bateriaAvisada)
            Quickshell.execDetached(["notify-send", "-a", "Cx OS", "-u", nivelBateria === 7 ? "critical" : "normal", qsTr("Bateria em %1%").arg(Math.round(UPower.displayDevice.percentage * 100)), nivelBateria === 7 ? qsTr("Salve o que está fazendo e ligue o carregador.") : qsTr("Quando puder, ligue o carregador.")]);
        bateriaAvisada = nivelBateria;
    }

    onEconomiaChanged: {
        if (economia && pronto)
            Quickshell.execDetached(["notify-send", qsTr("Economia ligada"), qsTr("Pouca bateria ou memória: vidro e animações reduzidos até melhorar.")]);
    }

    SystemClock {
        id: hora

        precision: SystemClock.Hours
    }

    // Só lê a memória uma vez por minuto; abaixo de 10% livre conta como pouca.
    FileView {
        id: meminfo

        path: "/proc/meminfo"
        printErrors: false
        onLoaded: {
            const t = text();
            const n = c => Number(t.match(new RegExp(c + ":\\s+(\\d+)"))?.[1] ?? 0);
            root.poucaMemoria = n("MemAvailable") < n("MemTotal") * 0.1;
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: meminfo.reload()
    }

    Process {
        running: true
        command: ["/usr/lib/cxos/windows"]
        onExited: codigo => root.temWindows = codigo === 0
    }

    Process {
        id: preparar

        command: ["mkdir", "-p", root.pastaPessoa, `${root.config}/hypr`, `${root.config}/gtk-3.0`]
        onExited: {
            root.comecar();
            root.lerTema(arquivoTema.text());
            root.pronto = true;
            root.lerHypr(arquivoHypr.text());
            root.aplicarAcessibilidade();
            root.aplicarTema();
            root.desenhoAplicado = root.desenho;
            root.guardarDesenho();
            root.aplicarEnergia();
            if (root.luzNoturna)
                root.aplicarLuz();
        }
    }

    // Os valores de fábrica são os declarados aqui (ci/regras-teste.mjs lê até o FIM).
    QtObject {
            id: dados

            property string tema: "escuro"
            property string papel: ""
            property bool animarFundo: true
            property string corFundo: ""
            property string corTexto: ""
            property bool mostrarDiaHora: true
            property bool relogioDia: true
            property bool relogioData: true
            property bool relogioHora: true
            property bool relogioSegundos: false
            property string relogioEstilo: "tracado"
            property real relogioTamanho: 1
            property real relogioOpacidade: 1
            property bool relogioSombra: true
            property real relogioX: 0.5
            property real relogioY: 0.37
            property bool relogioTravado: false
            property string material: "solido"
            property string movimento: "normal"
            property string densidade: "normal"
            property string cantos: "padrao"
            property bool sombras: false
            property string desenho: "auto"
            property bool bandeja: true
            property int economiaBateria: 20
            property bool barraTopo: false
            property string teclado: "br"
            property int bloquearMin: 10
            property int telaMin: 15
            property var telas: ({})
            property var atalhos: ({})
            property string destaque: "#2b2d31"
            property bool altoContraste: false
            property int cursorTamanho: 24
            property real textoEscala: 1
            property bool luzNoturna: false
            property int temperaturaNoturna: 4000
            property int suspenderMin: 0
            property bool naoPerturbe: false
            property var blocos: ["wifi", "bluetooth", "foco", "economia", "luz"]
            property var componentes: []
            property bool historicoCopia: false
            property int avisoSegundos: 5
            property bool mostrarNotas: false
            property bool mostrarUso: false
            property real notasX: 0.84
            property real notasY: 0.08
            property real usoX: 0.015
            property real usoY: 0.08
            property string notas: ""
            property string bloqueioFundo: "area"
            property bool bloqueioData: true
            property bool bloqueioAvatar: true
            property string bloqueioRelogio: "normal"
            property string bloqueioMensagem: ""
            property string somConjunto: "nenhum"
            property bool somEntrada: true
            property bool somAvisos: true
            property bool somCaptura: true
            property bool somVolume: true
            property bool somErro: true
            property string simbolos: "fluent"
            property bool simbolosCheios: false
            property string temaIcones: "Papirus"
            property bool mostrarCalendario: false
            property bool mostrarMusica: false
            property bool mostrarFotos: false
            property int fotosMinutos: 5
            property real widgetsOpacidade: 1
            property real calendarioX: 0.84
            property real calendarioY: 0.45
            property real musicaX: 0.015
            property real musicaY: 0.36
            property real fotosX: 0.015
            property real fotosY: 0.58
            property bool barraCentro: true
            property bool mostrarPesquisa: true
            property bool mostrarData: true
            property bool segundos: false
            property bool relogio12h: false
            property bool ocultarBarra: false
            property var fixados: ["org.gnome.Nautilus", "firefox", "libreoffice-writer", "libreoffice-calc", "org.gnome.TextEditor", "org.gnome.Calculator", "cxos-ajustes"]
            property bool mostrarRecentes: true
            property var entrada: ({})
            property var inicio: []
            property string barraAltura: "normal"
            property string iconeTamanho: "normal"
            property string fonte: "Open Sans"
            property real opacidadeVidro: 0.85
            property real opacidadeJanelas: 1
            property int borda: 1
            property bool bordaDestaque: false
            property string tituloAltura: "normal"
            property bool botoesEsquerda: false
            property bool tituloCentro: false
            property string modeloAtual: "escuro"
            property var modelos: []
            property string capModo: "retangulo"
            property string capFormato: "png"
            property bool capSalvar: true
            property bool capCopiar: true
            property string capPasta: ""
            property int capAtraso: 0
            property int gravFps: 30
            property string gravQualidade: "media"
            property int gravAltura: 0
            property string gravCodec: "h264"
            property string gravFormato: "mp4"
            property bool gravSistema: true
            property bool gravMic: false
            property string gravPasta: ""
            property bool fundoLigado: false
            property int fundoSegundos: 60
            property string textoIdioma: "por+eng"
            property bool atualizacaoDiaria: false
            property int atualizacaoHora: 12
            property bool notch: true
            property string notchMonitor: ""
            property var notchOutros: []
            property string notchLayout: "barra"
            property int notchRecorteLargura: 200
            property int notchRecorteAltura: 32
            property string notchTamanho: "normal"
            property string notchCor: "preto"
            property bool notchMidia: true
            property bool notchBateria: true
            property bool notchGravacao: true
            property bool notchUrgente: true
            property int notchMidiaSegundos: 4
            property int notchBateriaSegundos: 4
            property int notchUrgenteSegundos: 0
            property bool notchTelaCheia: false
            property string notchBloqueio: "app"
    } // FIM dos padrões

    FileView {
        id: usuario

        path: `${root.config}/hypr/cxos-usuario.lua`
        preload: false
        onSaved: Quickshell.execDetached(["hyprctl", "reload"])
    }

    FileView {
        id: gtk

        path: `${root.config}/gtk-3.0/settings.ini`
        preload: false
    }

    FileView {
        id: hypridle

        path: `${root.config}/hypr/hypridle.conf`
        preload: false
        onSaved: Quickshell.execDetached(["sh", "-c", "pkill -x hypridle; exec hypridle"])
    }
}
