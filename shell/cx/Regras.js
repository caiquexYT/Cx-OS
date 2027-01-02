.pragma library
// Regras dos ajustes: o nome que a pessoa lê, o que cada um aceita e o contraste mínimo.
// Sem nada do Qt, para ci/regras-teste.mjs rodar também no node.
// Cuidado: o JavaScript do Qt não tem Object.fromEntries, matchAll, replaceAll, flat nem at.

var FORMATO = 2;
var DADOS = ["modelos", "notas"]; // são da pessoa: guardados à parte, "restaurar padrão" não toca
var FONTES = ["Open Sans", "Inter", "Noto Sans", "Noto Serif", "Noto Sans Mono"];
var BLOCOS = ["wifi", "bluetooth", "foco", "economia", "acordado", "luz"];
var GESTOS = ["areas", "visaoGeral", "mostrarArea", "pesquisar", "rapidas", "central", "nada"];
var ACOES = ["arquivos", "bloquear", "area", "visaoGeral", "ajustes", "desfazer", "captura", "capturaPrint",
    "telaInteira", "janelaAtiva", "janelaEscolher", "gravarArea", "painelGravacao", "gravacaoRapida",
    "microfoneGravacao", "ultimosMomentos", "textoImagem", "notch"];

function num(de, ate) { return { de: de, ate: ate }; }
function inteiro(de, ate) { return { de: de, ate: ate, inteiro: true }; }
function um(lista) { return { um: lista }; }
function re(expressao, formato) { return { re: expressao, formato: formato }; }

var COR = re(/^#[0-9a-f]{6}$/i, "uma cor como #3a6ea8");
var COR_OU_VAZIO = re(/^(#[0-9a-f]{6})?$/i, "vazio ou uma cor como #3a6ea8");
var CAMINHO = re(/^(\/[^\n\r]*)?$/, "vazio ou um caminho que começa com /");
var APP = re(/^[A-Za-z0-9_.+-]{1,200}$/, "o nome de um app, sem espaços");
var MONITOR = re(/^[A-Za-z0-9_.-]{0,60}$/, "o nome de um monitor, como HDMI-A-1");

// chave: [nome, regra]. Regra nula: só o tipo (sim ou não).
var campos = {
    tema: [QT_TRANSLATE_NOOP("Regras", "Tema"), um(["auto", "claro", "escuro"])],
    destaque: [QT_TRANSLATE_NOOP("Regras", "Cor de destaque"), COR],
    altoContraste: [QT_TRANSLATE_NOOP("Regras", "Alto contraste"), null],
    papel: [QT_TRANSLATE_NOOP("Regras", "Papel de parede"), CAMINHO],
    animarFundo: [QT_TRANSLATE_NOOP("Regras", "Fundo animado"), null],
    desenho: [QT_TRANSLATE_NOOP("Regras", "Quem desenha a interface"), um(["auto", "placa", "processador"])],
    bandeja: [QT_TRANSLATE_NOOP("Regras", "Ícones de programas do Windows na barra"), null],
    economiaBateria: [QT_TRANSLATE_NOOP("Regras", "Economia automática"), um([0, 20, 40, 100])],
    corFundo: [QT_TRANSLATE_NOOP("Regras", "Cor do fundo"), COR_OU_VAZIO],
    corTexto: [QT_TRANSLATE_NOOP("Regras", "Cor do relógio"), COR_OU_VAZIO],
    mostrarDiaHora: [QT_TRANSLATE_NOOP("Regras", "Dia e hora na área de trabalho"), null],
    relogioDia: [QT_TRANSLATE_NOOP("Regras", "Relógio: dia da semana"), null],
    relogioData: [QT_TRANSLATE_NOOP("Regras", "Relógio: data"), null],
    relogioHora: [QT_TRANSLATE_NOOP("Regras", "Relógio: hora"), null],
    relogioSegundos: [QT_TRANSLATE_NOOP("Regras", "Relógio: segundos"), null],
    relogio12h: [QT_TRANSLATE_NOOP("Regras", "Relógio de 12 horas"), null],
    relogioEstilo: [QT_TRANSLATE_NOOP("Regras", "Relógio: letras"), um(["tracado", "fina", "forte", "mono"])],
    relogioTamanho: [QT_TRANSLATE_NOOP("Regras", "Relógio: tamanho"), num(0.6, 1.8)],
    relogioOpacidade: [QT_TRANSLATE_NOOP("Regras", "Relógio: opacidade"), num(0.25, 1)],
    relogioSombra: [QT_TRANSLATE_NOOP("Regras", "Relógio: sombra"), null],
    relogioX: [QT_TRANSLATE_NOOP("Regras", "Relógio: posição horizontal"), num(0, 1)],
    relogioY: [QT_TRANSLATE_NOOP("Regras", "Relógio: posição vertical"), num(0, 1)],
    relogioTravado: [QT_TRANSLATE_NOOP("Regras", "Relógio travado no lugar"), null],
    material: [QT_TRANSLATE_NOOP("Regras", "Material da barra e do menu"), um(["solido", "tingido", "vidro"])],
    movimento: [QT_TRANSLATE_NOOP("Regras", "Movimento"), um(["normal", "reduzido", "nenhum"])],
    densidade: [QT_TRANSLATE_NOOP("Regras", "Espaço entre os itens"), um(["compacta", "normal", "confortavel"])],
    cantos: [QT_TRANSLATE_NOOP("Regras", "Cantos"), um(["quadrado", "padrao", "arredondado"])],
    sombras: [QT_TRANSLATE_NOOP("Regras", "Sombras nas janelas"), null],
    opacidadeVidro: [QT_TRANSLATE_NOOP("Regras", "Quanto o vidro cobre"), num(0.5, 1)],
    opacidadeJanelas: [QT_TRANSLATE_NOOP("Regras", "Opacidade das janelas"), num(0.7, 1)],
    borda: [QT_TRANSLATE_NOOP("Regras", "Borda das janelas"), inteiro(0, 3)],
    bordaDestaque: [QT_TRANSLATE_NOOP("Regras", "Borda na cor de destaque"), null],
    tituloAltura: [QT_TRANSLATE_NOOP("Regras", "Altura da barra de título"), um(["pequena", "normal", "grande"])],
    botoesEsquerda: [QT_TRANSLATE_NOOP("Regras", "Botões da janela à esquerda"), null],
    tituloCentro: [QT_TRANSLATE_NOOP("Regras", "Título da janela no centro"), null],
    fonte: [QT_TRANSLATE_NOOP("Regras", "Fonte"), um(FONTES)],
    textoEscala: [QT_TRANSLATE_NOOP("Regras", "Tamanho do texto"), num(1, 2)],
    cursorTamanho: [QT_TRANSLATE_NOOP("Regras", "Tamanho do ponteiro"), inteiro(24, 64)],
    barraTopo: [QT_TRANSLATE_NOOP("Regras", "Barra em cima"), null],
    barraCentro: [QT_TRANSLATE_NOOP("Regras", "Ícones da barra no centro"), null],
    barraAltura: [QT_TRANSLATE_NOOP("Regras", "Tamanho da barra"), um(["pequena", "normal", "grande"])],
    iconeTamanho: [QT_TRANSLATE_NOOP("Regras", "Tamanho dos ícones da barra"), um(["pequeno", "normal", "grande"])],
    mostrarPesquisa: [QT_TRANSLATE_NOOP("Regras", "Pesquisa na barra"), null],
    mostrarData: [QT_TRANSLATE_NOOP("Regras", "Data na barra"), null],
    segundos: [QT_TRANSLATE_NOOP("Regras", "Segundos no relógio da barra"), null],
    ocultarBarra: [QT_TRANSLATE_NOOP("Regras", "Esconder a barra sozinha"), null],
    mostrarRecentes: [QT_TRANSLATE_NOOP("Regras", "Arquivos recentes no menu"), null],
    avisoSegundos: [QT_TRANSLATE_NOOP("Regras", "Tempo dos avisos (segundos)"), inteiro(2, 30)],
    naoPerturbe: [QT_TRANSLATE_NOOP("Regras", "Não perturbe"), null],
    fixados: [QT_TRANSLATE_NOOP("Regras", "Apps fixados na barra"), { lista: APP }],
    inicio: [QT_TRANSLATE_NOOP("Regras", "Apps que abrem ao ligar"), { lista: APP }],
    blocos: [QT_TRANSLATE_NOOP("Regras", "Ordem das configurações rápidas"), { lista: um(BLOCOS) }],
    componentes: [QT_TRANSLATE_NOOP("Regras", "Componentes ligados"), { lista: re(/^[a-z0-9][a-z0-9-]{1,40}$/, "o código de um componente") }],
    mostrarNotas: [QT_TRANSLATE_NOOP("Regras", "Widget de notas"), null],
    mostrarUso: [QT_TRANSLATE_NOOP("Regras", "Widget de uso do computador"), null],
    mostrarCalendario: [QT_TRANSLATE_NOOP("Regras", "Widget de calendário"), null],
    mostrarMusica: [QT_TRANSLATE_NOOP("Regras", "Widget de música"), null],
    mostrarFotos: [QT_TRANSLATE_NOOP("Regras", "Porta-retrato"), null],
    fotosMinutos: [QT_TRANSLATE_NOOP("Regras", "Troca de foto (minutos)"), um([1, 5, 30])],
    widgetsOpacidade: [QT_TRANSLATE_NOOP("Regras", "Opacidade dos widgets"), num(0.5, 1)],
    notasX: [QT_TRANSLATE_NOOP("Regras", "Notas: posição horizontal"), num(0, 1)],
    notasY: [QT_TRANSLATE_NOOP("Regras", "Notas: posição vertical"), num(0, 1)],
    usoX: [QT_TRANSLATE_NOOP("Regras", "Uso: posição horizontal"), num(0, 1)],
    usoY: [QT_TRANSLATE_NOOP("Regras", "Uso: posição vertical"), num(0, 1)],
    calendarioX: [QT_TRANSLATE_NOOP("Regras", "Calendário: posição horizontal"), num(0, 1)],
    calendarioY: [QT_TRANSLATE_NOOP("Regras", "Calendário: posição vertical"), num(0, 1)],
    musicaX: [QT_TRANSLATE_NOOP("Regras", "Música: posição horizontal"), num(0, 1)],
    musicaY: [QT_TRANSLATE_NOOP("Regras", "Música: posição vertical"), num(0, 1)],
    fotosX: [QT_TRANSLATE_NOOP("Regras", "Porta-retrato: posição horizontal"), num(0, 1)],
    fotosY: [QT_TRANSLATE_NOOP("Regras", "Porta-retrato: posição vertical"), num(0, 1)],
    bloqueioFundo: [QT_TRANSLATE_NOOP("Regras", "Fundo do bloqueio"), um(["area", "ondas", "cor"])],
    bloqueioData: [QT_TRANSLATE_NOOP("Regras", "Data no bloqueio"), null],
    bloqueioAvatar: [QT_TRANSLATE_NOOP("Regras", "Inicial do nome no bloqueio"), null],
    bloqueioRelogio: [QT_TRANSLATE_NOOP("Regras", "Hora do bloqueio"), um(["normal", "grande"])],
    bloqueioMensagem: [QT_TRANSLATE_NOOP("Regras", "Mensagem do bloqueio"), re(/^[^\n\r]{0,80}$/, "até 80 letras numa linha só")],
    somConjunto: [QT_TRANSLATE_NOOP("Regras", "Sons do sistema"), um(["nenhum", "suave", "nitido"])],
    somEntrada: [QT_TRANSLATE_NOOP("Regras", "Som ao entrar"), null],
    somAvisos: [QT_TRANSLATE_NOOP("Regras", "Som de notificação"), null],
    somCaptura: [QT_TRANSLATE_NOOP("Regras", "Som de captura"), null],
    somVolume: [QT_TRANSLATE_NOOP("Regras", "Som do volume"), null],
    somErro: [QT_TRANSLATE_NOOP("Regras", "Som de senha errada"), null],
    simbolos: [QT_TRANSLATE_NOOP("Regras", "Desenho dos símbolos"), um(["fluent", "contorno", "arredondado", "reto"])],
    simbolosCheios: [QT_TRANSLATE_NOOP("Regras", "Símbolos preenchidos"), null],
    temaIcones: [QT_TRANSLATE_NOOP("Regras", "Ícones dos programas"), um(["Papirus", "Adwaita"])],
    bloquearMin: [QT_TRANSLATE_NOOP("Regras", "Bloquear a tela depois de (minutos)"), inteiro(0, 1440)],
    telaMin: [QT_TRANSLATE_NOOP("Regras", "Desligar a tela depois de (minutos)"), inteiro(0, 1440)],
    suspenderMin: [QT_TRANSLATE_NOOP("Regras", "Suspender depois de (minutos)"), inteiro(0, 1440)],
    luzNoturna: [QT_TRANSLATE_NOOP("Regras", "Luz noturna"), null],
    temperaturaNoturna: [QT_TRANSLATE_NOOP("Regras", "Intensidade da luz noturna"), inteiro(1000, 6500)],
    telas: [QT_TRANSLATE_NOOP("Regras", "Resolução e escala das telas"), { telas: true }],
    teclado: [QT_TRANSLATE_NOOP("Regras", "Layout do teclado"), re(/^[a-z]{2,8}(:[a-z0-9_]{1,20})?$/, "um código como br ou us:intl")],
    entrada: [QT_TRANSLATE_NOOP("Regras", "Mouse, touchpad e repetição de teclas"), { entrada: true }],
    atalhos: [QT_TRANSLATE_NOOP("Regras", "Atalhos"), { atalhos: true }],
    historicoCopia: [QT_TRANSLATE_NOOP("Regras", "Histórico do que foi copiado"), null],
    capModo: [QT_TRANSLATE_NOOP("Regras", "Captura: modo"), um(["retangulo", "livre", "janela", "tela"])],
    capFormato: [QT_TRANSLATE_NOOP("Regras", "Captura: formato"), um(["png", "jpg"])],
    capSalvar: [QT_TRANSLATE_NOOP("Regras", "Captura: salvar sozinha"), null],
    capCopiar: [QT_TRANSLATE_NOOP("Regras", "Captura: copiar"), null],
    capPasta: [QT_TRANSLATE_NOOP("Regras", "Pasta das capturas"), CAMINHO],
    capAtraso: [QT_TRANSLATE_NOOP("Regras", "Captura: atraso"), inteiro(0, 60)],
    textoIdioma: [QT_TRANSLATE_NOOP("Regras", "Idioma do texto nas imagens"), um(["por+eng", "por", "eng"])],
    atualizacaoDiaria: [QT_TRANSLATE_NOOP("Regras", "Procurar atualizações todo dia"), null],
    atualizacaoHora: [QT_TRANSLATE_NOOP("Regras", "Hora de procurar atualizações"), inteiro(0, 23)],
    notch: [QT_TRANSLATE_NOOP("Regras", "Notch"), null],
    notchMonitor: [QT_TRANSLATE_NOOP("Regras", "Notch: monitor principal"), MONITOR],
    notchOutros: [QT_TRANSLATE_NOOP("Regras", "Notch: outros monitores"), { lista: MONITOR }],
    notchLayout: [QT_TRANSLATE_NOOP("Regras", "Notch: posição"), um(["barra", "recorte"])],
    notchRecorteLargura: [QT_TRANSLATE_NOOP("Regras", "Notch: largura do recorte"), inteiro(80, 400)],
    notchRecorteAltura: [QT_TRANSLATE_NOOP("Regras", "Notch: altura do recorte"), inteiro(20, 60)],
    notchTamanho: [QT_TRANSLATE_NOOP("Regras", "Notch: tamanho"), um(["pequeno", "normal", "grande"])],
    notchCor: [QT_TRANSLATE_NOOP("Regras", "Notch: cor de fundo"), um(["preto", "grafite", "cartao"])],
    notchMidia: [QT_TRANSLATE_NOOP("Regras", "Notch: música e vídeo"), null],
    notchBateria: [QT_TRANSLATE_NOOP("Regras", "Notch: bateria"), null],
    notchGravacao: [QT_TRANSLATE_NOOP("Regras", "Notch: gravação"), null],
    notchUrgente: [QT_TRANSLATE_NOOP("Regras", "Notch: notificação urgente"), null],
    notchMidiaSegundos: [QT_TRANSLATE_NOOP("Regras", "Notch: tempo da música (segundos)"), um([2, 4, 6, 10])],
    notchBateriaSegundos: [QT_TRANSLATE_NOOP("Regras", "Notch: tempo da bateria (segundos)"), um([2, 4, 6, 10])],
    notchUrgenteSegundos: [QT_TRANSLATE_NOOP("Regras", "Notch: tempo da urgência (segundos)"), um([0, 5, 10, 30])],
    notchTelaCheia: [QT_TRANSLATE_NOOP("Regras", "Notch: aparecer em tela cheia"), null],
    notchBloqueio: [QT_TRANSLATE_NOOP("Regras", "Notch: na tela bloqueada"), um(["app", "nada"])],
    gravFps: [QT_TRANSLATE_NOOP("Regras", "Gravação: quadros por segundo"), um([30, 60])],
    gravQualidade: [QT_TRANSLATE_NOOP("Regras", "Gravação: qualidade"), um(["alta", "media", "baixa"])],
    gravAltura: [QT_TRANSLATE_NOOP("Regras", "Gravação: resolução"), um([0, 720, 1080])],
    gravCodec: [QT_TRANSLATE_NOOP("Regras", "Gravação: codec"), um(["h264", "h265"])],
    gravFormato: [QT_TRANSLATE_NOOP("Regras", "Gravação: formato"), um(["mp4", "mkv"])],
    gravSistema: [QT_TRANSLATE_NOOP("Regras", "Gravar o som do computador"), null],
    gravMic: [QT_TRANSLATE_NOOP("Regras", "Gravar o microfone"), null],
    gravPasta: [QT_TRANSLATE_NOOP("Regras", "Pasta das gravações"), CAMINHO],
    fundoLigado: [QT_TRANSLATE_NOOP("Regras", "Guardar os últimos momentos"), null],
    fundoSegundos: [QT_TRANSLATE_NOOP("Regras", "Quanto guardar (segundos)"), inteiro(10, 600)],
    modeloAtual: [QT_TRANSLATE_NOOP("Regras", "Modelo em uso"), re(/^[A-Za-z0-9_-]{1,40}$/, "o código de um modelo")],
    modelos: [QT_TRANSLATE_NOOP("Regras", "Modelos salvos"), { modelos: true }],
    notas: [QT_TRANSLATE_NOOP("Regras", "Notas"), { texto: 100000 }]
};

function nomeDe(chave) {
    return campos[chave] ? campos[chave][0] : chave;
}

function objeto(v) {
    return v !== null && typeof v === "object" && !Array.isArray(v);
}

// "" quando serve; senão, o motivo.
function conferirValor(regra, v) {
    if (!regra)
        return typeof v === "boolean" ? "" : "precisa ser true ou false";
    if (regra.um)
        return regra.um.indexOf(v) >= 0 ? "" : "escolha entre " + regra.um.join(", ");
    if (regra.re)
        return typeof v === "string" && regra.re.test(v) ? "" : "precisa ser " + regra.formato;
    if (regra.de !== undefined) {
        if (typeof v !== "number" || !isFinite(v) || v < regra.de || v > regra.ate || (regra.inteiro && Math.floor(v) !== v))
            return "precisa ser um número " + (regra.inteiro ? "inteiro " : "") + "de " + regra.de + " a " + regra.ate;
        return "";
    }
    if (regra.lista) {
        if (!Array.isArray(v) || v.length > 200)
            return "precisa ser uma lista";
        for (var i = 0; i < v.length; i++) {
            var m = conferirValor(regra.lista, v[i]);
            if (m)
                return "item " + (i + 1) + ": " + m;
        }
        return "";
    }
    if (regra.texto)
        return typeof v === "string" && v.length <= regra.texto ? "" : "texto longo demais";
    if (regra.modelos) {
        if (!Array.isArray(v))
            return "precisa ser uma lista";
        for (var j = 0; j < v.length; j++) {
            var md = v[j];
            if (!objeto(md) || typeof md.id !== "string" || typeof md.nome !== "string" || !objeto(md.valores))
                return "item " + (j + 1) + ": falta id, nome ou valores";
        }
        return "";
    }
    if (!objeto(v))
        return "precisa ser um objeto { }";
    var nomes = Object.keys(v);
    for (var k = 0; k < nomes.length; k++) {
        var erro = regra.telas ? conferirTela(nomes[k], v[nomes[k]]) : regra.atalhos ? conferirAtalho(nomes[k], v[nomes[k]]) : conferirEntrada(nomes[k], v[nomes[k]]);
        if (erro)
            return nomes[k] + ": " + erro;
    }
    return "";
}

// Estes textos vão para o arquivo Lua do Hyprland: só o que casa com as listas abaixo passa.
function conferirTela(nome, t) {
    if (!/^[A-Za-z0-9_.-]{1,60}$/.test(nome) || !objeto(t))
        return "nome de tela inválido";
    var regras = { modo: re(/^[0-9]{3,5}x[0-9]{3,5}(@[0-9]{1,3}(\.[0-9]+)?)?$/, "um modo como 1920x1080@60.00"), escala: num(0.5, 3), giro: um([0, 1, 2, 3]) };
    var c = Object.keys(t);
    for (var i = 0; i < c.length; i++) {
        if (!regras[c[i]])
            return "não conheço " + c[i];
        var m = conferirValor(regras[c[i]], t[c[i]]);
        if (m)
            return c[i] + " " + m;
    }
    return "";
}

function conferirAtalho(nome, combinacao) {
    if (ACOES.indexOf(nome) < 0)
        return "não conheço essa ação";
    return typeof combinacao === "string" && /^((SUPER|SHIFT|CTRL|ALT) \+ )*[A-Za-z0-9_]{1,20}$/.test(combinacao) ? "" : "precisa ser como SUPER + E";
}

function conferirEntrada(nome, v) {
    var regras = { sensibilidade: num(-1, 1), precisao: null, canhoto: null, rolagemNatural: null, velocidadeRolagem: num(0.1, 5),
        tocar: null, toqueNatural: null, semDigitar: null, repetirAtraso: inteiro(100, 2000), repetirTaxa: inteiro(1, 100), numlock: null,
        gesto3cima: um(GESTOS), gesto3baixo: um(GESTOS), gesto3lado: um(GESTOS), gesto4cima: um(GESTOS), gesto4baixo: um(GESTOS), gesto4lado: um(GESTOS) };
    return regras[nome] === undefined ? "não conheço esse item" : conferirValor(regras[nome], v);
}

function validar(chave, v) {
    if (!campos.hasOwnProperty(chave))
        return chave + ": não conheço esse ajuste";
    var m = conferirValor(campos[chave][1], v);
    return m ? campos[chave][0] + ": " + m : "";
}

// ---- Arquivo ajustes.json ----

function ordenar(v) {
    if (Array.isArray(v))
        return v.map(ordenar);
    if (!objeto(v))
        return v;
    var o = {};
    var c = Object.keys(v).sort();
    for (var i = 0; i < c.length; i++)
        o[c[i]] = ordenar(v[c[i]]);
    return o;
}

// Sempre os mesmos bytes para o mesmo conteúdo (o programa de histórico escreve igual).
function canonico(v) {
    return JSON.stringify(ordenar(v), null, 2) + "\n";
}

function escrever(mudancas, excecoes) {
    var o = { formato: FORMATO, mudancas: mudancas };
    if (excecoes && Object.keys(excecoes).length)
        o.excecoes = excecoes;
    return canonico(o);
}

// Tudo ou nada: com um erro, nada do arquivo vale. Chave desconhecida (outra versão) só avisa e fica.
function ler(texto) {
    var r = { erros: [], avisos: [], mudancas: {}, excecoes: {} };
    var o;
    try {
        o = JSON.parse(texto);
    } catch (e) {
        r.erros.push("o arquivo não é um JSON válido (" + e.message + ")");
        return r;
    }
    if (!objeto(o) || o.formato !== FORMATO || !objeto(o.mudancas)) {
        r.erros.push("falta \"formato\": " + FORMATO + " ou \"mudancas\": { }");
        return r;
    }
    var c = Object.keys(o.mudancas);
    for (var i = 0; i < c.length; i++) {
        if (!campos.hasOwnProperty(c[i]) || DADOS.indexOf(c[i]) >= 0)
            r.avisos.push("não conheço o ajuste " + c[i]);
        else {
            var m = validar(c[i], o.mudancas[c[i]]);
            if (m)
                r.erros.push(m);
        }
        r.mudancas[c[i]] = o.mudancas[c[i]];
    }
    if (objeto(o.excecoes))
        r.excecoes = o.excecoes;
    return r;
}

// ---- Cores e contraste (WCAG 2.2) ----

function canais(cor) {
    var h = cor.length === 9 ? cor.slice(3) : cor.slice(1); // o Qt escreve #aarrggbb
    return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
}

function luminancia(cor) {
    var c = canais(cor).map(function (x) {
        x /= 255;
        return x <= 0.04045 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}

function contraste(a, b) {
    var x = luminancia(a), y = luminancia(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}

// base com `alfa` de tinta por cima, como o Qt.tint.
function misturar(base, tinta, alfa) {
    var a = canais(base), b = canais(tinta);
    var s = "#";
    for (var i = 0; i < 3; i++) {
        var v = Math.round(a[i] * (1 - alfa) + b[i] * alfa).toString(16);
        s += v.length < 2 ? "0" + v : v;
    }
    return s;
}

// A mesma cor, clareada ou escurecida só o necessário para dar o mínimo sobre o fundo.
function legivel(cor, fundo, minimo) {
    var alvo = contraste("#ffffff", fundo) > contraste("#000000", fundo) ? "#ffffff" : "#000000";
    for (var a = 0; a <= 20; a++) {
        var c = misturar(cor, alvo, a / 20);
        if (contraste(c, fundo) >= minimo)
            return c;
    }
    return alvo;
}

function sobre(cor) {
    return contraste("#ffffff", cor) >= contraste("#0b0c0f", cor) ? "#ffffff" : "#0b0c0f";
}

// O céu das ondas (fundo/ondas.frag) na altura de fábrica do relógio: é contra ele que o relógio se
// lê. De cima a baixo o contraste muda menos de 0,2, e arrastar o relógio não pode ser recusado.
function fundoDoRelogio(v, escuro) {
    var tinta = v.corFundo || v.destaque;
    var meio = misturar(escuro ? "#0c0d10" : "#808080", tinta, escuro ? 0.3 : 0.45);
    var luz = misturar(escuro ? "#25262b" : "#ffffff", tinta, escuro ? 0.4 : 0.12);
    var t = 0.37 / 0.62;
    var ceu = 0.86 - 0.12 * t * t * (3 - 2 * t);
    return misturar(meio, luz, 2 * ceu - 1);
}

// Relógio sobre as ondas. Sobre uma foto não dá para conferir (muda conforme o pedaço da foto).
function problemasDeContraste(v) {
    var lista = [];
    if (!v.mostrarDiaHora || v.papel)
        return lista;
    var temas = v.tema === "auto" ? [false, true] : [v.tema === "escuro"];
    var minimo = v.relogioTamanho >= 1 ? 3 : 4.5; // texto grande ou pequeno
    for (var i = 0; i < temas.length; i++) {
        var escuro = temas[i];
        var fundo = fundoDoRelogio(v, escuro);
        var cor = v.corTexto || misturar(escuro ? "#ffffff" : "#1d1e21", v.corFundo || v.destaque, escuro ? 0.18 : 0.35);
        var razao = contraste(misturar(fundo, cor, v.relogioOpacidade), fundo);
        if (razao < minimo) {
            var chave = v.corTexto ? "corTexto" : "relogioOpacidade";
            lista.push({ chave: chave, texto: nomeDe(chave) + ": contraste " + numero(razao) + " com o fundo no tema " + (escuro ? "escuro" : "claro") + "; o mínimo é " + numero(minimo) });
            break;
        }
    }
    return lista;
}

function numero(n) {
    return (Math.round(n * 10) / 10).toString().replace(".", ",");
}

// ---- tema.json (camada 2): troca cores, cantos, tempos e espaços ----

var CORES = { fundo: "Fundo", lateral: "Barra lateral", cartao: "Cartão", fundoAlto: "Fundo de destaque", linha: "Linha", linhaForte: "Linha forte",
    texto: "Texto", textoFraco: "Texto fraco", textoInativo: "Texto desativado", sucesso: "Cor de sucesso", aviso: "Cor de aviso", perigo: "Cor de perigo" };
var TEMA = {
    raio: { controle: inteiro(0, 24), janela: inteiro(0, 24), dialogo: inteiro(0, 32) },
    movimento: { rapido: inteiro(0, 320), padrao: inteiro(0, 320), enfase: inteiro(0, 320), saida: inteiro(0, 320), maximo: inteiro(0, 320) },
    densidade: { compacta: num(0.8, 1.5), normal: num(0.8, 1.5), confortavel: num(0.8, 1.5) }
};

// padrao: { claro: {...}, escuro: {...} } das cores de fábrica.
function lerTema(texto, padrao) {
    var r = { erros: [], tema: {} };
    var o;
    try {
        o = JSON.parse(texto);
    } catch (e) {
        r.erros.push("o arquivo não é um JSON válido (" + e.message + ")");
        return r;
    }
    if (!objeto(o)) {
        r.erros.push("o arquivo precisa ser um objeto { }");
        return r;
    }
    var partes = Object.keys(o);
    for (var i = 0; i < partes.length; i++) {
        var p = partes[i];
        if ((p !== "cores" && !TEMA[p]) || !objeto(o[p])) {
            r.erros.push("não conheço " + p);
            continue;
        }
        var nomes = Object.keys(o[p]);
        for (var j = 0; j < nomes.length; j++) {
            var n = nomes[j];
            if (p === "cores") {
                if ((n !== "claro" && n !== "escuro") || !objeto(o.cores[n])) {
                    r.erros.push("cores: use claro e escuro");
                    continue;
                }
                var cs = Object.keys(o.cores[n]);
                for (var k = 0; k < cs.length; k++) {
                    var erro = CORES[cs[k]] ? conferirValor(COR, o.cores[n][cs[k]]) : "não conheço essa cor";
                    if (erro)
                        r.erros.push("cores " + n + " " + cs[k] + ": " + erro);
                }
            } else {
                var m = TEMA[p][n] ? conferirValor(TEMA[p][n], o[p][n]) : "não conheço esse item";
                if (m)
                    r.erros.push(p + " " + n + ": " + m);
            }
        }
    }
    if (!r.erros.length && o.cores)
        r.erros = contrasteDoTema(o.cores, padrao);
    if (!r.erros.length)
        r.tema = o;
    return r;
}

// Os mesmos pares que design/gerar.py confere nas cores de fábrica.
function contrasteDoTema(trocas, padrao) {
    var erros = [];
    ["claro", "escuro"].forEach(function (tema) {
        var c = Object.assign({}, padrao[tema], trocas[tema] || {});
        var pares = [];
        ["fundo", "lateral", "cartao", "fundoAlto"].forEach(function (f) {
            pares.push(["texto", f, 4.5], ["textoFraco", f, 4.5]);
        });
        ["fundo", "cartao"].forEach(function (f) {
            pares.push(["sucesso", f, 4.5], ["aviso", f, 4.5], ["perigo", f, 4.5], ["linhaForte", f, 3]);
        });
        pares.forEach(function (p) {
            var razao = contraste(c[p[0]], c[p[1]]);
            if (razao < p[2])
                erros.push(CORES[p[0]] + " sobre " + CORES[p[1]].toLowerCase() + " (tema " + tema + "): contraste " + numero(razao) + "; o mínimo é " + numero(p[2]));
        });
    });
    return erros;
}

// ---- Arquivo de tema (.cxtema): o que ele pode trocar e nada mais ----

// Só aparência. Acessibilidade, privacidade, energia, apps e textos da pessoa nunca vêm de um tema.
var TEMA_CHAVES = ["tema", "destaque", "corFundo", "corTexto", "animarFundo", "material", "opacidadeVidro", "opacidadeJanelas", "cantos", "sombras",
    "borda", "bordaDestaque", "tituloAltura", "botoesEsquerda", "tituloCentro", "densidade", "fonte", "barraTopo", "barraCentro", "barraAltura",
    "iconeTamanho", "mostrarPesquisa", "mostrarData", "simbolos", "simbolosCheios", "temaIcones", "mostrarDiaHora", "relogioDia", "relogioData",
    "relogioHora", "relogioEstilo", "relogioTamanho", "relogioOpacidade", "relogioSombra"];
var FICHA = { nome: 60, autor: 80, versao: 20, licenca: 40 };

// dados: o tema.json do pacote; padrao: as cores de fábrica.
function lerPacoteDeTema(dados, padrao) {
    var r = { erros: [], avisos: [], ficha: {}, aparencia: {}, arquivo: null };
    if (!objeto(dados) || dados.cxtema !== 1) {
        r.erros.push("não é um arquivo de tema do Cx OS");
        return r;
    }
    var conhecidos = ["cxtema", "nome", "autor", "versao", "licenca", "aparencia", "cores", "raio", "movimento", "densidade"];
    Object.keys(dados).forEach(function (c) {
        if (conhecidos.indexOf(c) < 0)
            r.erros.push("um tema não pode ter " + c);
    });
    Object.keys(FICHA).forEach(function (c) {
        var v = dados[c];
        if (typeof v !== "string" || !v.trim() || v.length > FICHA[c] || v.indexOf("\n") >= 0)
            r.erros.push("falta " + c + " no tema");
        else
            r.ficha[c] = v.trim();
    });
    var aparencia = dados.aparencia === undefined ? {} : dados.aparencia;
    if (!objeto(aparencia)) {
        r.erros.push("aparencia precisa ser um objeto { }");
        return r;
    }
    Object.keys(aparencia).forEach(function (c) {
        if (TEMA_CHAVES.indexOf(c) < 0)
            r.erros.push("um tema não pode mudar " + nomeDe(c));
        else if (c === "fonte" && FONTES.indexOf(aparencia[c]) < 0)
            r.avisos.push("a fonte " + String(aparencia[c]).slice(0, 40) + " não está instalada; ficou a sua");
        else {
            var m = validar(c, aparencia[c]);
            if (m)
                r.erros.push(m);
            else
                r.aparencia[c] = aparencia[c];
        }
    });
    var resto = {};
    ["cores", "raio", "movimento", "densidade"].forEach(function (c) {
        if (dados[c] !== undefined)
            resto[c] = dados[c];
    });
    if (Object.keys(resto).length) {
        var t = lerTema(JSON.stringify(resto), padrao);
        r.erros = r.erros.concat(t.erros);
        r.arquivo = canonico(resto);
    }
    return r;
}
