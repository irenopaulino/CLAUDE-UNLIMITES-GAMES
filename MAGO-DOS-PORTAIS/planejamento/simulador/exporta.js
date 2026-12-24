// Passa as salas para o Godot: node exporta.js
// Gera scripts/blocks/block_data.gd e solucoes.json (usado por confere_godot.gd).
const fs = require("fs"), S = require("./salas.js"), M = require("./motor.js"), { explora } = require("./busca.js");
const LUGAR = { 1: "Cela", 2: "Corredor", 3: "Depósito", 4: "Guardião", 5: "Posto", 6: "Fornalha", 7: "Olho-Polvo", 8: "Desvios" };
const TIPO = { goblin: "goblin", morcego: "bat", caveira: "skeleton", aranha: "spider", cultista: "cultist", "cão": "hound", olhinho: "eyelet", "GUARDIÃO": "guardian", "OLHO-POLVO": "eye" };
const ESC = { "": "", queda: "fall", tiro: "redirected", pesado: "heavy", peso: "weight" };
const campos = ["runa", "apagada", "pisca", "parede", "plat", "buracos", "bau", "segredo", "caixa", "botao", "grade", "dardo", "fogo"];
const linhas = S.map(s => {
  const o = { cod: s.cod, name: s.nome, place: LUGAR[s.lugar], hint: s.pergunta, width: s.larg, spawn: s.ini || [40, M.CHAO], cargas: s.cargas || 1, tempo: s.tempo || 0, persegue: s.persegue || 0, tip: s.dica || "" };
  for (const c of campos) o[c] = s[c] || [];
  o.alavanca = (s.alavanca || []).map(a => [a[0], a[1], a[2], a[3] || [], a[4]]);
  o.enemies = (s.quem || []).map(q => { if (!TIPO[q[0]] || !(q[3] in ESC)) throw Error(s.cod + ": " + q); return [TIPO[q[0]], q[1], q[2], ESC[q[3]]]; });
  return "\t" + JSON.stringify(o) + ",";
});
fs.writeFileSync(__dirname + "/../../scripts/blocks/block_data.gd", `extends RefCounted
## Salas da Fase 1 em blocos. GERADO por planejamento/simulador/exporta.js:
## mude planejamento/simulador/salas.js e gere de novo.
## Retangulos [x, y, largura, altura]; buracos [x0, x1, tipo];
## alavanca [x, y, grade, chao que cai, tipo]; botao [x, y, grade, alcance]; enemies [tipo, x, y, escudo].

const ROOMS := [
${linhas.join("\n")}
]
`);
// movimento puro: salas sem objeto que mude o caminho
const MOV = S.filter(s => !s.grade && !s.caixa && !s.persegue);
fs.writeFileSync(__dirname + "/solucoes.json", JSON.stringify(MOV.map(s => {
  const caiu = (s.alavanca || []).filter(a => a[3]).map(a => a[3]), r = explora(Object.assign({}, s, { plat: (s.plat || []).concat(caiu) }), {}, { cargas: s.cargas || 1 });
  return { cod: s.cod, corrente: caiu.length > 0, acoes: r.acoes };
})));
console.log(S.length, "salas,", MOV.length, "de movimento");
