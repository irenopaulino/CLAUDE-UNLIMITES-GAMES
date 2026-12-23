// Testa cada sala: (1) da para sair? (2) sem a ideia dela, fica impossivel?
// (3) mexendo em tudo sem pensar, a sala pode travar?
// node testa.js [codigo ...]
const SALAS = require("./salas.js"), { resolve } = require("./resolve.js"), { explora } = require("./busca.js");
const quais = process.argv.slice(2);
const TIRA = { portal: { portal: false }, caixa: { semCaixa: true }, alavanca: { semAlavanca: true }, inimigo: { semInimigo: true }, tiro: { semTiro: true, semDardo: true }, dois: { cargas: 1 }, dardo: { semDardo: true, semCruzado: true }, ar: { so: "chao" }, fresta: { semFresta: true } };
// prova curta: abre tudo menos o que depende da ideia; se nem assim sai, a ideia e obrigatoria
function provaCurta(s, i, cargas) {
  const q = s.quem || [], g = (s.grade || []).map(() => 1);
  if (i === "caixa" && q.some(e => e[3] === "pesado") || i === "inimigo" && q.some(e => e[3] === "queda") || i === "tiro" && q.some(e => e[3] === "tiro")) return true;
  if (i === "alavanca") { if ((s.alavanca || []).some(a => a[3])) return false; for (const a of s.alavanca || []) if (a[2] >= 0) g[a[2]] = 0; }
  else if (i === "caixa" && !q.some(e => e[3] === "peso") || i === "inimigo" && !(s.caixa || []).length) for (const b of s.botao || []) g[b[2]] = 0;
  else return false;
  return g.some(v => !v) && !explora(s, { grades: g }, { cargas }).saiu;
}
let falhas = 0;
for (const s of SALAS) {
  if (quais.length && !quais.includes(s.cod)) continue;
  const cargas = s.cargas || 1, t = Date.now(), r = resolve(s, { cargas, limite: 120 }), ruins = [];
  if (!r.ok) ruins.push(r.esgotou ? "NÃO TEM SOLUÇÃO" : "busca não terminou");
  for (const i of s.ideia) {
    if (i === "runa") { const q = resolve(Object.assign({}, s, { runa: [], pisca: [] }), { cargas }); if (q.ok && q.passos.length + q.pares >= r.passos.length + r.pares) ruins.push("a runa não muda nada"); continue; }
    if (provaCurta(s, i, cargas)) continue;
    const q = resolve(s, Object.assign({ cargas, limite: 120 }, TIRA[i]));
    if (q.ok) ruins.push(`dá para passar sem ${i}: ${q.passos.join(" > ") || q.pares + " pares " + JSON.stringify(q.portais)}`); else if (!q.esgotou) ruins.push(`sem ${i}: não terminou`);
  }
  // trava: pega configuracoes variadas e tenta resolver a partir delas
  let trava = "";
  if (s.caixa || s.botao || s.alavanca || (s.quem || []).some(q => q[3] !== "")) {
    const v = resolve(s, { cargas, coleta: true, limite: 24 }).visitadas.slice(1), n = Math.min(+process.env.N || 6, v.length); let presas = [];
    for (let k = 0; k < n; k++) { const c = v[Math.floor(k * v.length / n)]; const q = resolve(s, { cargas, inicio: c, limite: 60 }); if (!q.ok) presas.push((q.esgotou ? "" : "?") + c[1][0][2].join("+")); }
    trava = presas.length ? ` TRAVA ${presas.length}/${n}: ${presas.join(" ; ")}` : ` sem trava em ${n}`;
  }
  falhas += ruins.length ? 1 : 0;
  console.log(`${s.cod.padEnd(3)} ${s.nome.padEnd(20)} ${ruins.length ? "ERRO " + ruins.join(" | ") : "ok"}${trava} :: ${r.ok ? (r.passos.join(" > ") + ` +${r.pares}p ${JSON.stringify(r.portais)}`) : ""} ${((Date.now() - t) / 1000).toFixed(1)}s`);
}
process.exitCode = falhas ? 1 : 0;
