.pragma library
// O que o notch mostra e em que telas, sem nada do Qt, para ci/notch-teste.mjs rodar também no node.

function interna(nome) {
    return /^(eDP|LVDS|DSI)/.test(nome);
}

// telas: [{ name, x, y }]. A principal é a escolhida, se estiver ligada; senão a tela do próprio
// notebook; senão a do canto de cima, à esquerda.
function principal(telas, escolhida) {
    function achar(serve) {
        for (var i = 0; i < telas.length; i++)
            if (serve(telas[i]))
                return telas[i].name;
        return "";
    }
    return achar(function (t) { return t.name === escolhida; })
        || achar(function (t) { return interna(t.name); })
        || achar(function (t) { return t.x === 0 && t.y === 0; })
        || (telas.length ? telas[0].name : "");
}

function comNotch(telas, escolhida, outras) {
    var p = principal(telas, escolhida);
    return telas.map(function (t) { return t.name; }).filter(function (n) { return n === p || outras.indexOf(n) >= 0; });
}

// O recorte da câmera só existe na tela do próprio notebook; monitor externo usa sempre a barra.
function recorte(posicao, nome) {
    return posicao === "recorte" && interna(nome);
}

// e: ligado, gravacao (há gravação e o indicador é do notch), midia/bateria/urgente (funções ligadas),
// temMidia, temBateria, urgentes (quantos), urgenteAberto, evento ("", "midia" ou "bateria"), sobre
// (mouse em cima), aberto (pelo teclado).
function ver(e) {
    var pede = e.ligado && (e.sobre || e.aberto);
    var urgente = e.ligado && e.urgente && e.urgentes > 0;
    var midia = e.ligado && e.midia && e.temMidia && (pede || e.evento === "midia");
    var bateria = e.ligado && e.bateria && e.temBateria && (pede || e.evento === "bateria");
    if (!(pede || (urgente && e.urgenteAberto) || midia || bateria)) {
        if (e.gravacao)
            return { modo: "atividade", secoes: ["gravacao"] };
        return { modo: e.ligado ? "repouso" : "oculto", secoes: [] };
    }
    var secoes = [];
    if (e.gravacao)
        secoes.push("gravacao");
    if (urgente)
        secoes.push("urgente");
    if (midia)
        secoes.push("midia");
    if (bateria)
        secoes.push("bateria");
    return { modo: "expandido", secoes: secoes.length ? secoes : ["vazio"] };
}

// Um fluxo do PipeWire que é um programa ouvindo o microfone: não o nosso gravador, nem quem só
// escuta o som que sai ou mede o volume.
function ouveMicrofone(p) {
    return p["media.class"] === "Stream/Input/Audio" && p["stream.capture.sink"] !== "true" && p["stream.monitor"] !== "true"
        && p["application.process.binary"] !== "wf-recorder" && !/^cxos/.test(p["media.name"] || "") && !/loopback/.test(p["node.name"] || "");
}
