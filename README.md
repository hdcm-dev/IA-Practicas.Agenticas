# IA-Practicas.Agenticas

> **De qué se trata:** prácticas de orquestación de agentes con Claude Code, la extensión de VS Code y el CLI. Seis agentes producen una página web ilustrada con un cuento infantil, en dos modos de orquestación. Cada modo se corrió y se midió agente por agente.
>
> **Documentación:** [IA-Practicas.Agenticas.Documentacion](https://github.com/hdcm-dev/IA-Practicas.Agenticas.Documentacion).

## Índice

1. [Contenido](#1-contenido)
2. [Los dos modos](#2-los-dos-modos)
3. [Cómo correr un ejemplo](#3-cómo-correr-un-ejemplo)
4. [Resultado de la medición](#4-resultado-de-la-medición)
5. [Entrega](#5-entrega)

## 1. Contenido

| Carpeta | Qué tiene |
|---|---|
| [Ejemplo-1/](Ejemplo-1/) | Modo 1, jerárquico: agentes, skills, `CLAUDE.md`, el prompt de ejemplo y sus salidas |
| [Ejemplo-2/](Ejemplo-2/) | Modo 2, plano: la misma estructura |
| [Guides/Orquestacion-Agentica/](Guides/Orquestacion-Agentica/Orquestacion-Agentica-Guide.md) | La guía: conceptos, tipos y límites de los agentes, plantillas, medición y análisis |
| [Guides/Orquestacion-Agentica/Mediciones/](Guides/Orquestacion-Agentica/Mediciones/) | Tokens por agente y el resumen de cada corrida |
| [Herramientas/](Herramientas/README.md) | El script que corre un ejemplo y el que mide los tokens |

En cada ejemplo, `OUTPUTs/` guarda las salidas parciales e intermedias y `ARTIFACTs/index.html` es la página terminada.

## 2. Los dos modos

| | Modo 1, jerárquico | Modo 2, plano |
|---|---|---|
| A quién lanza el hilo principal | A AG-A y a AG-B | A los seis agentes |
| Cómo orquestan AG-A y AG-B | Lanzan a sus subordinados: AG-A a AG-C y AG-D; AG-B a AG-E y AG-F | Por escrito: hacen el encargo y la aceptación, sin lanzar a nadie |
| Profundidad máxima | 2 | 1 |

## 3. Cómo correr un ejemplo

- **En el panel de chat de VS Code:** abrí `Ejemplo-1/` o `Ejemplo-2/` como carpeta y escribí el prompt de `PROMPTs/Crear-Pagina-Cuento-Ilustrado.md`.
- **Para medirlo, en la terminal:** `Herramientas/correr-ejemplo.sh 1` o `Herramientas/correr-ejemplo.sh 2`. Antes hay que vaciar `OUTPUTs/` y `ARTIFACTs/`.

## 4. Resultado de la medición

Una corrida por modo, con Sonnet y el binario 2.1.332 de la extensión:

| | Modo 1 | Modo 2 |
|---|---|---|
| Tokens procesados | 406.748 | 622.217 |
| Costo informado por Claude Code | US$ 0,46 | US$ 0,59 |
| Duración | 136 s | 193 s |
| Veredictos | APROBADO | APROBADO |

El análisis y sus límites están en las secciones 8 y 9 de la [guía](Guides/Orquestacion-Agentica/Orquestacion-Agentica-Guide.md).

## 5. Entrega

Los pull request se fusionan con la guarda descrita en [ENTREGA.md](ENTREGA.md). La CI `Verificar` corre [Herramientas/verificar.sh](Herramientas/verificar.sh).
