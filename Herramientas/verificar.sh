#!/usr/bin/env bash
# verificar.sh: controles de la CI «Verificar» (ver Herramientas/README.md §3).
set -uo pipefail
cd "$(dirname "$0")/.."
fallas=0
falla() { echo "FALLA: $*"; fallas=$((fallas + 1)); }

for f in $(git ls-files '*.sh'); do bash -n "$f" || falla "sintaxis de $f"; done
for f in $(git ls-files '*.py'); do python3 -m py_compile "$f" || falla "sintaxis de $f"; done

for f in $(git ls-files 'Ejemplo-*/.claude/agents/*.md' 'Ejemplo-*/.claude/skills/*/SKILL.md'); do
  [ "$(head -1 "$f")" = "---" ] || { falla "$f no empieza con ---"; continue; }
  fm=$(awk 'NR>1 && /^---$/{exit} NR>1' "$f")
  grep -q '^name: ' <<<"$fm" || falla "$f sin name"
  grep -q '^description: ' <<<"$fm" || falla "$f sin description"
done

for f in $(git ls-files 'Ejemplo-*/.claude/agents/ag-[c-f]-*.md'); do
  awk 'NR>1 && /^---$/{exit} NR>1' "$f" | grep -q '^tools:.*\bAgent\b' && falla "$f: un especialista no lleva Agent"
done

python3 -I - <<'PY' || fallas=$((fallas + 1))
import os, re, subprocess, sys
malos = []
for f in subprocess.run(['git', 'ls-files', '*.md'], capture_output=True, text=True).stdout.split():
    texto = re.sub(r'```.*?```', '', open(f, encoding='utf-8').read(), flags=re.S)
    for destino in re.findall(r'\]\(([^)\s]+)\)', texto):
        if re.match(r'^(https?:|mailto:|#)', destino):
            continue
        ruta = os.path.normpath(os.path.join(os.path.dirname(f), destino.split('#')[0]))
        if not os.path.exists(ruta):
            malos.append(f'{f} -> {destino}')
for m in malos:
    print('FALLA: enlace roto', m)
sys.exit(1 if malos else 0)
PY

if git grep -nE '(ghp_|github_pat_|gho_|sk-ant-)[A-Za-z0-9_]{10,}' -- . ':!Herramientas/verificar.sh' >/dev/null; then
  falla "posible token versionado"
fi

[ "$fallas" -eq 0 ] && echo "OK: verificación completa" || { echo "$fallas falla(s)"; exit 1; }
