// Desenha os mapas das salas: node mapas.js (gera ../fase-1/mapa-N.png)
const S = require("./salas.js"), M = require("./motor.js"), { chromium } = require("playwright");
const LUG = { 1: "Cela", 2: "Corredor", 3: "Depósito", 4: "Guardião", 5: "Posto", 6: "Fornalha", 7: "Olho-Polvo", 8: "Desvios" };
const r = (c, x, y, l, a, e = "") => `<rect x="${x}" y="${y}" width="${l}" height="${a}" fill="${c}" ${e}/>`, t = (s, x, y, z = 11, c = "#efe6d2") => `<text x="${x}" y="${y}" font-size="${z}" fill="${c}">${s}</text>`;
const COR = { queda: "↓", tiro: "↺", pesado: "caixa", peso: "peso", "": "" };
function sala(s) {
  let o = r("#1a1326", 0, 24, s.larg, 208);
  for (const b of s.buracos || []) o += r(b[2] === "lava" ? "#ff5a2a" : b[2] === "espinho" ? "#ff3b4e" : "#07050c", b[0], 246, b[1] - b[0], 24);
  for (const q of M.solidos(s, { grades: [] })) o += q.teto ? "" : r(q.grade || q.runa || q.pisca ? "#c56bff" : q.apagada ? "#4a3a62" : "#51446e", Math.max(0, q.x), q.y, Math.min(q.x + q.l, s.larg) - Math.max(0, q.x), Math.min(q.a, 270 - q.y), q.pisca ? 'opacity=".5"' : "");
  for (const a of s.alavanca || []) { o += `<circle cx="${a[0]}" cy="${a[1]}" r="8" fill="#d9c24a"/>`; if (a[3]) o += r("none", a[3][0], a[3][1], a[3][2], 10, 'stroke="#d9c24a" stroke-dasharray="4"'); }
  for (const b of s.botao || []) o += r("#d9c24a", b[0] - (b[3] || 20), 227, 2 * (b[3] || 20), 5);
  for (const c of s.caixa || []) o += r("#a8743c", c[0] - 10, c[1] - 20, 20, 20);
  for (const f of s.fogo || []) o += r("#ff3b4e", f[0] - 11, 132, 22, 98, 'opacity=".45"');
  for (const d of s.dardo || []) o += r("#ff3b4e", d[0] - 40, d[1] - 2, 36, 4);
  for (const k of ["bau", "segredo"]) for (const b of s[k] || []) o += r("#d9a53a", b[0] - 9, b[1] - 13, 18, 13);
  for (const q of s.quem || []) o += r("#6db04a", q[1] - 8, q[2] - 24, 16, 24) + t(q[0] + (q[3] ? " " + COR[q[3]] : ""), q[1] - 18, q[2] - 30, 10);
  const i = s.ini || [40, 232]; o += r("#8f7bff", i[0] - 7, i[1] - 27, 14, 27) + r("#6fd08c", s.larg - 14, 150, 14, 82);
  return t(`${s.cod}  ${s.nome}`, 0, 0, 17) + t(s.pergunta, 0, 17, 12, "#b7a6d8") + o;
}
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  for (const l in LUG) { const v = S.filter(s => s.lugar == l), W = Math.max(...v.map(s => s.larg), 960) + 40, H = v.length * 320 + 60; await p.setViewportSize({ width: W, height: H });
    await p.setContent(`<body style="margin:0;background:#0d0a14"><svg width="${W}" height="${H}" font-family="sans-serif" font-weight="600">${t(LUG[l], 20, 34, 24)}${v.map((s, i) => `<g transform="translate(20,${80 + i * 320})">${sala(s)}</g>`).join("")}</svg>`); await p.screenshot({ path: `${__dirname}/../fase-1/mapa-${l}.png` }); }
  await b.close();
})();
