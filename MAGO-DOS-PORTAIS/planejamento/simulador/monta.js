// Junta tudo num arquivo so: node monta.js
const fs = require("fs"), p = f => fs.readFileSync(__dirname + "/" + f, "utf8");
const h = p("pagina.html").replace("/*MOTOR*/", () => p("motor.js")).replace("/*SALAS*/", () => p("salas.js")).replace("/*JOGO*/", () => p("jogo.js"));
fs.writeFileSync(__dirname + "/../../fase-1-blocos.html", h); console.log("fase-1-blocos.html", (h.length / 1024).toFixed(0) + " KB");
