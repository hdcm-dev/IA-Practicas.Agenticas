#!/usr/bin/env bash
# correr-ejemplo.sh: corre un ejemplo en modo headless (claude -p) y mide sus tokens.
#
# Uso: Herramientas/correr-ejemplo.sh <1|2>
#
# Variables opcionales:
#   CLAUDE_BIN   binario de Claude Code (por defecto, «claude»). Para usar el que trae
#                la extensión de VS Code: ~/.vscode-server/extensions/anthropic.claude-code-<versión>/resources/native-binary/claude
#                (en un VS Code local la carpeta es ~/.vscode/extensions/).
#   MODELO       modelo del hilo principal (por defecto, sonnet).
#   MAX_TURNOS   tope de turnos del hilo principal (por defecto, 40).
#
# Deja en Guides/Orquestacion-Agentica/Mediciones/:
#   ejemplo-<n>.tokens.md y .json   tokens por agente (medir-tokens.py)
#   ejemplo-<n>.resumen.json        el evento de inicio (herramientas, agentes, skills)
#                                   y el de resultado (turnos, duración, costo, uso)
# El flujo crudo (stream-json) queda en Mediciones/crudo/, que no se versiona.
set -euo pipefail

N=${1:?uso: correr-ejemplo.sh <1|2>}
RAIZ=$(cd "$(dirname "$0")/.." && pwd)
EJ="$RAIZ/Ejemplo-$N"
MED="$RAIZ/Guides/Orquestacion-Agentica/Mediciones"
CLAUDE_BIN=${CLAUDE_BIN:-claude}
MODELO=${MODELO:-sonnet}
MAX_TURNOS=${MAX_TURNOS:-40}

[ -d "$EJ" ] || { echo "No existe $EJ" >&2; exit 1; }
if find "$EJ/OUTPUTs" "$EJ/ARTIFACTs" -type f ! -name .gitkeep | grep -q .; then
  echo "OUTPUTs/ o ARTIFACTs/ de Ejemplo-$N tienen archivos: vacialos antes de medir." >&2
  exit 1
fi

# El pedido es el bloque ```text del prompt de ejemplo.
PROMPT=$(awk '/^```text$/{f=1;next} /^```$/{if(f){exit}} f' "$EJ/PROMPTs/Crear-Pagina-Cuento-Ilustrado.md")
SID=$(python3 -c 'import uuid; print(uuid.uuid4())')
mkdir -p "$MED/crudo"
CRUDO="$MED/crudo/ejemplo-$N.stream.jsonl"

echo "Ejemplo-$N · sesión $SID · $("$CLAUDE_BIN" --version)"
cd "$EJ"
# --setting-sources project,local: sin la configuración del usuario (hooks, plugins, variables),
#   para que las dos corridas arranquen en las mismas condiciones.
# --strict-mcp-config sin --mcp-config: sin servidores MCP.
printf '%s' "$PROMPT" | "$CLAUDE_BIN" -p \
  --session-id "$SID" \
  --model "$MODELO" \
  --max-turns "$MAX_TURNOS" \
  --permission-mode acceptEdits \
  --allowedTools "Agent,Read,Write,Edit,Glob,Skill" \
  --setting-sources project,local \
  --strict-mcp-config \
  --output-format stream-json --verbose > "$CRUDO"

TRANSCRIPTO=$(ls "$HOME"/.claude/projects/*/"$SID".jsonl | head -1)
python3 -I "$RAIZ/Herramientas/medir-tokens.py" "$TRANSCRIPTO" \
  --md "$MED/ejemplo-$N.tokens.md" --json "$MED/ejemplo-$N.tokens.json"

# Resumen sin rutas locales: del inicio, lo que se cargó; del resultado, lo que costó.
python3 -I - "$CRUDO" "$MED/ejemplo-$N.resumen.json" <<'EOF'
import json, sys
inicio, resultado = {}, {}
for l in open(sys.argv[1], encoding='utf-8'):
    try:
        d = json.loads(l)
    except ValueError:
        continue
    if d.get('type') == 'system' and d.get('subtype') == 'init':
        inicio = {k: d.get(k) for k in ('claude_code_version', 'model', 'permissionMode',
                                         'tools', 'agents', 'skills', 'slash_commands', 'mcp_servers')}
    if d.get('type') == 'result':
        resultado = {k: d.get(k) for k in ('subtype', 'is_error', 'num_turns', 'duration_ms',
                                            'duration_api_ms', 'total_cost_usd', 'usage', 'modelUsage')}
json.dump({'inicio': inicio, 'resultado': resultado}, open(sys.argv[2], 'w', encoding='utf-8'),
          ensure_ascii=False, indent=2)
print(json.dumps({k: resultado.get(k) for k in ('subtype', 'num_turns', 'duration_ms', 'total_cost_usd')}))
EOF
