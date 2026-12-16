# Herramientas

> **De qué se trata:** tres scripts que sirven para correr un ejemplo en modo headless, medir sus tokens agente por agente y verificar el repositorio.

## Índice

1. [correr-ejemplo.sh](#1-correr-ejemplosh)
2. [medir-tokens.py](#2-medir-tokenspy)
3. [verificar.sh](#3-verificarsh)

## 1. correr-ejemplo.sh

```bash
Herramientas/correr-ejemplo.sh <1|2>
CLAUDE_BIN=~/.vscode-server/extensions/anthropic.claude-code-<versión>/resources/native-binary/claude Herramientas/correr-ejemplo.sh 1
```

- **Qué hace:** toma el pedido del bloque `text` de `Ejemplo-N/PROMPTs/Crear-Pagina-Cuento-Ilustrado.md` y lo corre con `claude -p` desde la carpeta del ejemplo. Las opciones y su motivo están en la sección 8.1 de la guía.
- **Qué deja en `Guides/Orquestacion-Agentica/Mediciones/`:**
  - `ejemplo-N.tokens.md` y `ejemplo-N.tokens.json`: los tokens por agente;
  - `ejemplo-N.resumen.json`: lo que se cargó al inicio y el resultado (turnos, duración, costo y uso);
  - `crudo/`: el flujo `stream-json` completo, que no se versiona porque tiene rutas locales.
- **Variables:** `CLAUDE_BIN` (por defecto, `claude`), `MODELO` (por defecto, `sonnet`) y `MAX_TURNOS` (por defecto, 40).

## 2. medir-tokens.py

```bash
python3 -I Herramientas/medir-tokens.py ~/.claude/projects/<proyecto>/<sesión>.jsonl --md salida.md --json salida.json
```

- **Qué lee:** el transcripto del hilo principal y los de `<sesión>/subagents/`, con su `.meta.json`.
- **Cómo cuenta:** una vez cada par `(message.id, requestId)`.
- **Qué da, por agente:** profundidad, quién lo lanzó, solicitudes, entrada, escritura y lectura de caché, salida, tokens procesados, herramientas y lanzamientos.
- **Cómo controlar la medición:** el total tiene que coincidir con el `modelUsage` del evento de resultado.

## 3. verificar.sh

```bash
Herramientas/verificar.sh
```

Lo corre la CI `Verificar` en cada pull request. Comprueba:
- que corra dentro de un repositorio git; si no, falla en lugar de pasar en vacío;
- la sintaxis de los scripts de shell (los `*.sh` y los que empiezan con un shebang de bash o sh) y de Python, sin escribir `.pyc`;
- el encabezado de cada agente y cada skill: abre y cierra con `---` y trae `name` y `description`;
- que cada especialista (todo agente que no sea `ag-a` ni `ag-b`) declare `tools` y no tenga `Agent` ni `Task`. Sin `tools`, un subagente hereda todas las herramientas;
- que los enlaces relativos de los Markdown lleven a un archivo que existe dentro del repositorio. Lee los enlaces en línea y las definiciones de referencia, y saltea los bloques de código y el código en línea;
- que no haya secretos con forma conocida: tokens de GitHub (`ghp_`, `gho_`, `ghu_`, `ghs_`, `ghr_`, `github_pat_`), claves de Anthropic (`sk-ant-`) y claves privadas PEM.
