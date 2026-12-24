// Fisica do Mago dos Portais, portada de scripts/core/physics.gd,
// player_controller.gd e portal_system.gd. A mesma conta serve para o
// verificador (node) e para o teste jogavel (navegador).
// Regras novas do plano: runa acesa e grade fechada cortam a linha entre os
// portais; no ar so ha `cargas` pares, que voltam ao pisar no chao.
(function (raiz, f) { typeof module === "object" ? module.exports = f() : raiz.Motor = f(); })(this, function () {
  const DT = 1 / 60, G = 820, VMAX = 540, ANDAR = 150, PULO = 338, PULO2 = 250;
  const COIOTE = 0.17, BUFFER = 0.14, ALCANCE = 265, VIDA_PORTAL = 0.8, PCD = 0.45, RAIO = 25;
  const LARG = 15, ALT = 27, CHAO = 232, TETO = 24;

  // Solidos da sala como lista plana de {x,y,l,a}. cfg = {grades:[aberta?], caixas:[[x,y]|null]}
  function solidos(s, cfg) {
    const r = [{ x: -100, y: TETO - 84, l: s.larg + 200, a: 84, teto: 1 }];
    let x = -100;
    const b = (s.buracos || []).slice().sort((p, q) => p[0] - q[0]);
    for (const [x0, x1] of b) { r.push({ x, y: CHAO, l: x0 - x, a: 90 }); x = x1; }
    r.push({ x, y: CHAO, l: s.larg + 100 - x, a: 90 });
    for (const p of s.plat || []) r.push({ x: p[0], y: p[1], l: p[2], a: 10 });
    for (const k of ["parede", "runa", "apagada", "pisca"])
      for (const p of s[k] || []) r.push({ x: p[0], y: p[1], l: p[2], a: p[3], [k]: 1 });
    (s.grade || []).forEach((gx, i) => {
      if (!(cfg && cfg.grades && cfg.grades[i])) r.push({ x: gx, y: TETO, l: 12, a: CHAO - TETO, grade: 1 });
    });
    for (const c of (cfg && cfg.caixas) || []) if (c) r.push({ x: c[0] - 10, y: c[1] - 20, l: 20, a: 20, caixa: 1 });
    return r;
  }
  // O que corta a linha do portal.
  function cortes(s, cfg, piscaAcesa) {
    const r = (s.runa || []).map(p => ({ x: p[0], y: p[1], l: p[2], a: p[3] }));
    if (piscaAcesa) for (const p of s.pisca || []) r.push({ x: p[0], y: p[1], l: p[2], a: p[3] });
    (s.grade || []).forEach((gx, i) => {
      if (!(cfg && cfg.grades && cfg.grades[i])) r.push({ x: gx, y: TETO, l: 12, a: CHAO - TETO });
    });
    return r;
  }
  function cruza(ax, ay, bx, by, r) { // segmento x retangulo (Liang-Barsky)
    let t0 = 0, t1 = 1; const dx = bx - ax, dy = by - ay;
    for (const [p, q] of [[-dx, ax - r.x], [dx, r.x + r.l - ax], [-dy, ay - r.y], [dy, r.y + r.a - ay]]) {
      if (p === 0) { if (q < 0) return false; } else {
        const t = q / p; if (p < 0) { if (t > t1) return false; if (t > t0) t0 = t; } else { if (t < t0) return false; if (t < t1) t1 = t; }
      }
    }
    return true;
  }
  const linhaLivre = (ax, ay, bx, by, cs) => { for (const r of cs) if (cruza(ax, ay, bx, by, r)) return false; return true; };
  function dentro(px, py, sol, folga) {
    for (const r of sol) if (px >= r.x - folga && px < r.x + r.l + folga && py >= r.y - folga && py < r.y + r.a + folga) return true;
    return false;
  }
  // physics.gd _move_entity
  function move(e, sol, larg) {
    e.vy = Math.min(e.vy + G * DT, VMAX);
    const w = e.l / 2, h = e.a; let antes = e.chao, queda = e.vy;
    e.x += e.vx * DT;
    for (let i = 0; i < sol.length; i++) {
      const r = sol[i];
      if (e.x - w < r.x + r.l && e.x + w > r.x && e.y - h < r.y + r.a && e.y > r.y) {
        if (e.vx > 0) e.x = r.x - w - 0.1; else if (e.vx < 0) e.x = r.x + r.l + w + 0.1;
        e.vx = 0;
      }
    }
    e.x = Math.max(12, Math.min(larg - 20, e.x));
    e.y += e.vy * DT; e.chao = false;
    for (let i = 0; i < sol.length; i++) {
      const r = sol[i];
      if (e.x - w < r.x + r.l && e.x + w > r.x && e.y - h < r.y + r.a && e.y > r.y) {
        if (e.vy >= 0 && e.y - r.y < 22) { e.y = r.y; e.vy = 0; e.chao = true; }
        else if (e.vy < 0) { e.y = r.y + r.a + h + 0.1; e.vy = 0; }
      }
    }
    return e.chao && !antes ? queda : 0;
  }
  const mago = (x, y) => ({ x, y, vx: 0, vy: 0, l: LARG, a: ALT, chao: true, coiote: 0, buffer: 0, ar: true, cargas: 1, pcd: 0, dentro: false, face: 1, empurra: 0 });
  // player_controller.gd _update_player (sem a travessia)
  function passo(m, eixo, pulou, sol, larg, cargas) {
    if (eixo) m.face = eixo > 0 ? 1 : -1;
    m.pcd = Math.max(0, m.pcd - DT);
    m.empurra = Math.max(0, m.empurra - DT);
    if (m.empurra > 0) m.vx = perto(m.vx, 0, 900 * DT);
    else if (m.chao) m.vx = eixo * ANDAR;
    else if (eixo && Math.abs(m.vx) <= 155) m.vx = eixo * ANDAR;
    else if (eixo) m.vx = perto(m.vx, eixo * ANDAR, (Math.sign(m.vx) !== Math.sign(eixo) ? 1600 : 700) * DT);
    if (m.chao) { m.ar = true; m.coiote = COIOTE; m.cargas = cargas; } else m.coiote = Math.max(0, m.coiote - DT);
    if (pulou && m.ar && !m.chao && m.coiote <= 0) { m.ar = false; m.buffer = 0; m.vy = Math.min(m.vy, -PULO2); }
    else if (pulou) m.buffer = BUFFER; else m.buffer = Math.max(0, m.buffer - DT);
    if (m.buffer > 0 && m.coiote > 0) { m.vy = -PULO; m.chao = false; m.coiote = 0; m.buffer = 0; }
    return move(m, sol, larg);
  }
  // o corpo do mago cabe aqui? (fresta menor que ele so deixa passar magia)
  function cabe(e, sol) {
    const w = e.l / 2 - 0.5; for (const r of sol) if (e.x - w < r.x + r.l && e.x + w > r.x && e.y - e.a + 1 < r.y + r.a && e.y - 1 > r.y) return false; return true;
  }
  const perto = (v, a, p) => v < a ? Math.min(a, v + p) : Math.max(a, v - p);
  // portal_system.gd _check_portal_for: sai no outro portal com a mesma velocidade
  // mago: subir gasta a queda (portal_system.gd _climb)
  function sai(e, ox, oy, sol, projetil, mago) {
    const sobe = e.y - (e.a || 0) / 2 - oy; if (mago && e.vy > 0 && sobe > 0) e.vy = Math.sqrt(Math.max(0, e.vy * e.vy - 2 * G * sobe));
    const v = Math.hypot(e.vx, e.vy); let dx = v > 20 ? e.vx / v : (e.face || 1), dy = v > 20 ? e.vy / v : 0;
    const vel = projetil ? Math.max(150, Math.min(420, v)) : Math.min(v, 420), meio = projetil ? 0 : e.a / 2;
    let achou = null;
    for (const d of projetil ? [30, 42, 56] : [0, 10, 20, 34]) {
      for (const l of [0, -1, 1]) {
        const cx = ox + dx * d - dy * l * 18, cy = oy + dy * d + dx * l * 18 + meio;
        if (projetil || !dentro(cx, cy - meio, sol, 4)) { achou = [cx, cy]; break; }
      }
      if (achou) break;
    }
    if (!achou) achou = [ox, oy + meio];
    e.x = achou[0]; e.y = achou[1];
    if (!projetil && v <= 20) { e.vx = 0; e.vy = 0; } else { e.vx = dx * vel; e.vy = dy * vel; }
    e.pcd = PCD; e.dentro = true; if (!projetil) e.chao = false;
  }
  return { DT, G, VMAX, ANDAR, PULO, PULO2, COIOTE, BUFFER, ALCANCE, VIDA_PORTAL, PCD, RAIO, LARG, ALT, CHAO, TETO,
    solidos, cortes, cruza, linhaLivre, dentro, move, mago, passo, sai, perto, cabe };
});
