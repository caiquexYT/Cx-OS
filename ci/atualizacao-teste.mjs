// Quando procurar, avisar e lembrar de reiniciar (shell/cx/Atualizacao.js).
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const raiz = new URL("..", import.meta.url).pathname;
const fonte = readFileSync(raiz + "shell/cx/Atualizacao.js", "utf8").replace(".pragma library", "");
const A = new Function(fonte + "; return { DIA, PRAZO, dia, deveProcurar, versaoNova, deveAvisar, amanha, proximaNoite, noite, chaves, pendente, reinicio, grupos, trocaInterface, semRevisao };")();

const d = (h, m = 0, dia = 5) => new Date(2027, 0, dia, h, m);
const s = data => Math.floor(data.getTime() / 1000);

// Desligada de fábrica: nunca procura. Ligada: uma vez por dia, a partir da hora.
assert.equal(A.deveProcurar(d(23), false, 12, ""), false);
assert.equal(A.deveProcurar(d(11, 59), true, 12, ""), false);
assert.equal(A.deveProcurar(d(12), true, 12, ""), true);
assert.equal(A.deveProcurar(d(15), true, 12, A.dia(d(12))), false);
assert.equal(A.deveProcurar(d(12, 0, 6), true, 12, A.dia(d(12))), true);

const saida = "bash 5.2-1 -> 5.3-1\ncxos-desktop 0.1.0.r10-1 -> 0.1.0.r11-1\n";
assert.equal(A.versaoNova(saida), "0.1.0.r11-1");
assert.equal(A.semRevisao("Cx OS 9\n\nBom saber:\n- x\n\nRevisado por: Fulana\n"), "Cx OS 9\n\nBom saber:\n- x");
assert.equal(A.versaoNova("bash 5.2-1 -> 5.3-1\n"), "");

// Lembrar amanhã e "não atualizar" valem só para a versão em questão.
assert.equal(A.deveAvisar("r11", "", 0, s(d(12))), true);
assert.equal(A.deveAvisar("r11", "r11", 0, s(d(12))), false);
assert.equal(A.deveAvisar("r12", "r11", 0, s(d(12))), true);
assert.equal(A.deveAvisar("r11", "", A.amanha(d(12)), s(d(23, 59))), false);
assert.equal(A.deveAvisar("r11", "", A.amanha(d(12)), s(d(0, 0, 6))), true);
assert.equal(A.deveAvisar("", "", 0, s(d(12))), false);

// Reinício: só no mesmo boot, adiável por até 7 dias, nunca com a bateria no fim.
const desde = s(d(10));
const p = A.pendente(`boot=abc\ndesde=${desde}\npacotes=linux mesa `, "abc");
assert.deepEqual(p, { desde, pacotes: ["linux", "mesa"] });
assert.equal(A.pendente(`boot=abc\ndesde=${desde}\n`, "outro"), null);
assert.equal(A.pendente("", "abc"), null);
assert.equal(A.reinicio(p, 0, desde, false), "avisar");
assert.equal(A.reinicio(p, 0, desde, true), "nao");
assert.equal(A.reinicio(p, desde + A.PRAZO, desde + A.PRAZO - 1, false), "nao");
assert.equal(A.reinicio(p, desde + 30 * A.DIA, desde + A.PRAZO, false), "vencido");
assert.equal(A.reinicio(null, 0, desde, false), "nao");

// À noite: às 23h de hoje (ou de amanhã); de manhã já passou e nada reinicia.
assert.equal(A.proximaNoite(d(10)), s(d(23)));
assert.equal(A.proximaNoite(d(23, 30)), s(d(23, 0, 6)));
assert.equal(A.noite(s(d(23)), s(d(22, 59))), "esperar");
assert.equal(A.noite(s(d(23)), s(d(23, 1))), "agora");
assert.equal(A.noite(s(d(23)), s(d(8, 0, 6))), "passou");
assert.equal(A.noite(0, s(d(23))), "esperar");

assert.deepEqual(A.grupos(["linux", "mesa", "systemd", "linux-firmware", "hyprland", "glibc"]), ["nucleo", "video", "base", "firmware", "janelas"]);
assert.equal(A.trocaInterface("upgraded cxos-desktop 1 -> 2\n"), true);
assert.equal(A.trocaInterface("upgraded bash 1 -> 2\n"), false);
console.log("atualização: tudo certo");
