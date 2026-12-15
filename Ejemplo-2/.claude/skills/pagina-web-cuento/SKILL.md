---
name: pagina-web-cuento
description: Plantilla y criterios para maquetar un cuento como página web de un solo archivo HTML, accesible y sin dependencias externas, con lugares marcados para las ilustraciones. Usala al diseñar la página web de un cuento.
---

# Página web de un cuento

## Reglas
- **Un solo archivo HTML5:** el CSS va en un `<style>` y no hay JavaScript. Sin CDN, sin fuentes web ni imágenes externas, para que la página abra sin conexión.
- `<html lang="es">`, `<meta charset="utf-8">` y `<meta name="viewport" content="width=device-width, initial-scale=1">`.
- **Estructura semántica:** `<header>` con el título; `<main>` con un `<section>` por párrafo; `<footer>` con la fuente del cuento.
- **Lectura cómoda:** ancho máximo de unos 65 caracteres, letra de 18 px o más, interlineado de 1,6.
- **Contraste suficiente**, y un tema oscuro con `@media (prefers-color-scheme: dark)`.
- **Colores en variables CSS** (`--fondo`, `--texto`, `--acento`, `--acento-2`), para que quien ilustre use la misma paleta.

## Lugares para las ilustraciones
Dejá un comentario en cada lugar donde va una ilustración; quien ilustra lo reemplaza:

```html
<!-- ILUSTRACION: portada -->      (dentro del header, después del título)
<!-- ILUSTRACION: escena-1 -->     (dentro de cada section, antes del párrafo)
<!-- ILUSTRACION: escena-2 -->
<!-- ILUSTRACION: escena-3 -->
```

Cada comentario va dentro de un `<figure class="ilustracion">` vacío. Así el diseño ya prevé el espacio.

## Entrega
El archivo HTML completo, con el texto del cuento copiado tal cual, sin editarlo.
