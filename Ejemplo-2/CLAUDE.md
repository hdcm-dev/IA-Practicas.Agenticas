# Ejemplo-2 · Orquestación plana (Modo 2)

Proyecto de práctica: seis agentes producen una página web ilustrada con un cuento infantil. El hilo principal lanza a los seis agentes. AG-A orquesta por escrito a AG-C y AG-D, y AG-B a AG-E y AG-F: escriben el encargo y aprueban el resultado, sin lanzar a nadie.

## Carpetas
- `.claude/agents/`: los seis agentes, de AG-A a AG-F.
- `.claude/skills/`: las skills de especialidad y el procedimiento `cuento-ilustrado`.
- `PROMPTs/`: el prompt de ejemplo que invoca el procedimiento. No se modifica durante una corrida.
- `OUTPUTs/`: las salidas parciales e intermedias (encargos, borrador, revisión, página base, SVG sueltos y aceptaciones).
- `ARTIFACTs/`: la salida final, la página terminada (`ARTIFACTs/index.html`).

## Reglas
- Todo archivo se escribe con rutas relativas a esta carpeta.
- Ningún agente usa la red ni la terminal.
- Las respuestas entre agentes son cortas: el contenido viaja por archivos, no por mensajes.
