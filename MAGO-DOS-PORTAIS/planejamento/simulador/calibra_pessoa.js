// Ajusta o erro do robo ao resultado de uma pessoa e testa larguras novas.
// node calibra_pessoa.js FATOR [cod:i=x0,x1 ...]   (i = numero do buraco)
const D = require("./dificuldade.js"), SALAS = require("./salas.js");
const k = +process.argv[2]; for (const c of ["pulo", "portal", "mira", "fase"]) D.PERFIL.medio[c] *= k; D.PERFIL.medio.de = 0;
let s0 = 3; const rnd = () => (s0 = (s0 * 1664525 + 1013904223) % 4294967296) / 4294967296;
const golpes = ps => { let t = 0; const N = 3000; for (let n = 0; n < N; n++) for (let i = 0, c = 4; i < ps.length;) { if (rnd() < ps[i]) i++; else { t++; if (!--c) { c = 4; i = 0; } if (t > 2e6) return Infinity; } } return t / N; };
const pede = process.argv.slice(3); const alvo = pede.length ? pede : ["2.1", "2.5", "2.6", "2.7"];
for (const a of alvo) {
  const [cod, r] = a.split(":"), s = JSON.parse(JSON.stringify(SALAS.find(s => s.cod === cod)));
  if (r) { const [i, v] = r.split("="), [x0, x1] = v.split(",").map(Number); s.buracos[i][0] = x0; s.buracos[i][1] = x1; }
  const L = D.mede(s), p = L.map(l => l.p ? l.p.medio : 0);
  console.log(`x${k}`, a, p.map(x => Math.round(x * 100)).join("/") + "%", "golpes previstos", golpes(p.map(x => Math.max(0.02, x))).toFixed(1));
}
