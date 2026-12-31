// Regras dos ajustes (shell/cx/Regras.js): cobertura, valores de fábrica, erros e contraste.
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const raiz = new URL("..", import.meta.url).pathname;
const fonte = readFileSync(raiz + "shell/cx/Regras.js", "utf8").replace(".pragma library", "");
const R = new Function("const QT_TRANSLATE_NOOP = (contexto, texto) => texto;\n" + fonte + "; return { campos, DADOS, validar, ler, escrever, canonico, contraste, legivel, sobre, problemasDeContraste, lerTema, lerPacoteDeTema };")();

const pref = readFileSync(raiz + "shell/cx/Preferencias.qml", "utf8");
const bloco = pref.slice(pref.indexOf("id: dados"), pref.indexOf("// FIM dos padrões"));
const padroes = {};
for (const [, tipo, nome, valor] of bloco.matchAll(/property (string|bool|int|real|var) (\w+): (.*)$/gm))
    padroes[nome] = JSON.parse(valor.replace("({})", "{}"));

// Toda escolha gravada tem regra, e toda regra tem uma escolha.
assert.deepEqual(Object.keys(padroes).sort(), Object.keys(R.campos).sort());
for (const [c, v] of Object.entries(padroes))
    assert.equal(R.validar(c, v), "", `padrão de ${c}`);

assert.match(R.validar("textoEscala", 3), /de 1 a 2/);
assert.match(R.validar("destaque", "azul"), /cor/);
assert.match(R.validar("sombras", "sim"), /true ou false/);
assert.match(R.validar("atalhos", { area: 'SUPER + D", os.execute("x' }), /SUPER/);
assert.match(R.validar("telas", { "DP-1": { modo: "); os.exit(" } }), /modo/);
assert.equal(R.validar("atalhos", { desfazer: "SUPER + CTRL + Z" }), "");
assert.match(R.validar("entrada", { gesto3cima: "rm" }), /escolha/);

// Arquivo: tudo ou nada; chave de outra versão só avisa.
assert.equal(R.ler("{").erros.length, 1);
assert.equal(R.ler('{"formato":1,"mudancas":{}}').erros.length, 1);
const r = R.ler(R.escrever({ tema: "claro", textoEscala: 9, novo: 1 }));
assert.equal(r.erros.length, 1);
assert.equal(r.avisos.length, 1);
assert.equal(R.escrever({}), '{\n  "formato": 2,\n  "mudancas": {}\n}\n');
assert.equal(R.escrever({ b: 1, a: { d: 1, c: 2 } }), R.escrever({ a: { c: 2, d: 1 }, b: 1 }));

// Relógio: o de fábrica passa nos dois temas e em todas as cores de destaque; cinza sobre cinza não.
const tokens = JSON.parse(readFileSync(raiz + "design/tokens.json", "utf8"));
for (const [destaque] of tokens.destaques)
    for (const tema of ["claro", "escuro", "auto"])
        assert.deepEqual(R.problemasDeContraste({ ...padroes, destaque, tema }), [], `${destaque} ${tema}`);
assert.match(R.problemasDeContraste({ ...padroes, corTexto: "#1b1c1f" })[0].texto, /o mínimo é 3/);
assert.match(R.problemasDeContraste({ ...padroes, tema: "claro", relogioOpacidade: 0.25 })[0].texto, /opacidade/);
assert.deepEqual(R.problemasDeContraste({ ...padroes, corTexto: "#1b1c1f", papel: "/foto.jpg" }), []);

// Cores derivadas do destaque nunca ficam ilegíveis, qualquer que seja o matiz.
for (let h = 0; h < 360; h += 15) {
    const f = n => {
        const k = (n + h / 30) % 12, x = 0.5 - 0.3 * Math.max(-1, Math.min(k - 3, 9 - k, 1));
        return Math.round(x * 255).toString(16).padStart(2, "0");
    };
    const cor = "#" + f(0) + f(8) + f(4);
    for (const fundo of ["#ffffff", "#16171b"])
        assert.ok(R.contraste(R.legivel(cor, fundo, 4.5), fundo) >= 4.5, `${cor} sobre ${fundo}`);
    assert.ok(R.contraste(R.sobre(cor), cor) >= 4.4, `texto sobre ${cor}`);
}

// tema.json: de fábrica passa; texto da cor do fundo é recusado dizendo o campo.
assert.deepEqual(R.lerTema("{}", tokens.cor).erros, []);
assert.deepEqual(R.lerTema(JSON.stringify({ cores: tokens.cor, raio: tokens.raio }), tokens.cor).erros, []);
assert.match(R.lerTema('{"cores":{"escuro":{"texto":"#0b0c0f"}}}', tokens.cor).erros[0], /Texto sobre fundo \(tema escuro\): contraste 1/);
assert.match(R.lerTema('{"raio":{"janela":900}}', tokens.cor).erros[0], /raio janela/);

console.log("regras ok: " + Object.keys(padroes).length + " ajustes");

// Arquivo de tema (.cxtema).
const ficha = { cxtema: 1, nome: "Mar", autor: "Ana", versao: "1.0", licenca: "CC0" };
let p = R.lerPacoteDeTema({ ...ficha, aparencia: { destaque: "#3a6ea8", cantos: "quadrado" }, raio: { janela: 4 } }, tokens.cor);
assert.deepEqual(p.erros, []);
assert.deepEqual(p.aparencia, { destaque: "#3a6ea8", cantos: "quadrado" });
assert.ok(p.arquivo.includes('"janela": 4'));
assert.ok(R.lerPacoteDeTema({ ...ficha, aparencia: { bloqueioMensagem: "x" } }, tokens.cor).erros[0].includes("não pode mudar"));
assert.ok(R.lerPacoteDeTema({ ...ficha, aparencia: { textoEscala: 1.5 } }, tokens.cor).erros.length);
assert.ok(R.lerPacoteDeTema({ ...ficha, comando: "rm" }, tokens.cor).erros.length);
assert.ok(R.lerPacoteDeTema({ ...ficha, cores: { escuro: { texto: "#222222" } } }, tokens.cor).erros[0].includes("contraste"));
p = R.lerPacoteDeTema({ ...ficha, aparencia: { fonte: "Comic Sans" } }, tokens.cor);
assert.deepEqual([p.erros, p.aparencia], [[], {}]);
assert.ok(p.avisos[0].includes("não está instalada"));
console.log("tema em arquivo ok");
