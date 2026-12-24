// Resolve a sala inteira: mago + caixas, botoes, alavancas, correntes, inimigos.
// Cada configuracao guarda o que ja mudou; a busca anda de uma para outra.
const M = require("./motor.js"), { explora } = require("./busca.js");
const R = M.ALCANCE, dist = (a, b, c, d) => Math.hypot(a - c, b - d);
const MATA_QUEDA = 143;             // queda que mata (medida no jogo)

function configInicial(s) {
  return { caixas: (s.caixa || []).map(c => [c[0], c[1] || M.CHAO]), alav: (s.alavanca || []).map(() => 0), quem: (s.quem || []).map(q => [q[1], q[2], 1]) };
}
const fixo = q => q[3] === "";     // sem escudo: morre na magia, nao prende ninguem
function abertas(s, c) {            // grades abertas por alavanca, caixa ou inimigo no botao
  const g = (s.grade || []).map(() => 0);
  (s.alavanca || []).forEach((a, i) => { if (c.alav[i] && a[2] != null && a[2] >= 0) g[a[2]] = 1; });
  for (const b of s.botao || []) {
    if (c.caixas.some(k => Math.abs(k[0] - b[0]) < (b[3] || 20) && Math.abs(k[1] - b[1]) < 8)) g[b[2]] = 1;
    if ((s.quem || []).some((q, i) => q[3] === "peso" && c.quem[i][2] && parado(s, q, c.quem[i], b) && Math.abs(c.quem[i][0] - b[0]) < (b[3] || 24) && Math.abs(c.quem[i][1] - b[1]) < 8)) g[b[2]] = 1;
  }
  return g;
}
function salaCom(s, c) {            // chandelier caido vira chao
  const plat = (s.plat || []).slice();
  (s.alavanca || []).forEach((a, i) => { if (c.alav[i] && a[3]) plat.push(a[3]); });
  return Object.assign({}, s, { plat });
}
// goblin solto no chao anda atras do mago e sai do botao; em cima de plataforma, ou cercado, ele fica
const parado = (s, q, k, b) => q[0] !== "goblin" || k[1] < M.CHAO - 2 || (b[3] || 0) > 50;
// o corpo cabe onde o portal abriu? (fresta: cabe a caixa, nao o goblin)
function coube(x, y, sol, l = 16, a = 24) { const v = { x, y: y + a / 2, l, a }; for (const r of sol) if (x - l / 2 < r.x + r.l && x + l / 2 > r.x && v.y > r.y && v.y - a < r.y + r.a) { if (v.y - r.y < 22) v.y = r.y; else if (r.y + r.a - (v.y - a) < 22) v.y = r.y + r.a + a + 0.1; } return M.cabe(v, sol); }
const naLava = (s, k) => k[1] > M.CHAO + 5;
function cai(s, sol, x, y, meia, lava) { // onde para algo solto em (x,y)
  let topo = 1e9; for (const r of sol) if (x + meia > r.x && x - meia < r.x + r.l && r.y >= y - 2) topo = Math.min(topo, r.y);
  for (const [a, b, t] of s.buracos || []) if (x - meia > a && x + meia < b && topo > M.CHAO + 14) return t === "lava" && lava ? [x, M.CHAO + 14] : null;
  return topo > 400 ? null : [x, topo];
}
function resolve(s0, opts) {
  const o = Object.assign({ cargas: 1, limite: 3000, semCaixa: false, semAlavanca: false, semInimigo: false, semTiro: false }, opts);
  const cache = new Map(), feitas = new Map(), espera = new Map(); const fila = [];
  const cela = p => Math.round(p[0] / 24) * 200 + Math.round((p[1] + 40) / 24) * 4 + (p[3] === 0 ? (p[6] >> 2 ? 1 : 0) : 3);
  const kc = c => JSON.stringify([c.caixas, c.alav, c.quem.map((q, i) => (s0.quem[i][3] === "" ? 0 : q))]);
  const mortosTodos = c => (s0.quem || []).every((q, i) => q[3] === "" || q[3] === "peso" || !c.quem[i][2]);
  function anda(c, ini) {
    const g = abertas(s0, c), boias = c.caixas.filter(k => naLava(s0, k)), k = JSON.stringify([g, c.alav, boias, ini.map(p => p.map(v => typeof v === "number" ? Math.round(v / 12) : 0))]);
    if (!cache.has(k)) {
      const s = salaCom(s0, c), cfg = { grades: g, caixas: boias };
      cache.set(k, explora(s, cfg, { cargas: o.cargas, so: o.so, tudo: true, inis: ini, portal: o.portal !== false }));
    }
    return cache.get(k);
  }
  const visitadas = [];
  // ordem da busca: primeiro as configuracoes mais perto de abrir tudo (nao muda o que e possivel, so a pressa)
  const nota = (c, passos) => { const g = abertas(s0, c); let v = passos * 120; (s0.botao || []).forEach(b => { if (!g[b[2]]) v += 200 + Math.min(1500, ...c.caixas.map(k => Math.abs(k[0] - b[0])), ...(s0.quem || []).map((q, i) => q[3] === "peso" ? Math.abs(c.quem[i][0] - b[0]) : 1500)); });
    c.alav.forEach(a => { if (!a) v += 300; }); (s0.quem || []).forEach((q, i) => { if (q[3] !== "" && q[3] !== "peso" && c.quem[i][2]) v += 300 + (q[3] === "pesado" ? Math.min(1500, ...c.caixas.map(k => Math.abs(k[0] - c.quem[i][0]))) : 0); }); return v; };
  const c0 = o.inicio ? o.inicio[0] : configInicial(s0); const ini0 = o.inicio ? o.inicio[1].map(p => p.slice()) : [[s0.ini ? s0.ini[0] : 40, s0.ini ? s0.ini[1] : M.CHAO]];
  for (const p of ini0) p[2] = []; fila.push([c0, ini0, 0]); espera.set(kc(c0), ini0); let n = 0, estouro = false;
  while (fila.length && n < o.limite) {
    let iq = 0; if (!o.coleta) for (let i = 1; i < fila.length; i++) if (fila[i][2] < fila[iq][2]) iq = i;
    const [c, ini] = fila.splice(iq, 1)[0]; n++; if (o.coleta) { visitadas.push([c, ini]); } const kk0 = kc(c); espera.delete(kk0);
    const e = anda(c, ini); if (!feitas.has(kk0)) feitas.set(kk0, []); feitas.get(kk0).push(e.celas); if (e.cheio) estouro = true; if (e.saida >= 0 && mortosTodos(c) && !o.coleta) return { ok: true, passos: ini[e.raiz][2], pares: e.pares, configs: n, portais: e.portais };
    const s = salaCom(s0, c), g = abertas(s0, c), cfg = { grades: g, caixas: c.caixas };
    const sol = M.solidos(s, cfg), solSem = M.solidos(s, { grades: g }), cor = M.cortes(s, cfg, false), todos = e.pontos, ps = todos.filter(p => p[3] || p[6] >> 2);
    const novo = (nc, pos, txt) => {
      const gn = abertas(s0, nc); pos = pos.filter(p => !(s0.grade || []).some((x, i) => !gn[i] && Math.abs(p[0] - x - 6) < 22)); // a grade nao fecha em cima do mago
      const k = kc(nc), ja = feitas.get(k) || []; let esp = espera.get(k); const um = new Set(), bons = [];
      if (txt.includes("direto") === false) pos = pos.filter(p => p[3] || p[6] >> 2);
      const ord = pos.filter(p => p[3]).concat(pos.filter(p => !p[3]));       // de pe primeiro
      for (const p of ord) { if (bons.length >= 6) break; const z = Math.round(p[0] / 120); if (um.has(z) || ja.some(v => v.has(cela(p)))) continue; um.add(z); bons.push([p[0], p[1], ini[p[2]][2].concat([txt]), p[3], p[4], p[5], txt.includes("direto") ? p[6] : Math.max(p[6] & 3, p[6] - 4)]); }
      if (!bons.length) return;
      if (esp) { for (const b of bons) if (esp.length < 12 && !esp.some(e => Math.abs(e[0] - b[0]) < 60)) esp.push(b); return; }
      espera.set(k, bons); fila.push([nc, bons, nota(nc, bons[0][2].length)]);
    };
    const alvos = e.alvos;
    const perto = (x, y) => ps.filter(p => dist(p[0], p[1] - 16, x, y) <= R);
    // caixas e inimigos pelo portal
    if (o.portal === false) { semPortais(); continue; }
    const moveis = []; if (!o.semCaixa) c.caixas.forEach((k, i) => { if (!naLava(s, k)) moveis.push(["caixa", i, k[0], k[1] - 10, 10]); });
    if (!o.semInimigo) (s0.quem || []).forEach((q, i) => { if (c.quem[i][2] && (q[3] === "queda" || q[3] === "peso")) moveis.push(["quem", i, c.quem[i][0], c.quem[i][1] - 12, 8]); });
    for (const [t, i, bx, by, meia] of moveis) {
      const pb = perto(bx, by); if (!pb.length) continue; const feitos = new Set();
      for (const [ax, ay] of alvos) {
        if (dist(ax, ay, bx, by) < 40 || !M.linhaLivre(bx, by, ax, ay, cor)) continue;
        const f = cai(s, solSem, ax, ay, meia, t === "caixa"); const kf = f ? f.map(v => Math.round(v)).join() : "x";
        const alto = f ? f[1] - ay : 999;
        const util = f && t === "caixa" && ((s0.botao || []).some(b => Math.abs(b[0] - f[0]) < 20) || (s0.quem || []).some((q, j) => c.quem[j][2] && q[3] !== "" && Math.abs(c.quem[j][0] - ax) < 18) ); const bal = f && t === "caixa" && naLava(s0, f);
        const kk = (util || s0.quem && t === "quem" && (s0.quem[i][3] !== "peso" || (s0.botao || []).some(b => f && Math.abs(b[0] - f[0]) < 24)) ? kf : bal ? "l" + Math.round(f[0] / 80) : f && Math.round(f[0] / 60) + "," + Math.round(f[1]) || "x") + (alto >= MATA_QUEDA); if (feitos.has(kk)) continue;
        const pos = pb.filter(p => dist(p[0], p[1] - 16, ax, ay) <= R); if (!pos.length) continue; feitos.add(kk);
        const nc = JSON.parse(JSON.stringify(c));
        if (t === "caixa") {
          if (!f) continue; nc.caixas[i] = f;
          (s0.quem || []).forEach((q, j) => { if (nc.quem[j][2] && (q[3] === "pesado" || q[3] === "queda") && Math.abs(nc.quem[j][0] - ax) < 18 && nc.quem[j][1] > ay && nc.quem[j][1] - 24 - ay >= 38 && nc.quem[j][1] <= f[1] + 1) nc.quem[j][2] = 0; });
          novo(nc, pos, `caixa ${i + 1} para ${Math.round(f[0])},${Math.round(f[1])}`);
        } else if (s0.quem[i][3] === "peso") { if (!f || !coube(ax, ay, solSem)) continue; nc.quem[i] = [f[0], f[1], 1]; novo(nc, pos, `${s0.quem[i][0]} para ${Math.round(f[0])},${Math.round(f[1])}`); }
        else if (!f || alto >= MATA_QUEDA) { nc.quem[i][2] = 0; novo(nc, pos, `derruba ${s0.quem[i][0]} em ${ax},${ay}`); }
      }
    }
    // alavanca: magia pelo portal, ou dardo devolvido. corrente: qualquer magia
    if (!o.semAlavanca) (s0.alavanca || []).forEach((a, i) => {
      if (c.alav[i]) return; const lx = a[0], ly = a[1]; let ok = null;
      if (a[4] !== "lacre") { const p = todos.find(p => dist(p[0], p[1] - 17, lx, ly) <= 330 && vista(p[0], p[1] - 17, lx, ly, sol)); if (p) ok = [todos.filter(p => dist(p[0], p[1] - 17, lx, ly) <= 330 && vista(p[0], p[1] - 17, lx, ly, sol)), `acerta ${a[4] === "corrente" ? "a corrente" : "a alavanca " + (i + 1)} direto`]; }
      for (const d of s0.dardo || []) { if (ok) break;
        const [dx, dy, dir] = d;
        for (let b = 40; b < 500 && !ok; b += 20) { const bx = dx + dir * b; if (M.dentro(bx, dy, sol, 1) ) break;
          for (const k of [60, 90, 130, 180, 230]) { const ox = lx - dir * k, oy = ly; if (M.dentro(ox, oy, sol, 7) || !M.linhaLivre(bx, dy, ox, oy, cor) || !vista(ox + dir * 30, oy, lx - dir * 16, ly, sol)) continue;
            const p = ps.filter(p => dist(p[0], p[1] - 16, bx, dy) <= R && dist(p[0], p[1] - 16, ox, oy) <= R); if (p.length) { ok = [p, `devolve o dardo na alavanca ${i + 1}`]; break; } } } }
      if (!ok && a[4] !== "lacre" && !o.semFresta) for (const [ax, ay] of alvos) {
        const dl = dist(ax, ay, lx, ly); if (dl > 300 || dl < 34) continue; const ux = (lx - ax) / dl, uy = (ly - ay) / dl;
        if (!vista(ax + ux * 30, ay + uy * 30, lx - ux * 16, ly - uy * 16, sol)) continue;
        for (const p of ps) { const px = p[0], py = p[1] - 17; if (dist(px, py, ax, ay) > R) continue;
          for (let q = 40; q <= 340 - dl && q <= 200; q += 40) { const bx = px + ux * q, by = py + uy * q; if (by < 24 || by > 230 || M.dentro(bx, by, sol, 7) || !vista(px, py, bx, by, sol) || !M.linhaLivre(bx, by, ax, ay, cor)) continue; ok = [[p], `magia pelo portal na ${a[4] === "corrente" ? "corrente" : "alavanca"} ${i + 1}`]; break; }
          if (ok) break; }
        if (ok) break;
      }
      // lacre: tiro de inimigo, pego no ar e solto na direcao em que ele ja vinha
      if (!ok && a[4] === "lacre" && !o.semTiro) (s0.quem || []).forEach((q, w) => {
        if (!c.quem[w][2] || q[0] !== "cultista" && q[0] !== "caveira") return; const wx = c.quem[w][0], wy = c.quem[w][1] - 14, bons = [];
        for (const p of ps) { const px = p[0], py = p[1] - 15, d = dist(px, py, wx, wy); if (d < 70 || d > 330 || !vista(wx, wy, px, py, sol)) continue; const ux = (px - wx) / d, uy = (py - wy) / d, bx = px - ux * 30, by = py - uy * 30;
          for (const k of [40, 55, 70]) { const ox = lx - ux * k, oy = ly - uy * k; if (oy < 24 || oy > 226 || M.dentro(ox, oy, sol, 7) || dist(px, py, ox, oy) > R - 5 || dist(bx, by, ox, oy) < 40 || !vista(ox, oy, lx - ux * 14, ly - uy * 14, sol) || !M.linhaLivre(bx, by, ox, oy, cor)) continue; bons.push(p); break; } }
        if (bons.length && !ok) ok = [bons, `tiro do ${q[0]} no lacre ${i + 1}`];
      });
      if (ok) { const nc = JSON.parse(JSON.stringify(c)); nc.alav[i] = 1; novo(nc, ok[0], ok[1]); }
    });
    // tiro devolvido: o dele mesmo ou o de outro atirador
    if (!o.semTiro) (s0.quem || []).forEach((q, i) => {
      if (!c.quem[i][2] || q[3] !== "tiro") return; const ex = c.quem[i][0], ey = c.quem[i][1] - 14;
      (s0.quem || []).forEach((w, j) => {
        if (!c.quem[j][2] || w[3] !== "tiro" || (o.semCruzado && i !== j)) return; const wx = c.quem[j][0], wy = c.quem[j][1] - 14, bons = [];
        for (const p of ps) { const px = p[0], py = p[1] - 15, d = dist(px, py, wx, wy); if (d < 60 || d > 340 || !vista(wx, wy, px, py, sol)) continue; const ux = (px - wx) / d, uy = (py - wy) / d;
          for (const k of [45, 60, 80, 120, 180]) { const ox = ex - ux * k, oy = ey - uy * k; if (oy < 24 || oy > 226 || M.dentro(ox, oy, sol, 7) || dist(px, py, ox, oy) > R || !vista(ox + ux * 30, oy + uy * 30, ex, ey, sol)) continue; const bx = px - ux * 30, by = py - uy * 30; if (dist(bx, by, ox, oy) >= 40 && M.linhaLivre(bx, by, ox, oy, cor)) { bons.push(p); break; } } }
        if (bons.length) { const nc = JSON.parse(JSON.stringify(c)); nc.quem[i][2] = 0; novo(nc, bons, i === j ? `devolve o tiro no ${q[0]}` : `usa o tiro do outro no ${q[0]} ${i + 1}`); }
      });
    });
    if (!o.semDardo) (s0.quem || []).forEach((q, i) => {
      if (!c.quem[i][2] || q[3] !== "tiro") return; const ex = c.quem[i][0], ey = c.quem[i][1] - 14;
      for (const [dx, dy, dir] of s0.dardo || []) for (let b = 40; b < 1000; b += 20) { const bx = dx + dir * b; if (M.dentro(bx, dy, sol, 1)) break;
        for (const k of [45, 70, 100, 150]) { const ox = ex - dir * k, oy = ey; if (M.dentro(ox, oy, sol, 7) || !M.linhaLivre(bx, dy, ox, oy, cor) || !vista(ox + dir * 30, oy, ex, ey, sol)) continue;
          const p = ps.filter(p => dist(p[0], p[1] - 16, bx, dy) <= R && dist(p[0], p[1] - 16, ox, oy) <= R);
          if (p.length) { const nc = JSON.parse(JSON.stringify(c)); nc.quem[i][2] = 0; novo(nc, p, `dardo no ${q[0]} ${i + 1}`); return; } } }
    });
    function semPortais() { (s0.alavanca || []).forEach((a, i) => { if (c.alav[i] || a[4] === "lacre") return; const p = todos.find(p => dist(p[0], p[1] - 17, a[0], a[1]) <= 330 && vista(p[0], p[1] - 17, a[0], a[1], sol)); if (p) { const nc = JSON.parse(JSON.stringify(c)); nc.alav[i] = 1; novo(nc, todos.filter(p => dist(p[0], p[1] - 17, a[0], a[1]) <= 330 && vista(p[0], p[1] - 17, a[0], a[1], sol)), "acerta a corrente direto"); } }); }
  }
  return { ok: false, visitadas, configs: n, esgotou: !fila.length && !estouro };
  function vista(ax, ay, bx, by, sol) { for (const r of sol) if (M.cruza(ax, ay, bx, by, r)) return false; return true; }
}
module.exports = { resolve, abertas, configInicial, salaCom };
