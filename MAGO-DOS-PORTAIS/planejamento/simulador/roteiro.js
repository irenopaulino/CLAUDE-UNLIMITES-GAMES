// Gabarito: joga cada sala de objeto do comeco ao fim no jogo em blocos.
// vai X | caixa i x y | bicho i x y | magia i(alavanca) [azul laranja] | devolve i | dardo x y | espera s
const SALAS = require("./salas.js"), Jogo = require("./jogo.js"), { explora } = require("./busca.js"), M = require("./motor.js");
const FIM = 1e9, R = {
  "2.3": [["vai", 470], ["bicho", 1, 520, 38], ["vai", 900], ["bicho", 3, 960, 38], ["vai", FIM]],
  "2.6": [["vai", 320], ["fresta", 0, 0, 3, 462, 91], ["vai", FIM]],
  "3.1": [["vai", 380], ["caixa", 0, 500, 44], ["vai", FIM]],
  "3.1B": [["vai", 760], ["caixa", 0, 520, 190], ["vai", 480], ["caixa", 0, 408, 40], ["vai", 380], ["caixa", 0, 260, 190], ["vai", FIM]],
  "3.4B": [["vai", 440], ["caixa", 0, 0, 90, "bicho0"], ["vai", 700], ["caixa", 0, 860, 60], ["caixa", 0, 920, 190], ["vai", FIM]],
  "3.6B": [["vai", 340], ["caixa", 0, 430, 190], ["caixa", 1, 520, 190], ["vai", 740], ["caixa", 1, 760, 190], ["vai", 705], ["caixa", 1, 884, 40], ["caixa", 1, 960, 190], ["vai", 1200], ["caixa", 1, 1270, 190], ["caixa", 1, 1330, 190], ["vai", FIM]],
  "4.2B": [["vai", 380], ["fresta", 0, 60, 0, 502, 74], ["vai", 900], ["caixa", 0, 1020, 40], ["caixa", 0, 1120, 190], ["vai", FIM]],
  "4.5B": [["vai", 380], ["caixa", 0, 540, 190], ["vai", 520], ["magia", 0], ["caixa", 0, 700, 190], ["vai", 760], ["caixa", 0, 860, 190], ["vai", FIM]],
  "5.4B": [["vai", 380], ["caixa", 0, 610, 190], ["vai", 610], ["fresta", 0, 0, 3, 732, 91], ["vai", FIM]],
  "3.2": [["vai", 360], ["caixa", 0, 620, 200], ["vai", 700], ["caixa", 0, 760, 200], ["vai", FIM]],
  "3.3": [["vai", 250], ["bicho", 0, 380, 38], ["vai", 560], ["bicho", 1, 540, 38], ["vai", FIM]],
  "3.4": [["vai", 540], ["caixa", 0, 0, 90, "bicho0"], ["vai", 800], ["caixa", 0, 0, 60, "bicho1"], ["vai", FIM]],
  "3.5": [["vai", 455], ["bicho", 0, 455, 98, "alto"], ["bicho", 0, 635, 96], ["vai", FIM]],
  "3.6": [["vai", 340], ["caixa", 0, 460, 36], ["caixa", 0, 520, 190], ["vai", 790], ["caixa", 0, 870, 190], ["vai", 1070], ["caixa", 0, 1120, 190], ["vai", FIM]],
  "3.7": [["vai", 600], ["dardo", 540, 200, 850, 200], ["vai", FIM]],
  G: [["vai", 400], ["devolve", 0, 8], ["vai", FIM]],
  "4.1": [["vai", 480], ["devolve", 0, 1], ["vai", 870], ["devolve", 1, 1], ["vai", FIM]],
  "4.2": [["vai", 500], ["fresta", 0, 80, 0, 622, 74], ["vai", 1120], ["fresta", 1, -80, 0, 1038, 146], ["vai", FIM]],
  "4.3": [["vai", 480], ["devolve", 1, 1], ["vai", 560], ["dardo", 640, 90, 430, 218], ["vai", FIM]],
  "4.5": [["vai", 460], ["magia", 0], ["vai", FIM]],
  "4.6": [["vai", 300], ["devolve", 0, 1], ["vai", 760], ["magia", 0], ["vai", FIM]],
  "5.3": [["vai", 200], ["bicho", 0, 300, 38], ["vai", 750], ["bicho", 1, 760, 38], ["vai", FIM]],
  "5.4": [["vai", 380], ["caixa", 0, 600, 190], ["vai", 600], ["caixa", 1, 850, 190], ["vai", 850], ["vai", FIM]],
  "5.6": [["vai", 340], ["caixa", 0, 460, 36], ["caixa", 0, 520, 190], ["vai", 1000], ["bicho", 0, 1000, 38], ["magia", 0], ["vai", FIM]],
  // O chefe (sala O) tem luta propria no jogo de verdade: luta_chefe.gd.
  "3.5B": [["vai", 200], ["caixa", 0, 295, 150], ["vai", 480], ["bicho", 0, 300, 130, "em"], ["caixa", 0, 640, 190], ["vai", 760], ["caixa", 0, 884, 110], ["vai", FIM]],
  "3.6C": [["vai", 300], ["fresta", 0, 70, 0, 432, 74], ["vai", 420], ["caixa", 0, 580, 190], ["vai", 600], ["caixa", 0, 725, 126], ["vai", 930], ["caixa", 0, 0, 90, "bicho0"], ["vai", FIM]],
  "4.3B": [["vai", 200], ["caixa", 0, 275, 150], ["vai", 470], ["bicho", 0, 230, 218, "em"], ["vai", 400], ["lacre", 0, 0, 372, 74], ["vai", 540], ["caixa", 0, 700, 190], ["vai", 900], ["caixa", 0, 1094, 110], ["vai", FIM]],
  "5.4C": [["vai", 200], ["caixa", 0, 300, 190], ["vai", 700], ["fresta", 0, 40, 0, 772, 74], ["vai", 480], ["caixa", 0, 700, 190], ["vai", 850], ["caixa", 0, 910, 190], ["vai", 940], ["caixa", 0, 1190, 190], ["vai", FIM]],
  D6: [["vai", 200], ["caixa", 0, 295, 150], ["vai", 520], ["bicho", 0, 300, 130, "em"], ["caixa", 0, 730, 190], ["vai", 760], ["caixa", 0, 0, 90, "bicho1"], ["vai", 930], ["caixa", 0, 1014, 110], ["vai", 1240], ["bicho", 2, 1010, 218, "em"], ["vai", 1140], ["lacre", 0, 2, 1055, 164], ["vai", FIM]],
  D7: [["vai", 420], ["bicho", 0, 280, 218, "em"], ["vai", 380], ["lacre", 0, 0, 150, 74], ["vai", 520], ["bicho", 0, 740, 218, "em"], ["vai", 800], ["bicho", 0, 1010, 218, "em"], ["vai", 900], ["lacre", 1, 0, 925, 74], ["vai", 1130], ["bicho", 0, 1235, 150, "em"], ["vai", FIM]],
  D3: [["vai", 455], ["bicho", 0, 455, 98, "alto"], ["bicho", 0, 635, 96], ["vai", 1010], ["caixa", 0, 1100, 38], ["caixa", 0, 1180, 190], ["vai", FIM]],
  D4: [["vai", 440], ["magia", 0], ["vai", FIM]]
};
function joga(s, passos) {
  const j = new Jogo(s, {}); j.fere = function (volta) { if (volta) { j.caiu = (j.caiu || 0) + 1; const m = j.m; m.x = j.firme.x; m.y = j.firme.y; m.vx = m.vy = 0; m.chao = true; } }; // imortal: aqui so a logica interessa
  if (s.pisca) j.acesa = () => false; const cargas = s.cargas || 1; const anda = (n, c) => { for (let f = 0; f < n && !j.saiu; f++) j.passo(Object.assign({ eixo: 0 }, f ? { magia: c && c.magia } : c)); };
  const pra = X => {
    for (let k = 0; k < 4 && !j.saiu; k++) {
      for (let q = 0; q < 200 && !j.m.chao; q++) anda(1); anda(3);
      const r = explora(Object.assign({}, s, { plat: (s.plat || []).concat((s.alavanca || []).filter((a, i) => j.alav[i] > 0 && a[3]).map(a => a[3])) }), { grades: j.abertas, caixas: j.caixas.filter(c => c.boia).map(c => [c.x, c.y]) }, { cargas, ini: [j.m.x, j.m.y], alvo: X === FIM ? null : m => m.chao && Math.abs(m.x - X) < 12 && m.y > 225 });
      if (!r.saiu) return `nao chega em ${X === FIM ? "saida" : X} (de ${Math.round(j.m.x)},${Math.round(j.m.y)} grades ${j.abertas})`;
      for (const a of r.acoes) { if (a[0] === "par") { j.m.cargas = Math.max(0, (j.m.chao ? cargas : j.m.cargas) - 1); j.P = { b: [a[1], a[2]], o: [a[3], a[4]], v: 0.8 }; j.m.dentro = false; j.m.pcd = 0; j.cruza(j.m); j.P = null; } else for (let f = 0; f < 4 && !j.saiu; f++) j.passo({ eixo: a[0], pulo: a[1] && f === 0 }); if (j.saiu) return ""; }
      if (X !== FIM && Math.abs(j.m.x - X) < 30) { anda(2); return ""; }
    }
    return j.saiu ? "" : `perdeu o caminho para ${X === FIM ? "saida" : X} em ${Math.round(j.m.x)},${Math.round(j.m.y)} tranca ${j.tranca()} grades ${j.abertas}`;
  };
  for (const p of passos) {
    let e = "";
    if (p[0] === "vai") e = pra(p[1]);
    else if (p[0] === "caixa" || p[0] === "bicho") {
      for (let k = 0; k < 6; k++) {
        const o = p[0] === "caixa" ? j.caixas[p[1]] : j.quem[p[1]], alto = p[4] === "alto", alvo = p[4] && !alto && p[4] !== "em" ? j.quem[+p[4].slice(5)] : null; let lx = p[2], ly = p[3]; if (alvo) lx = alvo.x;
        anda(1, { par: [[o.x, o.y - o.a / 2], [lx, ly]] }); anda(110);
        if (alvo ? !alvo.vivo : p[0] === "caixa" ? Math.abs(o.x - p[2]) < (p[4] ? 60 : 19) : !o.vivo || alto && o.y < 130 || o.esc === "peso" && Math.abs(o.x - (p[4] === "em" ? p[2] : 635)) < (p[4] === "em" ? 40 : 56)) { e = ""; break; } e = `${p[0]} ${p[1]} parou em ${Math.round(o.x)},${Math.round(o.y)}`;
      }
    } else if (p[0] === "magia") { if (p[1] < 0) for (let k = 0; k < 40 && j.quem.some(q => q.vivo && q.tipo === "olhinho"); k++) anda(30, { magia: true }); else { anda(90, { magia: true }); if (!(j.alav[p[1]] > 0)) e = "alavanca nao virou"; } }
    else if (p[0] === "fresta") { anda(1, { par: [[j.m.x + p[2], j.m.y - 17 + p[3]], [p[4], p[5]]] }); anda(40, { magia: true, mira: j.P ? j.P.b : null }); if (!(j.alav[p[1]] > 0)) e = "magia nao passou na fresta"; }
    else if (p[0] === "dardo") { e = "dardo nao serviu"; const antes = j.alav.join() + j.quem.map(q => q.vivo); for (let f = 0; f < 900; f++) { const d = j.tiros.find(t => t.dardo && !t.virou && Math.abs(t.x - p[1]) < 70 && (t.x - p[1]) * t.vx < 0); anda(1, d && !j.P ? { par: [[p[1], p[2]], [p[3], p[4]]] } : {}); if (j.alav.join() + j.quem.map(q => q.vivo) !== antes && (j.alav[0] > 0 || !j.quem.every(q => q.vivo))) { e = ""; break; } } }
    else if (p[0] === "lacre") { e = "tiro nao pegou no lacre"; const w = j.quem[p[2]]; // pega o tiro do inimigo e solta perto do lacre
      for (let f = 0; f < 60 * 40; f++) { const t = j.tiros.find(t => !t.dardo && !t.meu && !t.virou && Math.hypot(t.x - j.m.x, t.y - j.m.y + 15) < 80 && Math.sign(t.vx) === Math.sign(j.m.x - w.x)); anda(1, t && !j.P ? { par: [[t.x + Math.sign(t.vx) * 24, t.y + t.vy / Math.abs(t.vx) * 24], [p[3], p[4]]] } : {}); if (j.alav[p[1]] > 0) { e = ""; break; } } anda(30); }
    else if (p[0] === "devolve") { const b = j.quem[p[1]]; for (let f = 0; f < 60 * 90 && b.vivo; f++) { const t = j.tiros.find(t => !t.dardo && !t.meu && !t.virou && Math.hypot(t.x - j.m.x, t.y - j.m.y + 15) < 75); let c = {}; if (t && !j.P) { const v = Math.hypot(t.vx, t.vy), ux = t.vx / v, uy = t.vy / v; c.par = [[t.x + ux * 22, t.y + uy * 22], [b.x - ux * (b.l / 2 + 40), Math.min(214, b.y - b.a / 2 - uy * (b.l / 2 + 40))]]; if (Math.hypot(c.par[0][0] - j.m.x, c.par[0][1] - j.m.y + 13) < 36) c.par[0] = [t.x, t.y]; } if (b.tipo === "OLHO-POLVO" && j.quem.some(q => q.vivo && q.tipo === "olhinho")) c.magia = true; j.passo(Object.assign({ eixo: 0 }, c)); } if (b.vivo) e = `${b.tipo} vivo com ${b.hp}`; }
    if (e) return `${p.join(" ").replace("1000000000", "saida")}: ${e}`; if (j.saiu) return `ok ${j.t.toFixed(0)}s` + (j.caiu ? ` (caiu ${j.caiu})` : "");
  }
  return j.saiu ? "ok" : "nao saiu";
}
module.exports = { joga, R };
if (require.main === module) { let ruim = 0; for (const s of SALAS) { if (process.argv.length > 2 && !process.argv.includes(s.cod)) continue; const p = R[s.cod] || [["vai", FIM]], r = joga(s, p); if (!r.startsWith("ok")) ruim++; console.log(s.cod.padEnd(4), r); } process.exitCode = ruim ? 1 : 0; }
