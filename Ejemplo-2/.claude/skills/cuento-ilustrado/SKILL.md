---
name: cuento-ilustrado
description: Procedimiento del Ejemplo-2 (orquestación plana) para producir una página web ilustrada con un cuento infantil. Usala cuando pidan un cuento ilustrado o la página web de un cuento.
argument-hint: "<pedido del cuento>"
---

# Cuento ilustrado · Modo 2 (plano)

El hilo principal lanza a los seis agentes; todos quedan en el mismo nivel. AG-A y AG-B orquestan por escrito: escriben el encargo para sus pares y aprueban el resultado, pero no lanzan a nadie.

```
hilo principal
├── AG-A ag-a-orquestador-cuento   (encargo del texto)
├── AG-C ag-c-redactor-cuentos
├── AG-D ag-d-revisor-ortografico
├── AG-A ag-a-orquestador-cuento   (aceptación del texto)
├── AG-B ag-b-orquestador-web      (encargo de la página)
├── AG-E ag-e-disenador-web
├── AG-F ag-f-disenador-grafico
└── AG-B ag-b-orquestador-web      (aceptación de la página)
```

Pedido: $ARGUMENTS

## Pasos
Lanzá cada agente con `Agent` y esperá su respuesta antes de lanzar el siguiente.

1. `ag-a-orquestador-cuento`: «Encargo. Pedido: <pedido literal>».
2. `ag-c-redactor-cuentos`: «Leé el encargo `OUTPUTs/A-encargo-texto.md` y escribí el cuento en `OUTPUTs/01-cuento-borrador.md`».
3. `ag-d-revisor-ortografico`: «Revisá `OUTPUTs/01-cuento-borrador.md`; dejá el texto en `OUTPUTs/02-cuento-revisado.md` y la tabla en `OUTPUTs/02-revision-cambios.md`».
4. `ag-a-orquestador-cuento`: «Aceptación». Si responde `REHACER`, relanzá una sola vez al agente que indique, con el motivo, y repetí este paso.
5. `ag-b-orquestador-web`: «Encargo».
6. `ag-e-disenador-web`: «Leé el encargo `OUTPUTs/B-encargo-web.md` y el cuento `OUTPUTs/02-cuento-revisado.md`; dejá la página en `OUTPUTs/03-pagina-base.html`».
7. `ag-f-disenador-grafico`: «Leé el encargo `OUTPUTs/B-encargo-web.md` e ilustrá `OUTPUTs/03-pagina-base.html`; los SVG van en `OUTPUTs/04-ilustraciones/` y la página final en `ARTIFACTs/index.html`».
8. `ag-b-orquestador-web`: «Aceptación». Si responde `REHACER`, relanzá una sola vez al agente que indique, con el motivo, y repetí este paso.
9. Con `Glob`, comprobá que existan `ARTIFACTs/index.html` y los archivos de `OUTPUTs/`.

## Reglas
- No leas el contenido del cuento ni de la página: AG-A y AG-B ya los aprobaron.
- No hagas vos el trabajo de ningún agente.

## Respuesta final
Los dos veredictos y la lista de archivos producidos, en cinco líneas como máximo.
