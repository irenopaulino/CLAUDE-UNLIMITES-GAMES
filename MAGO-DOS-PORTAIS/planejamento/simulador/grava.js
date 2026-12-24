// Grava as solucoes do roteiro quadro a quadro, para joga_godot.gd repetir no
// jogo de verdade: node grava.js SAIDA.json [salas]
const fs = require("fs"), Jogo = require("./jogo.js"), S = require("./salas.js"), M = require("./motor.js"), { joga, R } = require("./roteiro.js");
const quais = process.argv.slice(3), out = [], P = Jogo.prototype.passo, X = Jogo.prototype.cruza; let q;
const r2 = v => Math.round(v * 100) / 100;
Jogo.prototype.cruza = function (e, proj) { if (e === this.m && !this.noPasso && this.P) q.push({ forca: [...this.P.b, ...this.P.o].map(r2) }); return X.call(this, e, proj); };
Jogo.prototype.passo = function (c) {
  this.noPasso = true; P.call(this, c); this.noPasso = false;
  const f = { e: c.eixo || 0, m: [r2(this.m.x), r2(this.m.y)], c: this.m.chao ? 1 : 0 };
  if (c.pulo) f.p = 1; if (c.par) f.par = c.par.flat().map(r2); if (c.magia) f.g = c.mira ? c.mira.map(r2) : 1; q.push(f);
};
for (const s of S) { if (!R[s.cod] || quais.length && !quais.includes(s.cod)) continue; q = []; const r = joga(s, R[s.cod]); console.log(s.cod, r, q.length); out.push({ cod: s.cod, q }); }
fs.writeFileSync(process.argv[2], JSON.stringify(out));
