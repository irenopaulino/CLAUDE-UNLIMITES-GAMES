// Joga a solucao do verificador dentro do jogo em blocos. Se as duas contas
// discordarem, o verificador nao vale para o jogo.
const SALAS = require("./salas.js"), Jogo = require("./jogo.js"), { explora } = require("./busca.js"), M = require("./motor.js");
let ruim = 0, n = 0;
for (const s of SALAS) {
  if (s.grade || s.persegue || s.alavanca || s.caixa) continue;
  const r = explora(s, {}, { cargas: s.cargas || 1 }); if (!r.saiu) { console.log(s.cod, "sem solucao de movimento"); continue; }
  const j = new Jogo(Object.assign({}, s, { quem: [], dardo: [], fogo: [] }), {}); if (s.pisca) j.acesa = () => false; let pior = 0; n++;
  for (const a of r.acoes) {
    if (a[0] === "par") { j.m.cargas = Math.max(0, (j.m.chao ? s.cargas || 1 : j.m.cargas) - 1); j.P = { b: [a[1], a[2]], o: [a[3], a[4]], v: M.VIDA_PORTAL }; j.m.dentro = false; j.m.pcd = 0; j.cruza(j.m); j.P = null; }
    else for (let f = 0; f < 4 && !j.saiu; f++) j.passo({ eixo: a[0], pulo: a[1] && f === 0 });
    if (j.saiu) break; pior = Math.max(pior, Math.hypot(j.m.x - a[a.length - 2], j.m.y - a[a.length - 1]));
  }
  for (let f = 0; f < 4 && !j.saiu; f++) j.passo({ eixo: 0 });   // o ultimo portal ja da na porta
  if (!j.saiu || j.golpes) { ruim++; console.log(s.cod, "NAO BATE", pior.toFixed(1), "golpes", j.golpes); }
}
console.log(`${n} salas de movimento jogadas dentro do jogo em blocos, ${ruim} discordam`);
process.exitCode = ruim ? 1 : 0;
