---
name: ilustracion-svg
description: Criterios para crear ilustraciones SVG en línea, accesibles y livianas, e insertarlas en una página web con la paleta de la página. Usala al ilustrar una página o mejorar su aspecto visual.
---

# Ilustraciones SVG en línea

## Dibujo
- Estilo plano con formas simples: círculos, elipses, rectángulos redondeados y trazos curvos. Sin degradados complejos ni filtros.
- Usá la paleta de la página con `var(--acento)`, `var(--acento-2)`, `var(--texto)` y `var(--fondo)`, así la ilustración también acompaña el tema oscuro.
- Cada SVG tiene un `viewBox`; nunca un ancho fijo en píxeles. Se escala con `width: 100%` desde el CSS.
- Cada SVG pesa como máximo 6 KB. Como máximo, una portada y una escena por párrafo.

## Accesibilidad
- `<svg role="img" aria-labelledby="t-<id>">`, con un `<title id="t-<id>">` que describa la escena en una oración.

## Inserción
1. Reemplazá cada comentario `<!-- ILUSTRACION: <nombre> -->` por su SVG, dentro del `<figure>` que ya existe.
2. Guardá también cada SVG suelto como `<nombre>.svg` en la carpeta de ilustraciones que te indiquen, como evidencia intermedia.
3. **Mejoras visuales permitidas:** márgenes, sombras suaves, borde de las figuras y una capitular en el primer párrafo. **El texto del cuento no se toca.**

## Entrega
La página final completa, con todas las ilustraciones en línea y sin comentarios `ILUSTRACION` pendientes.
