# Prompt de ejemplo · Ejemplo-1 (Orquestación jerárquica (Modo 1))

> **Invocación:** abrí la carpeta `Ejemplo-1/` como carpeta de trabajo de Claude Code y escribí en el chat:

```text
/cuento-ilustrado Creá una página web ilustrada en la que se cuente una versión breve (3 párrafos) de El gato con botas.
```

## Cómo correrlo

| Dónde | Cómo |
|---|---|
| Panel de chat de la extensión de VS Code | Abrí `Ejemplo-1/` con *File → Open Folder* y pegá el prompt de arriba. Claude Code carga `.claude/agents/`, `.claude/skills/` y `CLAUDE.md` de la carpeta de trabajo. |
| Terminal integrada de VS Code (modo headless, con medición) | Desde la raíz del repo: `Herramientas/correr-ejemplo.sh 1`. Ver [Herramientas/README.md](../../Herramientas/README.md). |

## Qué se espera
- **En `OUTPUTs/`:** `A-encargo-texto.md`, `01-cuento-borrador.md`, `02-cuento-revisado.md`, `02-revision-cambios.md`, `A-aceptacion-texto.md`, `B-encargo-web.md`, `03-pagina-base.html`, `04-ilustraciones/*.svg` y `B-aceptacion-web.md`.
- **En `ARTIFACTs/`:** `index.html`, la página terminada.

## Por qué el prompt es el mismo en los dos ejemplos
El texto del pedido es idéntico en `Ejemplo-1` y `Ejemplo-2`. Lo que cambia es la skill `cuento-ilustrado` de cada carpeta, que define quién lanza a quién, y la definición de AG-A y AG-B. Así la diferencia de tokens se debe al modo de orquestación y no al pedido.
