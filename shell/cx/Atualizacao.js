.pragma library
// Quando procurar, quando avisar e quando lembrar de reiniciar (atualização, seções 1.1 e 1.3).
// Sem nada do Qt, para ci/atualizacao-teste.mjs rodar também no node. Tempos em segundos desde 1970.

var DIA = 86400;
var PRAZO = 7 * DIA; // depois disso o aviso de reinício não sai mais (e continua sem reiniciar nada)
var NOITE = 23; // "à noite" é às 23h
var JANELA = 2 * 3600; // computador desligado ou suspenso às 23h: de manhã não reinicia

function dia(agora) { // agora: Date, no fuso da pessoa
    return agora.getFullYear() + "-" + (agora.getMonth() + 1) + "-" + agora.getDate();
}

// A checagem diária: só ligada, uma vez por dia, a partir da hora escolhida.
function deveProcurar(agora, ligada, hora, ultima) {
    return ligada && agora.getHours() >= hora && ultima !== dia(agora);
}

// Saída do checkupdates: "nome antiga -> nova" por linha.
function versaoNova(saida) {
    var m = /^cxos-desktop \S+ -> (\S+)\s*$/m.exec(saida);
    return m ? m[1] : "";
}

function deveAvisar(versao, ignorada, lembrarEm, agoraS) {
    return !!versao && versao !== ignorada && agoraS >= (lembrarEm || 0);
}

// "Lembrar amanhã": a partir da meia-noite.
function amanha(agora) {
    return Math.floor(new Date(agora.getFullYear(), agora.getMonth(), agora.getDate() + 1).getTime() / 1000);
}

function proximaNoite(agora) {
    var alvo = new Date(agora.getFullYear(), agora.getMonth(), agora.getDate(), NOITE);
    if (alvo <= agora)
        alvo.setDate(alvo.getDate() + 1);
    return Math.floor(alvo.getTime() / 1000);
}

// "esperar" antes das 23h; "agora" na janela; "passou" se o computador não estava ligado na hora.
function noite(alvo, agoraS) {
    if (!alvo || agoraS < alvo)
        return "esperar";
    return agoraS < alvo + JANELA ? "agora" : "passou";
}

// Linhas "chave=valor".
function chaves(texto) {
    var r = {};
    String(texto).split("\n").forEach(function (l) {
        var i = l.indexOf("=");
        if (i > 0)
            r[l.slice(0, i)] = l.slice(i + 1);
    });
    return r;
}

// O arquivo "reiniciar" só vale no mesmo boot em que foi escrito: reiniciou, acabou.
function pendente(texto, boot) {
    var r = chaves(texto);
    if (!boot || r.boot !== boot || !Number(r.desde))
        return null;
    return { desde: Number(r.desde), pacotes: (r.pacotes || "").split(" ").filter(Boolean) };
}

// "nao", "avisar" (dá para adiar) ou "vencido" (passou de 7 dias).
function semRevisao(texto) { // "Revisado por:" é para quem publica, não para quem atualiza
    return String(texto).replace(/^Revisado por:.*$/m, "").trim();
}

function reinicio(pend, adiadoAte, agoraS, bateriaBaixa) {
    if (!pend || bateriaBaixa)
        return "nao";
    if (agoraS - pend.desde >= PRAZO)
        return "vencido";
    return agoraS >= (adiadoAte || 0) ? "avisar" : "nao";
}

// O que o reinício vai trocar, em grupos que a pessoa entende.
function grupos(pacotes) {
    var g = [];
    var regras = [["nucleo", /^linux(-lts|-zen|-hardened)?$/], ["video", /^(mesa|nvidia|vulkan-)/],
        ["firmware", /^(linux-firmware|amd-ucode|intel-ucode)/], ["janelas", /^(hyprland|aquamarine)$/]];
    (pacotes || []).forEach(function (p) {
        var nome = "base";
        for (var i = 0; i < regras.length; i++)
            if (regras[i][1].test(p)) {
                nome = regras[i][0];
                break;
            }
        if (g.indexOf(nome) < 0)
            g.push(nome);
    });
    return g;
}

// A interface precisa ser reaberta para valer o que chegou?
function trocaInterface(mudou) {
    return /^(upgraded|downgraded|reinstalled) (cxos-desktop|quickshell|qt6-base|qt6-declarative) /m.test(mudou);
}
