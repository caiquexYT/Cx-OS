// Estados e transições do notch (T-01), sem tela: node ci/notch-teste.mjs
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const raiz = new URL("..", import.meta.url).pathname;
const ler = f => readFileSync(raiz + f, "utf8").replace(/^\.pragma library$/m, "");
const N = new Function(ler("shell/cx/NotchEstado.js") + "; return { principal, comNotch, recorte, ver, ouveMicrofone };")();

const base = { ligado: true, gravacao: false, midia: true, temMidia: false, bateria: true, temBateria: false, urgente: true, urgentes: 0, urgenteAberto: false, evento: "", sobre: false, aberto: false };
const ver = m => { const r = N.ver({ ...base, ...m }); return `${r.modo}[${r.secoes}]`; };

// Repouso, expandido (evento, mouse, teclado) e oculto (desligado).
assert.equal(ver({}), "repouso[]");
assert.equal(ver({ ligado: false }), "oculto[]");
assert.equal(ver({ sobre: true }), "expandido[vazio]");
assert.equal(ver({ aberto: true }), "expandido[vazio]");
assert.equal(ver({ ligado: false, sobre: true, aberto: true }), "oculto[]");
// Música: abre no evento, fica fechada só por estar tocando, aparece com o mouse; desligada, nunca.
assert.equal(ver({ temMidia: true }), "repouso[]");
assert.equal(ver({ temMidia: true, evento: "midia" }), "expandido[midia]");
assert.equal(ver({ temMidia: true, sobre: true }), "expandido[midia]");
assert.equal(ver({ temMidia: true, midia: false, evento: "midia" }), "repouso[]");
assert.equal(ver({ midia: false, temMidia: true, sobre: true }), "expandido[vazio]");
// Bateria: idem; sem bateria (computador de mesa) não mostra nada.
assert.equal(ver({ temBateria: true, evento: "bateria" }), "expandido[bateria]");
assert.equal(ver({ evento: "bateria" }), "repouso[]");
assert.equal(ver({ temBateria: true, bateria: false, evento: "bateria" }), "repouso[]");
// Urgente: abre quando chega; depois do tempo fecha, e volta a aparecer com o mouse.
assert.equal(ver({ urgentes: 1, urgenteAberto: true }), "expandido[urgente]");
assert.equal(ver({ urgentes: 1 }), "repouso[]");
assert.equal(ver({ urgentes: 1, sobre: true }), "expandido[urgente]");
assert.equal(ver({ urgentes: 1, urgenteAberto: true, urgente: false }), "repouso[]");
assert.equal(ver({ urgentes: 0, urgenteAberto: true }), "repouso[]");
// Gravação: indicador em repouso, controles com o mouse, e continua com o notch desligado (P-03).
assert.equal(ver({ gravacao: true }), "atividade[gravacao]");
assert.equal(ver({ gravacao: true, sobre: true }), "expandido[gravacao]");
assert.equal(ver({ gravacao: true, ligado: false }), "atividade[gravacao]");
assert.equal(ver({ gravacao: true, ligado: false, sobre: true }), "atividade[gravacao]");
// Tudo junto, na ordem em que aparece.
assert.equal(ver({ gravacao: true, urgentes: 2, urgenteAberto: true, temMidia: true, temBateria: true, aberto: true }), "expandido[gravacao,urgente,midia,bateria]");

// Telas: a principal é a escolhida, senão a do notebook, senão a do canto.
const telas = [{ name: "HDMI-A-1", x: 1920, y: 0 }, { name: "eDP-1", x: 0, y: 0 }, { name: "DP-2", x: 3840, y: 0 }];
assert.equal(N.principal(telas, ""), "eDP-1");
assert.equal(N.principal(telas, "DP-2"), "DP-2");
assert.equal(N.principal(telas, "DESLIGADA"), "eDP-1");
assert.equal(N.principal([telas[2], { name: "DP-3", x: 0, y: 0 }], ""), "DP-3");
assert.equal(N.principal([], ""), "");
assert.deepEqual(N.comNotch(telas, "", []), ["eDP-1"]);
assert.deepEqual(N.comNotch(telas, "HDMI-A-1", ["DP-2", "sumiu"]), ["HDMI-A-1", "DP-2"]);
assert.equal(N.recorte("recorte", "eDP-1"), true);
assert.equal(N.recorte("recorte", "HDMI-A-1"), false);
assert.equal(N.recorte("barra", "eDP-1"), false);

// Microfone: só programas ouvindo de verdade.
const mic = { "media.class": "Stream/Input/Audio", "application.name": "parecord" };
assert.equal(N.ouveMicrofone(mic), true);
assert.equal(N.ouveMicrofone({ ...mic, "media.class": "Stream/Output/Audio" }), false);
assert.equal(N.ouveMicrofone({ ...mic, "stream.capture.sink": "true" }), false);
assert.equal(N.ouveMicrofone({ ...mic, "stream.monitor": "true" }), false);
assert.equal(N.ouveMicrofone({ ...mic, "application.process.binary": "wf-recorder" }), false);
assert.equal(N.ouveMicrofone({ ...mic, "media.name": "cxos-mic" }), false);
assert.equal(N.ouveMicrofone({ ...mic, "node.name": "input.loopback-12" }), false);

// Contraste (V-01): texto e destaques se leem (AA) sobre os três fundos.
const R = new Function("const QT_TRANSLATE_NOOP = (c, t) => t;\n" + ler("shell/cx/Regras.js") + "; return { contraste, legivel };")();
const tokens = JSON.parse(readFileSync(raiz + "design/tokens.json", "utf8"));
for (const fundo of ["#000000", tokens.cor.escuro.fundo, tokens.cor.escuro.cartao]) {
    for (const texto of [tokens.cor.escuro.texto, tokens.cor.escuro.textoFraco, tokens.cor.escuro.aviso])
        assert.ok(R.contraste(texto, fundo) >= 4.5, `${texto} sobre ${fundo}`);
    assert.ok(R.contraste(tokens.cor.escuro.perigo, fundo) >= 3);
    assert.ok(R.contraste(tokens.cor.escuro.texto, tokens.cor.escuro.fundoAlto) >= 4.5);
    for (const d of tokens.destaques)
        assert.ok(R.contraste(R.legivel(d[0] === "#2b2d31" ? d[3] : d[0], fundo, 4.5), fundo) >= 4.5, `${d[2]} sobre ${fundo}`);
}
console.log("notch: ok");
