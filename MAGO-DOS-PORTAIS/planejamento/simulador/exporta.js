// Passa as salas para o Godot: node exporta.js
// Gera scripts/blocks/block_data.gd e solucoes.json (usado por confere_godot.gd).
const fs = require("fs"), S = require("./salas.js"), M = require("./motor.js"), { explora } = require("./busca.js");
const FEITAS = S.filter(s => s.lugar <= 2), TIPO = { goblin: "goblin", morcego: "bat", caveira: "skeleton", aranha: "spider" }, ESC = { "": "", queda: "fall" };
const campos = ["runa", "apagada", "pisca", "parede", "plat", "buracos", "bau", "segredo"];
const linhas = FEITAS.map(s => {
  const o = { cod: s.cod, name: s.nome, hint: s.pergunta, width: s.larg, spawn: s.ini || [40, M.CHAO] };
  for (const c of campos) o[c] = s[c] || [];
  o.corrente = (s.alavanca || []).map(a => { if (a[4] !== "corrente") throw Error(s.cod + ": alavanca ainda nao existe no Godot"); return [a[0], a[1], ...a[3]]; });
  for (const c of ["caixa", "botao", "grade", "dardo", "fogo", "tempo", "persegue"]) if (s[c]) throw Error(s.cod + ": " + c + " ainda nao existe no Godot");
  o.enemies = (s.quem || []).map(q => { if (!TIPO[q[0]] || !(q[3] in ESC)) throw Error(s.cod + ": " + q); return [TIPO[q[0]], q[1], q[2], ESC[q[3]]]; });
  return "\t" + JSON.stringify(o) + ",";
});
fs.writeFileSync(__dirname + "/../../scripts/blocks/block_data.gd", `extends RefCounted
## Salas da Fase 1 em blocos. GERADO por planejamento/simulador/exporta.js:
## mude planejamento/simulador/salas.js e gere de novo.
## Retangulos [x, y, largura, altura]; buracos [x0, x1, tipo];
## corrente [x, y, x do chao que cai, y, largura]; enemies [tipo, x, y, escudo].

const ROOMS := [
${linhas.join("\n")}
]
`);
fs.writeFileSync(__dirname + "/solucoes.json", JSON.stringify(FEITAS.map(s => {
  const caiu = (s.alavanca || []).map(a => a[3]), r = explora(Object.assign({}, s, { plat: (s.plat || []).concat(caiu) }), {}, { cargas: 1 });
  return { cod: s.cod, corrente: caiu.length > 0, acoes: r.acoes };
})));
console.log(FEITAS.length, "salas");
