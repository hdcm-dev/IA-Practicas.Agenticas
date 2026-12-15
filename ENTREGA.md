# Entrega: delegación del merge en este repositorio

> **De qué se trata:** este documento deja escrito quién fusiona los pull request de este repositorio y con qué guarda. Así el agente que conduce cada unidad la cierra de punta a punta.
>
> **Qué persigue:** que el conocimiento *Conformación automática del pull request* (`IA.Knowledge.Base/Knowledges/Knowledge-Conformacion-Pull-Request-Automatico.md`, §3.1) encuentre su delegación asentada en el repositorio destino.

## Índice

1. [Delegación](#1-delegación)
2. [Parámetros de la guarda](#2-parámetros-de-la-guarda)
3. [Reservas: cuándo el merge vuelve al PO](#3-reservas-cuándo-el-merge-vuelve-al-po)
4. [Control de integración](#4-control-de-integración)
5. [Control de cambios](#5-control-de-cambios)

## 1. Delegación

### 1.1 Quién decidió

El Product Owner (PO), en dos decisiones:
- **2026-10-25**, para todo el espacio de trabajo: «siempre para conformar los pr sigue `IA/IA.Knowledge.Base/Knowledges/Knowledge-Conformacion-Pull-Request-Automatico.md`».
- **2026-12-15**, al crear este repositorio: lo pidió público en la organización hdcm-dev, junto con su par `IA-Practicas.Agenticas.Documentacion`.

### 1.2 Quién conduce

La sesión de Claude Code **IA-Practicas**. Abre cada pull request, lo fusiona después de la guarda, borra la rama y deja el clon principal al día.

## 2. Parámetros de la guarda

| Parámetro | Valor |
|---|---|
| Techo de espera de los controles | 30 minutos |
| Intervalo entre lecturas | 30 segundos |
| Estado exigido antes del merge | `clean`, releído justo antes |
| Controles | al menos una corrida de `Verificar` en éxito sobre la cabeza |
| Método | merge con commit de merge, atado al SHA de la cabeza; nunca squash |
| Después del merge | borrar sólo la rama propia y comprobar el 404; principal al día |

## 3. Reservas: cuándo el merge vuelve al PO

El merge vuelve al PO cuando hay una **reserva** (conocimiento, §3.4):
- un criterio de aceptación que no se cumple;
- una decisión que no le toca al agente;
- un efecto que no se midió.

Tocar código no es reserva.

## 4. Control de integración

El flujo [.github/workflows/verificar.yml](.github/workflows/verificar.yml) corre [Herramientas/verificar.sh](Herramientas/verificar.sh) en `ubuntu-latest`. El repositorio es público, así que usa runners de GitHub y nunca los propios.

## 5. Control de cambios

| Versión | Fecha | Cambio |
|---|---|---|
| 1.0 | 2026-12-15 | Delegación y guarda iniciales, con la CI `Verificar` |
