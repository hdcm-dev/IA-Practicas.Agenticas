---
name: cuento-ilustrado
description: Procedimiento del Ejemplo-1 (orquestación jerárquica) para producir una página web ilustrada con un cuento infantil. Usala cuando pidan un cuento ilustrado o la página web de un cuento.
argument-hint: "<pedido del cuento>"
---

# Cuento ilustrado · Modo 1 (jerárquico)

El hilo principal lanza sólo a los dos orquestadores. Cada orquestador lanza a sus dos subordinados.

```
hilo principal
├── AG-A ag-a-orquestador-cuento ──┬── AG-C ag-c-redactor-cuentos
│                                  └── AG-D ag-d-revisor-ortografico
└── AG-B ag-b-orquestador-web ─────┬── AG-E ag-e-disenador-web
                                   └── AG-F ag-f-disenador-grafico
```

Pedido: $ARGUMENTS

## Pasos
1. Lanzá a `ag-a-orquestador-cuento` con el pedido literal. Esperá su respuesta.
2. Si AG-A no respondió `APROBADO`, pará e informá el motivo.
3. Lanzá a `ag-b-orquestador-web` con el pedido literal. Esperá su respuesta.
4. Con `Glob`, comprobá que existan `ARTIFACTs/index.html` y los archivos de `OUTPUTs/`.

## Reglas
- No leas el contenido del cuento ni de la página: los orquestadores ya los aprobaron.
- No lances a AG-C, AG-D, AG-E ni AG-F directamente.

## Respuesta final
Los dos veredictos y la lista de archivos producidos, en cinco líneas como máximo.
