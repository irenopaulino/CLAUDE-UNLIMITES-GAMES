// Mede quanto cada travessia perdoa. Um robo escolhe a melhor manobra que acha
// (o novato usa manobras piores da lista) e repete com erro humano no dedo: pula cedo ou tarde, mira torto.
// Os erros abaixo sao HIPOTESE nossa; o teste com gente corrige.
// Sem camera lenta (2026-12-24) o arrasto custa tempo de verdade: no ar, o portal so sai
// REACAO segundos depois do pulo ou da travessia anterior, e a mira erra mais.
// node dificuldade.js [codigos...]
const SALAS = require("./salas.js"), Jogo = require("./jogo.js"), M = require("./motor.js");
const REACAO = 0.38;
const PERFIL = {
  novato: { pulo: 0.075, portal: 0.12, mira: 28, fase: 0.22, de: 4, ate: 11 },
  medio: { pulo: 0.050, portal: 0.080, mira: 19, fase: 0.14, de: 1, ate: 5 },
  treinado: { pulo: 0.028, portal: 0.045, mira: 11, fase: 0.08, de: 0, ate: 2 }
};
let sem = 1; const rnd = () => { sem = (sem * 1664525 + 1013904223) % 4294967296; return sem / 4294967296; };
const gauss = s => { let a = 0; for (let i = 0; i < 6; i++) a += rnd(); return (a - 3) * 1.414 * s; };
// salas em que a jogada cria o chao: aqui o chao ja esta no lugar
const CAIXAS = {}, PRONTA = {
  "2.6": { buracos: [[340, 670, "espinho"], [760, 1090, "espinho"]] },
  "5.4B": { buracos: [[400, 585, "lava"], [615, 790, "lava"], [950, 1200, "lava"]] },
  "5.4C": { buracos: [[960, 1175, "lava"], [1205, 1470, "lava"]] },
  "5.4": { buracos: [[400, 735, "lava"], [765, 1105, "lava"], [1135, 1480, "lava"]] }
};
function trechos(s) {   // pedacos de chao separados por fosso ou parede
  let v = [[0, s.larg]]; const corta = (a, b) => { const n = []; for (const [x, y] of v) { if (b <= x || a >= y) n.push([x, y]); else { if (a - x > 26) n.push([x, a]); if (y - b > 26) n.push([b, y]); } } v = n; };
  for (const b of s.buracos || []) corta(b[0], b[1]);
  for (const k of ["parede", "runa", "apagada", "pisca"]) for (const p of s[k] || []) if (p[1] + p[3] > M.CHAO - 26 && p[3] > 22) corta(p[0], p[0] + p[2]);
  return v.sort((a, b) => a[0] - b[0]);
}
function tenta(s, op, ini, meta, man, pf, fase) {
  const j = new Jogo(s, op); j.m.x = ini; j.m.y = M.CHAO; j.t = fase; const e = pf || { pulo: 0, portal: 0, mira: 0, fase: 0 };
  const xs = man.x + gauss(e.pulo) * 150, t2 = man.t2 + gauss(e.pulo), tp = man.tp + gauss(e.portal), t3 = man.t3 + gauss(e.pulo), tq = man.tq + gauss(e.portal), fs = gauss(e.fase);
  const a1 = [man.a1[0] + gauss(e.mira), man.a1[1] + gauss(e.mira)], a2 = [man.a2[0] + gauss(e.mira), man.a2[1] + gauss(e.mira)], desvia = 60 + gauss(e.fase * 60);
  let saiu = -1, n2 = false, np = false, nq = false, ultimo = 0, sai2 = -1, foi = man.ciclo ? false : true;
  for (let f = 0; f < 420; f++) {
    const m = j.m, c = { eixo: 1 }, t = saiu < 0 ? -1 : (f - saiu) / 60;
    if (!foi) { const q = (j.t + fs) % man.ciclo; if (Math.abs(q - man.fase) < 0.03) foi = true; else if (m.x > man.para) c.eixo = 0; }
    if (saiu < 0 && m.x >= xs && foi) { saiu = f; if (man.pula) c.pulo = true; }
    if (m.chao && s.dardo) for (const d of j.tiros) if (d.dardo && (d.x - m.x) * d.vx < 0 && Math.abs(d.x - m.x) < desvia && d.y > m.y - 34) c.pulo = true;
    if (t >= 0) {
      if (!np && man.p1 && t >= tp) { np = true; c.par = [[m.x, m.y - 14], [m.x + a1[0], m.y - 14 + a1[1]]]; }
      if (!n2 && man.d && t >= t2 && !m.chao) { n2 = true; c.pulo = true; }
      if (sai2 >= 0 && !nq && man.p2 && (f - sai2) / 60 >= tq) { nq = true; c.par = [[m.x, m.y - 14], [m.x + a2[0], m.y - 14 + a2[1]]]; }
      if (sai2 >= 0 && !n2 && man.d3 && (f - sai2) / 60 >= t3 && !m.chao) { n2 = true; c.pulo = true; }
    }
    j.passo(c); if (np && sai2 < 0 && j.ev.includes("travessia")) sai2 = f;
    if (j.falhou) return false;
    if (j.m.chao && j.m.y <= M.CHAO && j.m.x > meta[0]) return true;
    if (j.m.chao && saiu >= 0 && t > 0.3) { if (Math.abs(j.m.x - ultimo) < 1 && f - saiu > 90) return false; if (j.m.x > (op.ate || 1e9)) return true; }
    ultimo = j.m.x;
  }
  return false;
}
function sorteia(a, b, s, dois) {
  const beira = a[1], r = (x, y) => x + rnd() * (y - x), alvo = () => { const g = r(-1.35, 0.35), d = r(120, 262); return [Math.cos(g) * d, Math.sin(g) * d]; };
  const ciclos = (s.fogo || []).length ? 3 : s.pisca ? 2.4 : 0;
  const pula = rnd() < 0.8;
  return { x: beira - r(0, rnd() < 0.7 ? 34 : 200), pula, d: rnd() < 0.5, t2: r(0.18, 0.8), p1: rnd() < 0.8, tp: pula ? r(REACAO, 1.0) : rnd() < 0.6 ? 0 : r(REACAO, 1.0), a1: alvo(), d3: true, t3: r(0.05, 0.6), p2: dois && rnd() < 0.7, tq: r(REACAO, 0.9), a2: alvo(), ciclo: ciclos, fase: r(0, ciclos), para: beira - 60 };
}
function mede(s) {
  if (PRONTA[s.cod]) s = Object.assign({}, s, PRONTA[s.cod]);
  const cargas = s.cargas || 1, v = trechos(s), linhas = [], fogos = s.fogo || []; const base = { semInimigos: true, bot: true, grades: true, caixas: CAIXAS[s.cod] || [], cache: {} };
  const s2 = Object.assign({}, s, { ini: null }); sem = 7;
  for (let i = 0; i + 1 < v.length; i++) {
    const a = v[i], b = v[i + 1], ini = Math.max(a[0] + 14, Math.min(a[1] - 20, a[1] - 230)), boas = [];
    s2.fogo = fogos.filter(f => f[0] < ini || f[0] > a[1]);   // o fogo antes da beira e so esperar: a pessoa espera
    const lim = +process.env.Q || 2600;
    for (let k = 0; k < lim && boas.length < 60; k++) { const m = sorteia(a, b, s, cargas > 1); if (m.p2 && !m.p1) continue; const F = rnd() * 6; if (tenta(s2, base, ini, b, m, null, F)) boas.push(m); }
    if (!boas.length) { linhas.push({ de: a, para: b, p: null }); continue; }
    for (const m of boas) { let ok = 0; for (let k = 0; k < 24; k++) ok += tenta(s2, base, ini, b, m, PERFIL.medio, rnd() * 6) ? 1 : 0; m.nota = ok; }
    boas.sort((x, y) => y.nota - x.nota); const p = {};
    for (const [nome, pf] of Object.entries(PERFIL)) { let ok = 0; const N = 240, d = Math.min(pf.de, boas.length - 1), q = Math.min(pf.ate, boas.length) - d; for (let k = 0; k < N; k++) ok += tenta(s2, base, ini, b, boas[d + k % Math.max(1, q)], pf, rnd() * 6) ? 1 : 0; p[nome] = ok / N; }
    linhas.push({ de: a, para: b, p, m: boas[0], achou: boas.length });
  }
  return linhas;
}
module.exports = { mede, trechos, PERFIL };
if (require.main === module) {
  const quais = process.argv.slice(2);
  for (const s of SALAS) {
    if (quais.length && !quais.includes(s.cod)) continue; const L = mede(s); let q = { novato: 0, medio: 0, treinado: 0 };
    for (const l of L) if (l.p) for (const k in q) q[k] += Math.min(12, 1 / Math.max(0.05, l.p[k]) - 1);
    console.log(JSON.stringify({ cod: s.cod, erros: q, trechos: L.map(l => ({ vao: [Math.round(l.de[1]), Math.round(l.para[0])], p: l.p && Object.values(l.p).map(x => Math.round(x * 100)), achou: l.achou || 0, jeito: l.m && (l.m.pula ? "pulo" : "anda") + (l.m.p1 ? "+portal" : "") + (l.m.p2 ? "+portal" : "") })) }));
  }
}
