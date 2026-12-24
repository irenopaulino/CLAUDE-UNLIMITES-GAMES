// O jogo em blocos: regras, bichos, armadilhas. Sem desenho nenhum aqui.
// Usado pela pagina jogavel e pelo medidor de dificuldade.
(function (raiz, f) { typeof module === "object" ? module.exports = f(require("./motor.js")) : raiz.Jogo = f(raiz.Motor); })(this, function (M) {
  const DT = M.DT, C = M.CHAO, dist = (a, b, c, d) => Math.hypot(a - c, b - d);
  const BICHO = {
    goblin: { l: 16, a: 24, hp: 45, v: 52 }, caveira: { l: 14, a: 26, hp: 55, v: 34 }, cultista: { l: 14, a: 26, hp: 55, v: 0 },
    "cão": { l: 26, a: 20, hp: 70, v: 95 }, aranha: { l: 18, a: 14, hp: 45, voa: 1 }, morcego: { l: 14, a: 12, hp: 30, voa: 1 },
    olhinho: { l: 12, a: 12, hp: 30, voa: 1 }, "GUARDIÃO": { l: 30, a: 48, hp: 8, v: 30, chefe: 1 }, "OLHO-POLVO": { l: 44, a: 44, hp: 18, voa: 1, chefe: 1 }
  };
  const CORACOES = 4, INV = 1.0, MORTE_QUEDA = Math.sqrt(2 * M.G * 143);
  const PONTOS_OLHO = [[700, 110], [260, 100], [480, 84], [840, 90], [140, 110]];

  class Jogo {
    constructor(s, op) { this.s = s; this.op = op || {}; this.maxCargas = s.cargas || 1; this.cache = this.op.cache || {}; this.inicio(); }
    inicio() {
      const s = this.s, i = s.ini || [40, C];
      this.t = this.op.t0 || 0; this.m = M.mago(i[0], i[1]); this.m.cargas = this.maxCargas; this.m.a = M.ALT; this.P = null; this.tiros = []; this.ev = [];
      this.cor = CORACOES; this.inv = 0; this.firme = { x: i[0], y: i[1] }; this.mortes = 0; this.golpes = 0; this.saiu = false; this.cd = 0; this.baus = {};
      this.alav = (s.alavanca || []).map(() => 0); this.abertas = (s.grade || []).map(() => !!this.op.grades); if (this.op.grades) this.alav = this.alav.map((a, k) => s.alavanca[k][3] ? Infinity : 0);
      this.caixas = (this.op.caixas || s.caixa || []).map(c => ({ x: c[0], y: c[1] || C, vx: 0, vy: 0, l: 20, a: 20, casa: [c[0], c[1] || C], pcd: 0, chao: true, boia: (c[1] || C) > C + 5 }));
      this.quem = this.op.semInimigos ? [] : (s.quem || []).map(q => this.bicho(q));
      this.lavaX = -60; this.solidos();
    }
    bicho(q) { const b = BICHO[q[0]]; return { tipo: q[0], x: q[1], y: q[2], vx: 0, vy: 0, l: b.l, a: b.a, hp: b.hp, max: b.hp, v: b.v || 0, voa: !!b.voa, chefe: !!b.chefe, esc: q[3], vivo: true, bx: q[1], by: q[2], cd: 1.2, mira: 0, face: -1, chao: !b.voa, pcd: 0, dentro: false, flash: 0, muda: 5 }; }
    solidos() {
      const k = this.abertas.map(a => a ? 1 : 0).join("") + "|" + this.alav.map(a => a > 0 ? 1 : 0).join("");
      if (this.chave === k) return; this.chave = k;
      if (!this.cache[k]) {
        const plat = (this.s.plat || []).slice(); (this.s.alavanca || []).forEach((a, i) => { if (this.alav[i] > 0 && a[3]) plat.push(a[3]); });
        const s = Object.assign({}, this.s, { plat }); this.cache[k] = { sol: M.solidos(s, { grades: this.abertas }), cor0: M.cortes(s, { grades: this.abertas }, false), cor1: M.cortes(s, { grades: this.abertas }, true) };
      }
      this.sol = this.cache[k].sol;
    }
    acesa() { return !(this.s.pisca) || this.t % 2.4 < 1.2; }
    cortes() { const c = this.cache[this.chave]; return this.acesa() ? c.cor1 : c.cor0; }
    fogoAceso(f) { return (this.t + f[3]) % (f[1] + f[2]) > f[1]; }
    vista(ax, ay, bx, by) { for (const r of this.sol) if (M.cruza(ax, ay, bx, by, r)) return false; return true; }
    // ---- portais
    ima(p) {
      if (dist(p[0], p[1], this.m.x, this.m.y - 13.5) <= 25) return p; // em cima do mago: abre onde clicou
      let b = p, bd = 30; const ve = (x, y) => { const d = dist(p[0], p[1], x, y); if (d < bd) { bd = d; b = [x, y]; } };
      for (const e of this.quem) if (e.vivo) ve(e.x, e.y - e.a / 2); for (const c of this.caixas) ve(c.x, c.y - 10);
      for (const r of this.sol) if (p[0] > r.x - 10 && p[0] < r.x + r.l + 10 && !M.dentro(p[0], r.y - 20, this.sol, 7)) ve(p[0], r.y - 20);
      return b;
    }
    ajuda(p, outro) {
      const cx = this.m.x, cy = this.m.y - 16, L = this.s.larg; let x = Math.max(16, Math.min(L - 16, p[0])), y = Math.max(24, Math.min(244, p[1]));
      const d = dist(cx, cy, x, y); if (d > M.ALCANCE) { x = cx + (x - cx) / d * M.ALCANCE; y = cy + (y - cy) / d * M.ALCANCE; }
      const ok = (a, b) => !M.dentro(a, b, this.sol, 7) && (!outro || dist(a, b, outro[0], outro[1]) >= 34);
      if (ok(x, y)) return [x, y];
      for (let r = 8; r < 89; r += 8) for (let i = 0; i < 16; i++) { const a = i * Math.PI / 8, qx = Math.max(16, Math.min(L - 16, x + Math.cos(a) * r)), qy = Math.max(24, Math.min(244, y + Math.sin(a) * r)); if (ok(qx, qy)) return [qx, qy]; }
      return [x, 24];
    }
    par(a, l) { // onde o par abriria, e se a linha esta livre
      const b = this.ajuda(this.ima(a), null); let f = this.ima(l); const d = dist(b[0], b[1], f[0], f[1]);
      if (d < 46) { const u = d < 1 ? [1, 0] : [(f[0] - b[0]) / d, (f[1] - b[1]) / d]; f = [b[0] + u[0] * 46, b[1] + u[1] * 46]; }
      const o = this.ajuda(f, b); return { b, o, livre: M.linhaLivre(b[0], b[1], o[0], o[1], this.cortes()) };
    }
    abre(a, l) {
      const m = this.m; if (!m.chao && m.cargas <= 0) { this.ev.push("semcarga"); return false; }
      const p = this.par(a, l); if (!p.livre) { this.ev.push("corta"); return false; }
      m.cargas = m.chao ? this.maxCargas - 1 : m.cargas - 1; this.P = { b: p.b, o: p.o, v: M.VIDA_PORTAL }; m.dentro = false; m.pcd = 0;
      for (const e of this.quem.concat(this.caixas)) { e.dentro = false; e.pcd = 0; } this.ev.push("portal"); return true;
    }
    cruza(e, proj) {
      const P = this.P; e.pcd = Math.max(0, (e.pcd || 0) - DT); if (!P) { e.dentro = false; return false; }
      const cy = proj ? e.y : e.y - e.a / 2, db = dist(e.x, cy, P.b[0], P.b[1]), dl = dist(e.x, cy, P.o[0], P.o[1]);
      if (e.dentro) { if (db > 38 && dl > 38) e.dentro = false; return false; }
      if (e.pcd > 0 || Math.min(db, dl) > M.RAIO) return false;
      const para = db <= M.RAIO ? P.o : P.b, v = { x: e.x, y: e.y, vx: e.vx, vy: e.vy, face: e.face, a: e.a, l: e.l };
      M.sai(v, para[0], para[1], this.sol, proj, e === this.m); if (proj && !this.vista(para[0], para[1], v.x, v.y)) { v.x = para[0]; v.y = para[1]; }
      if (!proj) {
        for (const r of this.sol) { if (!(v.x - v.l / 2 < r.x + r.l && v.x + v.l / 2 > r.x && v.y > r.y && v.y - v.a < r.y + r.a)) continue; if (v.y - r.y < 22) v.y = r.y; else if (r.y + r.a - (v.y - v.a) < 22) v.y = r.y + r.a + v.a + 0.1; }
        if (!M.cabe(v, this.sol)) { e.pcd = 0.3; this.ev.push("naocabe"); return false; }
      }
      e.x = v.x; e.y = v.y; e.vx = v.vx; e.vy = v.vy; e.pcd = M.PCD; e.dentro = true; if (!proj) e.chao = false; this.ev.push("travessia"); return true;
    }
    // ---- dano
    fere(volta) {
      if (!volta && this.inv > 0) return; const m = this.m; this.golpes++; this.cor--; this.inv = INV; this.ev.push(volta ? "queda" : "golpe");
      if (this.op.bot) { this.falhou = true; return; }
      if (this.cor <= 0) {
        this.mortes++; this.cor = CORACOES; const i = this.s.ini || [40, C]; this.firme = { x: i[0], y: i[1] }; this.tiros = []; this.ev.push("morte");
        this.quem = this.quem.map((e, k) => e.vivo ? this.bicho(this.s.quem[k]) : e); volta = true;
      }
      if (volta) { this.preso = 0.15; m.x = this.firme.x; m.y = this.firme.y; m.vx = m.vy = 0; m.chao = true; m.cargas = this.maxCargas; this.P = null; this.lavaX = Math.min(this.lavaX, m.x - 260); this.buscaCaixas(); }
      else { m.vx = -m.face * 150; m.vy = -150; m.empurra = 0.18; m.chao = false; m.coiote = 0; }
    }
    // caixa boiando que o mago nao consegue mais buscar volta ao lugar (como no Godot)
    buscaCaixas() {
      const m = this.m; let e = 0, d = this.s.larg; for (const b of this.s.buracos || []) { if (b[1] <= m.x) e = Math.max(e, b[1]); else if (b[0] >= m.x) d = Math.min(d, b[0]); }
      const pontos = m.y > C - 2 ? [e + 20, d - 20] : [m.x]; let perdidas = this.caixas.filter(k => k.boia), k;
      while ((k = perdidas.find(k => pontos.some(x => Math.abs(k.x - x) <= 250)))) { pontos.push(k.x); perdidas = perdidas.filter(o => o !== k); }
      for (const k of perdidas) { k.x = k.casa[0]; k.y = k.casa[1]; k.vx = k.vy = 0; k.boia = false; this.ev.push("caixavolta"); }
    }
    // a volta da queda fica a 40 px da beira (ilha estreita: no meio), como no Godot
    longeDaBeira(m) {
      if (m.y < C - 2) return m.x; let e = -1e9, d = 1e9;
      for (const b of this.s.buracos || []) { if (b[1] <= m.x) e = Math.max(e, b[1]); else if (b[0] >= m.x) d = Math.min(d, b[0]); }
      const x = d - e < 80 ? (e + d) / 2 : Math.max(e + 40, Math.min(d - 40, m.x)); return M.cabe({ x, y: m.y, l: m.l, a: m.a }, this.sol) ? x : m.x;
    }
    mata(e) { if (!e.vivo) return; if (e.esc === "peso") { e.x = e.bx; e.y = e.by; e.vx = e.vy = 0; return; } e.vivo = false; this.ev.push("mata"); }
    tranca() { return this.quem.some(e => e.vivo && (e.esc === "queda" || e.esc === "tiro" || e.esc === "pesado")); }
    // ---- um quadro. c = {eixo, pulo, par:[[ax,ay],[lx,ly]], magia, mira}
    passo(c) {
      const s = this.s, m = this.m; this.ev.length = 0; this.t += DT; this.inv = Math.max(0, this.inv - DT); this.cd = Math.max(0, this.cd - DT);
      if (this.preso > 0) { if (this.eixoPreso === undefined) this.eixoPreso = Math.sign(c.eixo || 0); if (c.eixo && Math.sign(c.eixo) === this.eixoPreso) { this.preso -= DT; c = Object.assign({}, c, { eixo: 0 }); } else this.preso = 0; } else this.eixoPreso = undefined;
      if (c.par) this.abre(c.par[0], c.par[1]);
      if (this.P && (this.P.v -= DT) <= 0) this.P = null;
      let sol = this.sol;
      if (this.caixas.length) { sol = sol.slice(); for (const k of this.caixas) if (m.y <= k.y - 19 && m.vy >= 0) sol.push({ x: k.x - 10, y: k.y - 20, l: 20, a: 20 }); }
      const antes = m.chao; M.passo(m, c.eixo || 0, !!c.pulo, sol, s.larg, this.P && !this.noAr ? m.cargas : this.maxCargas); this.noAr = !m.chao; if (antes && !m.chao && m.vy < -200) this.ev.push("pulo");
      this.cruza(m);
      const bur = (s.buracos || []).find(b => m.x > b[0] - 8 && m.x < b[1] + 8);
      if (m.y > C + 14 && (m.y > 340 || bur && bur[2] !== "fosso")) this.fere(true);
      if (s.persegue) { if (m.x > 150 || this.lavaX > -60) this.lavaX += s.persegue * DT; if (this.lavaX > m.x - 4) this.fere(true); }
      for (const f of s.fogo || []) if (this.fogoAceso(f) && Math.abs(m.x - f[0]) < 17 && m.y > 132) this.fere(false);
      if (m.chao && this.inv < 0.5 && !this.P && !this.caixas.some(k => Math.abs(m.y - k.y + 20) < 1 && Math.abs(m.x - k.x) < 18) && m.y <= C && !(s.buracos || []).some(b => m.y > C - 2 && m.x > b[0] - 16 && m.x < b[1] + 16) && !(s.fogo || []).some(f => Math.abs(m.x - f[0]) < 40)) { this.firme.x = this.longeDaBeira(m); this.firme.y = m.y; }
      if (!this.op.semInimigos || this.caixas.length || s.dardo) this.mundo(c);
      if (m.x > s.larg - 28) { if (this.tranca()) { if (this.t % 1 < DT) this.ev.push("trancada"); } else this.saiu = true; }
      for (const k of ["bau", "segredo"]) for (const b of s[k] || []) if (!this.baus[k + b[0]] && dist(m.x, m.y, b[0], b[1]) < 24) { this.baus[k + b[0]] = 1; this.ev.push("bau"); }
    }
    mundo(c) {
      const s = this.s, m = this.m, mx = m.x, my = m.y - 15;
      // caixas
      for (const k of this.caixas) {
        if (k.boia) { if (!this.P) continue; }
        const vy = k.vy; if (!k.boia) M.move(k, this.sol, s.larg); k.vx = k.chao ? 0 : k.vx * 0.99; if (this.cruza(k)) k.boia = false;
        const b = (s.buracos || []).find(b => k.x - 10 > b[0] && k.x + 10 < b[1]);
        if (b && b[2] === "lava" && k.y >= C + 14) { k.y = C + 14; k.vy = k.vx = 0; k.boia = true; }
        const sumiu = k.y > 330 || (s.grade || []).some((g, i) => !this.abertas[i] && (k.x - g) * (k.casa[0] - g) < 0 && (mx - g) * (k.casa[0] - g) > 0);
        if (sumiu) { k.x = k.casa[0]; k.y = k.casa[1]; k.vx = k.vy = 0; k.boia = false; this.ev.push("caixavolta"); }
        if (vy > 120) for (const e of this.quem) if (e.vivo && !e.chefe && Math.abs(e.x - k.x) < e.l / 2 + 10 && k.y > e.y - e.a && k.y - 20 < e.y) this.mata(e);
      }
      // botoes, alavancas, grades
      const abre = (s.grade || []).map(() => !!this.op.grades);
      (s.alavanca || []).forEach((a, i) => { if (this.alav[i] > 0) { this.alav[i] -= DT; if (a[2] >= 0) abre[a[2]] = true; } });
      for (const b of s.botao || []) {
        if (this.caixas.some(k => Math.abs(k.x - b[0]) < (b[3] || 20) && Math.abs(k.y - b[1]) < 8)) abre[b[2]] = true;
        if (this.quem.some(e => e.vivo && e.esc === "peso" && Math.abs(e.x - b[0]) < (b[3] || 24) && Math.abs(e.y - b[1]) < 8)) abre[b[2]] = true;
      }
      abre.forEach((a, i) => { if (a !== this.abertas[i]) { if (!a && Math.abs(mx - s.grade[i] - 6) < 22) return; this.abertas[i] = a; this.ev.push(a ? "abre" : "fecha"); } });
      this.solidos();
      // arremesso curto com o mago do outro lado da grade fechada: o peso volta ao botao (como no Godot)
      for (const w of this.caixas.concat(this.quem.filter(e => e.vivo && e.esc === "peso"))) {
        for (const b of s.botao || []) if (w.chao && Math.abs(w.x - b[0]) < (b[3] || 20) && Math.abs(w.y - b[1]) < 8) { w.pouso = [w.x, w.y, b[2]]; break; }
        if (!w.pouso || !w.chao || dist(w.x, w.y, w.pouso[0], w.pouso[1]) < 1) continue;
        const gx = s.grade[w.pouso[2]] + 6, lado = Math.sign(w.pouso[0] - gx);
        if ((w.x - gx) * lado < 0 || (mx - gx) * lado > 22) w.pouso = null; else if (!this.abertas[w.pouso[2]]) { w.x = w.pouso[0]; w.y = w.pouso[1]; w.vx = w.vy = 0; this.ev.push("caixavolta"); }
      }
      // dardos
      (s.dardo || []).forEach(d => { if (this.t % d[3] < DT) { this.tiros.push({ x: d[0] + d[2] * 10, y: d[1], vx: 240 * d[2], vy: 0, v: 5, dardo: 1 }); } });
      // magia
      if (c.magia && this.cd <= 0) {
        const px = m.x, py = m.y - 17; let al = c.mira, bd = 340;
        if (!al) {
          const ve = (x, y) => { const d = dist(px, py, x, y); if (d < bd && this.vista(px, py, x, y)) { bd = d; al = [x, y]; } };
          for (const e of this.quem) if (e.vivo && (e.esc === "" || e.esc === "corrente")) ve(e.x, e.y - e.a / 2);
          if (!al) (s.alavanca || []).forEach((a, i) => { if (!(this.alav[i] > 0) && a[4] !== "lacre") ve(a[0], a[1]); });
          if (!al && this.P) al = this.P.b; if (!al) for (const e of this.quem) if (e.vivo) ve(e.x, e.y - e.a / 2);
          if (!al) al = [px + m.face * 100, py];
          if (dist(px, py, al[0], al[1]) < 20) al = [px + m.face * 100, py]; // azul aberto no proprio mago
        }
        const d = dist(px, py, al[0], al[1]) || 1; this.cd = 0.27; this.tiros.push({ x: px, y: py, vx: (al[0] - px) / d * 360, vy: (al[1] - py) / d * 360, v: 0.95, meu: 1 }); this.ev.push("magia");
      }
      for (const e of this.quem) if (e.vivo) this.pensa(e);
      this.tiros = this.tiros.filter(t => this.voa(t));
    }
    voa(t) {
      const m = this.m, s = this.s; t.v -= DT; if (t.v <= 0) return false;
      if (t.meu && t.virou) { // ajuda de mira ao sair do portal
        let al = null, bd = 200; const ve = (x, y) => { const d = dist(t.x, t.y, x, y); if (d < bd && ((x - t.x) * t.vx + (y - t.y) * t.vy) / d / 360 > 0.7 && this.vista(t.x, t.y, x, y)) { bd = d; al = [x, y]; } };
        for (const e of this.quem) if (e.vivo && e.esc === "") ve(e.x, e.y - e.a / 2); (s.alavanca || []).forEach((a, i) => { if (!(this.alav[i] > 0) && a[4] !== "lacre") ve(a[0], a[1]); });
        if (al) { const d = dist(t.x, t.y, al[0], al[1]) || 1; t.vx = (al[0] - t.x) / d * 360; t.vy = (al[1] - t.y) / d * 360; }
      }
      t.x += t.vx * DT; t.y += t.vy * DT; if (this.cruza(t, true)) { t.virou = 1; t.v = Math.max(t.v, 0.8); }
      for (let i = 0; i < (s.alavanca || []).length; i++) { const a = s.alavanca[i]; if (!(this.alav[i] > 0) && dist(t.x, t.y, a[0], a[1]) < 15 && (a[4] === "lacre" ? !t.meu : t.meu)) { this.alav[i] = s.tempo || Infinity; this.ev.push("alavanca"); this.solidos(); return false; } }
      if (t.x < 0 || t.x > s.larg || t.y > 330 || M.dentro(t.x, t.y, this.sol, 1)) return false;
      for (const e of this.quem) {
        if (!e.vivo || e.sumido > 0 || Math.abs(t.x - e.x) > e.l / 2 + 5 || t.y < e.y - e.a - 5 || t.y > e.y + 5) continue;
        if (t.meu) { if (e.esc === "") { e.hp -= 30; e.flash = 0.15; if (e.hp <= 0) this.mata(e); this.ev.push("acerta"); } else this.ev.push("escudo"); return false; }
        if (!t.virou) continue;
        if (e.chefe) {
          if (e.tipo === "OLHO-POLVO" && this.quem.some(o => o.vivo && o.tipo === "olhinho")) { this.ev.push("escudo"); return false; }
          if (e.salvo > 0) return false; e.salvo = 0.6; e.hp -= e.tipo === "OLHO-POLVO" ? 3 : 1; e.flash = 0.3; e.muda = 0.4; this.ev.push("acerta"); if (e.hp <= 0) this.mata(e); return false;
        }
        if (e.esc === "tiro" || e.esc === "") { this.mata(e); return false; }
        this.ev.push("escudo"); return false;
      }
      if (!t.meu && Math.abs(t.x - m.x) < 8 && t.y > m.y - 27 && t.y < m.y) { this.fere(false); return false; }
      return true;
    }
    pensa(e) {
      const m = this.m, dx = m.x - e.x, d = dist(m.x, m.y - 14, e.x, e.y - e.a / 2); e.flash = Math.max(0, e.flash - DT); e.salvo = Math.max(0, (e.salvo || 0) - DT); e.sumido = Math.max(0, (e.sumido || 0) - DT); e.face = dx > 0 ? 1 : -1;
      if (e.tipo === "aranha") { e.y = e.by + Math.sin(this.t * 1.3 + e.bx) * 38; }
      else if (e.tipo === "olhinho") { e.x = e.bx + Math.cos(this.t * 1.5 + e.by) * 26; e.y = e.by + Math.sin(this.t * 1.5 + e.by) * 20; }
      else if (e.tipo === "morcego") { const ve = d < 230 && this.vista(m.x, m.y - 14, e.x, e.y - 6), ax = ve ? m.x : e.bx, ay = ve ? m.y - 14 : e.by, q = dist(ax, ay, e.x, e.y) || 1; if (q > 4) { e.x += (ax - e.x) / q * 58 * DT; e.y += (ay - e.y) / q * 58 * DT; } }
      else if (e.tipo === "OLHO-POLVO") { e.muda -= DT; if (e.muda <= 0 && e.hp <= 9 && (e.falso = !e.falso)) { e.sumido = 0.5; e.muda = 1.6; e.cd = 0.7; e.mira = 0; this.ev.push("some"); } else if (e.muda <= 0) { e.sumido = 0.5; const p = PONTOS_OLHO.filter(p => dist(p[0], p[1], m.x, m.y) > 150 && Math.abs(p[0] - e.x) > 30); const k = p[Math.floor(this.t * 7) % p.length]; e.x = k[0]; e.y = k[1] + 22; e.muda = 5; e.cd = 1.1; e.mira = 0; this.ev.push("some"); } }
      else {
        const longe = Math.abs(dx) < (e.chefe ? 900 : 240) && Math.abs(m.y - e.y) < 90, anda = e.v && longe && Math.abs(dx) > (e.esc === "tiro" ? 130 : 6);
        if (e.chao || e.pcd <= 0 && Math.abs(e.vx) < 100) e.vx = 0;
        if (anda && e.chao) { const s = Math.sign(dx), px = e.x + s * (e.l / 2 + 8); if (this.sol.some(r => px > r.x && px < r.x + r.l && Math.abs(r.y - e.y) < 6)) e.vx = s * e.v * (e.chefe && e.hp <= 2 ? 1.6 : 1); }
        const vy = e.vy; M.move(e, this.sol, this.s.larg);
        if (e.chao && vy > MORTE_QUEDA && !e.chefe && e.esc !== "pesado" && e.esc !== "peso") { this.mata(e); return; }
        if (e.y > C + 20 && (e.y > 335 || (this.s.buracos || []).some(b => b[2] !== "fosso" && e.x > b[0] && e.x < b[1]))) { this.mata(e); return; }
        if (e.esc !== "pesado" && !e.chefe) this.cruza(e);
        if (e.chefe && e.hp <= 5 && e.chao && this.t % 3 < DT) e.vy = -330;
      }
      // tiro
      const atira = e.tipo === "cultista" || e.tipo === "caveira" || e.chefe;
      if (atira) {
        const raio = e.tipo === "OLHO-POLVO", ex = e.x, ey = e.y - e.a / 2 - (raio ? 0 : 1), ve = d < (e.chefe ? 700 : 340) && this.vista(ex, ey, m.x, m.y - 15);
        if (e.mira > 0) { e.mira -= DT; if (e.mira <= 0) { const q = dist(ex, ey, m.x, m.y - 15) || 1, v = raio ? 300 : 165, a0 = Math.atan2(m.y - 15 - ey, dx); const n = e.tipo !== "GUARDIÃO" || e.hp > 5 ? [0] : e.hp > 2 ? [-0.22, 0, 0.22] : [-0.42, -0.21, 0, 0.21, 0.42]; for (const a of n) this.tiros.push({ x: ex, y: ey, vx: Math.cos(a0 + a) * v, vy: Math.sin(a0 + a) * v, v: 4, raio, pcd: 0 }); this.ev.push("tiro"); } }
        else { e.cd -= DT; if (e.cd <= 0 && ve) { e.mira = raio ? 0.6 : 0.4; e.cd = e.chefe ? (e.hp <= 2 ? 1.2 : raio ? (e.hp <= 9 ? 1.2 : 2.2) : 1.7) : 1.9; } }
      }
      if (e.esc !== "peso" && !(e.sumido > 0) && Math.abs(m.x - e.x) < e.l / 2 + 6 && m.y > e.y - e.a && m.y - 27 < e.y) this.fere(false);
    }
  }
  Jogo.BICHO = BICHO; Jogo.CORACOES = CORACOES; return Jogo;
});
