// Tabela: largura do vao -> acerto de cada perfil. E a regua para criar salas novas.
const { mede } = require("./dificuldade.js"); const C = 232, tipo = process.argv[2] || "aberto", T = {
  aberto: w => ({ larg: 500 + w, buracos: [[250, 250 + w, "espinho"]] }),
  tunel: w => ({ larg: 500 + w, buracos: [[250, 250 + w, "espinho"]], parede: [[210, 24, w + 80, 150]] }),
  dois: w => ({ larg: 500 + w, buracos: [[250, 250 + w, "espinho"]], cargas: 2 }),
  ilha: w => ({ larg: 1100, buracos: [[250, 650, "espinho"], [650 + w, 1000, "espinho"]] }),
  fresta: w => ({ larg: 800, runa: [[400, 24, 24, 100], [400, 124 + w, 24, 108 - w]] }),
  fresta_fosso: w => ({ larg: 1000, buracos: [[300, 660, "espinho"]], runa: [[480, 24, 24, 80], [480, 104 + w, 24, 128 - w]] }),
  runa_fosso: w => ({ larg: 1000, buracos: [[300, 300 + w, "espinho"]], runa: [[300 + w / 2, 110, 24, 122]] })
}, V = { aberto: [240, 320, 360, 400, 420, 440, 460, 480, 500], tunel: [200, 260, 320, 360, 380, 400, 420, 440], dois: [440, 520, 600, 640, 680, 700, 720, 740, 760], ilha: [140, 100, 80, 60, 44, 34], fresta: [100, 70, 50, 40, 30, 24, 18], fresta_fosso: [100, 70, 50, 40, 30], runa_fosso: [280, 340, 380, 420, 460] };
for (const w of V[tipo]) { const L = mede(Object.assign({ cod: "x" }, T[tipo](w))); console.log(tipo.padEnd(12), String(w).padStart(4), L.map(l => l.p ? Object.values(l.p).map(p => String(Math.round(p * 100)).padStart(4)).join("") + `  (achou ${l.achou})` : "  nao achou").join("  |  ")); }
