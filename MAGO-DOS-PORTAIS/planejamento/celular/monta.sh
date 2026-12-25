#!/bin/bash
# Gera um unico HTML com o jogo inteiro: bash planejamento/celular/monta.sh SAIDA.html
# Precisa do Godot 4.4 (variavel GODOT) com os modelos de exportacao Web.
set -e
cd "$(dirname "$0")/../.."
OUT=$(realpath "$1"); T=$(mktemp -d)
"${GODOT:-godot}" --headless --path . --export-release Web "$T/jogo.html" > "$T/log" 2>&1 || { cat "$T/log"; exit 1; }
grep -E "SCRIPT ERROR|Parse Error" "$T/log" && exit 1
python3 - "$T" planejamento/celular/pagina.html "$OUT" <<'P'
import sys, gzip, base64, json, glob, os
t, pagina, out = sys.argv[1:]
le = lambda n: open(os.path.join(t, n), "rb").read()
z = lambda n: base64.b64encode(gzip.compress(le(n), 9, mtime=0)).decode()
seguro = lambda s: s.replace("</script", "<\\/script")
som = {os.path.basename(f): open(f).read() for f in glob.glob(t + "/*.worklet.js")}
h = open(pagina, encoding="utf8").read()
for a, b in (("/*SOM*/{}", seguro(json.dumps(som))), ("/*MOTOR*/", seguro(le("jogo.js").decode())),
             ("/*WASM*/", z("jogo.wasm")), ("/*PCK*/", z("jogo.pck"))):
    assert h.count(a) == 1, a
    h = h.replace(a, b)
h = h.replace("/*LINK*/", os.environ.get("LINK", "")) # onde o jogo mora: o botao de tela cheia ensina a abrir no Chrome
h = h.replace("VERSAO", os.environ.get("VERSAO", "de teste"))
open(out, "w", encoding="utf8").write(h)
print(out, round(len(h) / 1048576, 1), "MiB")
P
rm -r "$T"
