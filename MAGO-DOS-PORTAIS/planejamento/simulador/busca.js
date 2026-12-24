// Procura todos os lugares que o mago alcanca numa sala e o menor numero de
// portais para sair dela. Busca por camadas: camada k = usou k pares.
const M = require("./motor.js");
const QUADROS = 4, CX = 4, CY = 4, NX = 640, NY = 90; // uma decisao a cada 4 quadros
const LIM = 1800000;
let X, Y, VX, VY, CO, PC, FL, RA, PAI, AC, TE, BITS;
function memoria() {
  if (X) { BITS.fill(0); return; }
  X = new Float32Array(LIM); Y = new Float32Array(LIM); VX = new Float32Array(LIM); VY = new Float32Array(LIM); CO = new Float32Array(LIM); PC = new Float32Array(LIM);
  FL = new Uint8Array(LIM); PAI = new Int32Array(LIM); RA = new Uint8Array(LIM); AC = new Int32Array(LIM); TE = new Int32Array(LIM);
  BITS = new Uint8Array(Math.ceil(NX * NY * 5 * 37 * 64 / 8));
}
function consertaSaida(m, sol) {   // correcao do bug: nunca sair enterrado no piso nem no teto
  for (const r of sol) {
    if (!(m.x - 7.5 < r.x + r.l && m.x + 7.5 > r.x && m.y > r.y && m.y - M.ALT < r.y + r.a)) continue;
    if (m.y - r.y < 22) m.y = r.y; else if (r.y + r.a - (m.y - M.ALT) < 22) m.y = r.y + r.a + M.ALT + 0.1;
  }
}
// espinho e lava matam no toque; no fosso o jogo so mata em y 340, e da para abrir portal caindo
const perigo = (m, s) => m.y > M.CHAO + 14 && (m.y > 340 || (s.buracos || []).some(b => b[2] !== "fosso" && m.x > b[0] - 8 && m.x < b[1] + 8));
/* opts: cargas (pares no ar), portal, max (pares), tudo (nao para na saida),
   inis [[x,y]], botoes [[x,y,grade]], alvo(m) */
function explora(s, cfg, opts) {
  const o = Object.assign({ cargas: 1, portal: true, max: 14, ini: s.ini || [40, M.CHAO] }, opts);
  memoria();
  const sol = M.solidos(s, cfg), cor = M.cortes(s, cfg, false), alvo = o.alvo || (m => m.x > s.larg - 28);
  const alvos = []; for (let x = 20; x < s.larg - 10; x += 20) for (let y = 38; y <= 218; y += 18) if (!M.dentro(x, y, sol, 7)) alvos.push([x, y]);
  // flags: 1 chao, 2 pulo no ar, 4.. cargas (0-3)
  let n = 0, fim = -1, camFim = -1;
  const pontos = [], temPonto = new Set();
  const anota = (x, y, ch, i) => { const k = Math.round(x / 24) * 200 + Math.round((y + 40) / 24) * 4 + ch * 2 + (FL[i] >> 2 ? 1 : 0); if (!temPonto.has(k)) { temPonto.add(k); pontos.push([x, y, RA[i], ch, VX[i], VY[i], FL[i]]); } };
  function poe(x, y, vx, vy, co, pc, fl, pai, ac, te) {
    const k = ((((Math.round(x / CX) * NY + Math.max(0, Math.min(NY - 1, Math.round((y + 10) / CY)))) * 5 + Math.max(-2, Math.min(2, Math.round(vx / 130))) + 2) * 37 + Math.max(0, Math.min(36, Math.round((vy + 540) / 30)))) * 64 + (fl & 1) + (fl & 2) + (fl >> 2) * 4 + (co > 0.05 ? 16 : 0) + (pc > 0.2 ? 32 : 0));
    const b = k >> 3, z = 1 << (k & 7); if (BITS[b] & z || n >= LIM) return -1; BITS[b] |= z;
    X[n] = x; Y[n] = y; VX[n] = vx; VY[n] = vy; CO[n] = co; PC[n] = pc; FL[n] = fl; PAI[n] = pai; RA[n] = pai < 0 ? -1 - pai : RA[pai]; AC[n] = ac; TE[n] = te; return n++;
  }
  const corDe = i => {                 // em pe no botao, a grade dele esta aberta
    if (!o.botoes || !(FL[i] & 1)) return cor; let g = null;
    for (const b of o.botoes) if (Math.abs(X[i] - b[0]) < 20 && Math.abs(Y[i] - b[1]) < 8) { g = g || ((cfg && cfg.grades) || []).slice(); g[b[2]] = 1; }
    return g ? M.cortes(s, { grades: g }, false) : cor;
  };
  (o.inis || [o.ini]).forEach((p, i) => { const ar = p[3] === 0, q = ar ? poe(p[0], p[1], p[4], p[5], 0, 0, p[6], -1 - i, -1, 0) : poe(p[0], p[1], 0, 0, M.COIOTE, 0, 1 + 2 + o.cargas * 4, -1 - i, -1, 0); if (q >= 0) anota(p[0], p[1], ar ? 0 : 1, q); });
  const m = M.mago(0, 0), chegou = new Set(), de = new Set(); let ini = 0;
  for (let k = 0; k <= o.max; k++) {
    for (let q = ini; q < n; q++) {
      const fl = FL[q], podePular = (fl & 3) || CO[q] > 0;
      for (let a = 0; a < 6; a++) {
        const eixo = a % 3 === 0 ? 1 : a % 3 === 1 ? 0 : -1, pula = a > 2; if (pula && !podePular) break;
        m.x = X[q]; m.y = Y[q]; m.vx = VX[q]; m.vy = VY[q]; m.chao = !!(fl & 1); m.ar = !!(fl & 2); m.cargas = fl >> 2; m.coiote = CO[q]; m.pcd = PC[q]; m.buffer = 0; m.empurra = 0;
        let morto = false;
        for (let f = 0; f < QUADROS; f++) {
          M.passo(m, eixo, pula && f === 0, sol, s.larg, o.cargas);
          if (perigo(m, s)) { morto = true; break; }
          if (alvo(m)) { if (fim < 0) { fim = poe(m.x, m.y, m.vx, m.vy, m.coiote, m.pcd, 0, q, a, TE[q] + f + 1); if (fim < 0) fim = q; camFim = k; } morto = true; break; }
        }
        if (fim >= 0 && !o.tudo) return resumo();
        if (morto) continue;
        const nf = (m.chao ? 1 : 0) + (m.chao || m.ar ? 2 : 0) + (m.chao ? o.cargas : m.cargas) * 4;
        const z = poe(m.x, m.y, m.vx, m.vy, m.coiote, m.pcd, nf, q, a, TE[q] + QUADROS); if (z >= 0) anota(m.x, m.y, m.chao ? 1 : 0, z);
      }
    }
    if (!o.portal) break;
    const ate = n;
    for (let i = ini; i < ate; i++) {
      const fl = FL[i]; if (PC[i] > 0 || fl >> 2 === 0) continue;
      const sx = Math.max(-1, Math.min(1, Math.round(VX[i] / 100))) + 1, sy = Math.round((VY[i] + 540) / 180), novo = (fl >> 2) - 1, ar = fl & 2 ? 1 : 0;
      const kd = ((((Math.round(X[i] / 8) * 64 + Math.round((Y[i] + 40) / 8)) * 3 + sx) * 8 + sy) * 3 + novo) * 2 + ar; if (de.has(kd)) continue; de.add(kd);
      const cx = X[i], cy = Math.max(24, Math.min(244, Y[i] - 16)); if (Y[i] - 13.5 - cy > M.RAIO) continue; const cr = corDe(i);
      if (o.so === "chao" && !(fl & 1) || o.so === "ar" && (fl & 1)) continue;
      for (let j = 0; j < alvos.length; j++) {
        const kc = (((j * 3 + sx) * 8 + sy) * 3 + novo) * 2 + ar; if (chegou.has(kc)) continue;
        const ax = alvos[j][0], ay = alvos[j][1], d2 = (ax - cx) * (ax - cx) + (ay - Y[i] + 16) * (ay - Y[i] + 16);
        if (d2 > M.ALCANCE * M.ALCANCE || d2 < 1600 || !M.linhaLivre(cx, cy, ax, ay, cr)) continue;
        m.x = cx; m.y = Y[i]; m.vx = VX[i]; m.vy = VY[i]; m.face = VX[i] < 0 ? -1 : 1; M.sai(m, ax, ay, sol, false, true); consertaSaida(m, sol);
        if (!M.cabe(m, sol) || perigo(m, s)) continue; chegou.add(kc);
        const z = poe(m.x, m.y, m.vx, m.vy, 0, M.PCD, (fl & 2) + novo * 4, i, 100 + j, TE[i] + 1); if (z >= 0) anota(m.x, m.y, 0, z);
      }
    }
    if (n === ate) break; ini = ate;
  }
  return resumo();
  function resumo() {
    const portais = [], acoes = []; for (let j = fim; j >= 0 && PAI[j] >= 0; j = PAI[j]) { const p = PAI[j]; acoes.unshift(AC[j] >= 100 ? ["par", X[p], Math.max(24, Math.min(244, Y[p] - 16)), alvos[AC[j] - 100][0], alvos[AC[j] - 100][1], X[j], Y[j]] : [AC[j] % 3 === 0 ? 1 : AC[j] % 3 === 1 ? 0 : -1, AC[j] > 2 ? 1 : 0, X[j], Y[j]]); }
    let i = fim; while (i >= 0) { if (AC[i] >= 100) { const p = PAI[i]; portais.unshift([Math.round(X[p]), Math.round(Y[p] - 16), ...alvos[AC[i] - 100]]); } i = PAI[i]; }
    return { cheio: n >= LIM, raiz: fim >= 0 ? RA[fim] : 0, celas: temPonto, saiu: fim >= 0, saida: fim, acoes, pares: camFim, tempo: fim >= 0 ? TE[fim] / 60 : null, portais, estados: n, pontos, alvos };
  }
}
module.exports = { explora, consertaSaida, perigo };
