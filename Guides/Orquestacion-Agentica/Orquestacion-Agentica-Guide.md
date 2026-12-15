# Guía de orquestación agéntica en Claude Code (extensión de VS Code)

> **Resumen.** Esta guía explica cómo se organizan y se orquestan agentes en Claude Code dentro de VS Code: qué es un agente, un subagente, el hilo principal, el contexto principal y el agente principal; qué son las skills, la memoria y los demás artefactos; qué límites tiene la creación de agentes; y con qué plantillas se escriben. Después compara dos modos de orquestación con un mismo trabajo (seis agentes que producen una página web ilustrada con *El gato con botas*): el **Modo 1, jerárquico**, y el **Modo 2, plano**. Los dos se corrieron y se midieron agente por agente. La guía no depende de otros documentos: cada afirmación cita su fuente en la sección 12.

**Cómo leer las citas.**
- **[D1] a [D14]:** la documentación oficial de Claude Code, consultada el 15/12/2026. Las citas textuales van en inglés, tal como figuran.
- **[L1] a [L4]:** evidencia local del binario que trae la extensión de VS Code (versión 2.1.332).
- **[M1] y [M2]:** las mediciones de este repositorio, en [Mediciones/](Mediciones/).

## Índice

1. [Propósito y alcance](#1-propósito-y-alcance)
2. [Conceptos fundamentales](#2-conceptos-fundamentales)
   - 2.1 [Agente y definición de agente](#21-agente-y-definición-de-agente)
   - 2.2 [Hilo principal](#22-hilo-principal)
   - 2.3 [Contexto principal](#23-contexto-principal)
   - 2.4 [Agente principal](#24-agente-principal)
   - 2.5 [Subagente](#25-subagente)
   - 2.6 [Skill](#26-skill)
   - 2.7 [Memoria](#27-memoria)
   - 2.8 [Otros artefactos de Claude Code](#28-otros-artefactos-de-claude-code)
3. [Tipos de agentes](#3-tipos-de-agentes)
4. [Limitaciones de la creación de agentes y subagentes](#4-limitaciones-de-la-creación-de-agentes-y-subagentes)
5. [Cómo se organiza un proyecto en Claude Code para VS Code](#5-cómo-se-organiza-un-proyecto-en-claude-code-para-vs-code)
6. [Plantillas de redacción](#6-plantillas-de-redacción)
7. [Los dos modos de orquestación de este repositorio](#7-los-dos-modos-de-orquestación-de-este-repositorio)
8. [Medición](#8-medición)
9. [Análisis y fundamento](#9-análisis-y-fundamento)
10. [Preguntas para repasar](#10-preguntas-para-repasar)
11. [Glosario](#11-glosario)
12. [Referencias](#12-referencias)

---

## 1. Propósito y alcance

**Objetivo.** Mostrar, con evidencia verificable, cuál de dos formas de orquestar agentes en Claude Code consume menos tokens y trabaja mejor, siempre dentro de VS Code con la extensión de Claude Code.

**Alcance.**
- **Qué se usa:** los mecanismos propios de Claude Code, que son los subagentes, las skills, la memoria `CLAUDE.md` y el modo headless para medir. No se usan frameworks externos.
- **Dónde se corrió:** con el binario que la extensión de VS Code trae para su panel de chat. La documentación dice: *"The VS Code extension includes its own copy of Claude Code for the chat panel"* [D8]. En esta máquina es la versión 2.1.332 [L1].
- **Qué no cubre:** los *agent teams* se describen en la sección 3.4, pero no se midieron (ver 9.3).

> **Pregunta generadora.** ¿Qué significa «orquestar agentes» en Claude Code?
> **Preguntas de fundamento.** ¿Quién decide qué agente trabaja y cuándo? ¿Por dónde viaja el trabajo de un agente al siguiente: por mensajes o por archivos? ¿Qué parte de ese ir y venir se paga en tokens?

---

## 2. Conceptos fundamentales

### 2.1 Agente y definición de agente

**Definición.** En Claude Code, un **agente** es una instancia del modelo que trabaja con su propio *system prompt*, sus herramientas y su ventana de contexto. Una **definición de agente** es un archivo Markdown con un encabezado YAML (*frontmatter*), y su cuerpo es el *system prompt*:
- *"Configure a subagent with YAML frontmatter between `---` markers at the top of its file, and write its system prompt as Markdown after the closing `---`. Only `name` and `description` are required."* [D1]

**Dos formas de correr.** El mismo archivo puede correr de dos maneras: como **subagente** (2.5) o como **agente principal** (2.4). La documentación habla de *"both contexts where an agent file can run"* [D1].

**Ejemplo en este repo.** [Ejemplo-1/.claude/agents/ag-c-redactor-cuentos.md](../../Ejemplo-1/.claude/agents/ag-c-redactor-cuentos.md).

> **Pregunta generadora.** ¿Un agente es un programa distinto del Claude con el que hablo?
> **Preguntas de fundamento.** ¿Qué cambia entre dos agentes si el modelo es el mismo? (El *system prompt*, las herramientas, la ventana de contexto y, opcionalmente, el modelo [D1].) ¿Por qué alcanza un archivo de texto para crear uno?

### 2.2 Hilo principal

**Definición.** El **hilo principal** (*main thread* o *main conversation* en la documentación) es la conversación que abre la persona: el panel de chat de la extensión, o `claude` en una terminal. Es la raíz desde la que se lanzan los subagentes. El límite de anidamiento se cuenta desde ahí: *"up to three layers below the main conversation"* [D1].

**Qué consume.** Sus solicitudes y las de sus subagentes van a la misma cuenta: *"It also sends its own requests, which count toward the same usage limits as your main conversation"* [D1].

> **Pregunta generadora.** ¿Dónde empieza y dónde termina el hilo principal?
> **Preguntas de fundamento.** ¿Qué ve el hilo principal de lo que hizo un subagente: todo, o sólo su resultado? ¿Por qué importa esa diferencia para el costo?

### 2.3 Contexto principal

**Definición.** El **contexto principal** es la ventana de contexto del hilo principal: el *system prompt* de Claude Code, las definiciones de herramientas, la memoria (`CLAUDE.md`), las descripciones de agentes y skills, y todo el historial de la conversación. Lo que un subagente devuelve entra ahí: en los subagentes, *"results return to the caller"*, y su costo es *"Lower: results summarized back to main context"* [D4].

**Cómo crece y cómo se paga.** El contexto principal crece con cada turno, y el costo crece con él: *"Token costs scale with context size: the more context Claude processes, the more tokens you use"* [D5]. La caché de *prompts* abarata el contenido que se repite: *"prompt caching, which reduces costs for repeated content like system prompts"* [D5].

**Cómo se mira.** `/context` muestra su ocupación: *"Visualize current context usage as a colored grid"* [D10].

> **Pregunta generadora.** ¿Por qué un mismo pedido puede costar más si la conversación ya es larga?
> **Preguntas de fundamento.** ¿Qué parte del contexto se vuelve a procesar en cada turno? ¿Qué cambia la caché de *prompts*: la cantidad de tokens procesados o lo que cuestan?

### 2.4 Agente principal

**Definición.** Un **agente principal** es una definición de agente que corre *como* hilo principal, en lugar del Claude Code por defecto. Se elige de dos maneras:
- **Por línea de comandos:** `claude --agent <nombre>`. La ayuda del binario dice: *"Agent for the current session. Overrides the 'agent' setting."* [L1]
- **Por configuración:** el *setting* `agent`. El esquema de la extensión lo define así: *"Name of an agent (built-in or custom) to use for the main thread. Applies the agent's system prompt, tool restrictions, and model."* [L2] La documentación de subagentes lo confirma: *"To make a subagent the default for sessions in a project, set `agent` in `.claude/settings.json`"* [D1].

**Qué puede hacer que un subagente no.** Sólo un agente principal puede limitar *qué* tipos de subagente lanza: *"When an agent runs as the main thread with `claude --agent`, it can spawn subagents using the Agent tool. To restrict which subagent types it can spawn, use `Agent(agent_type)` syntax in the `tools` field."* [D1]

**En VS Code.** Las páginas de la extensión no mencionan cómo elegir un agente principal desde el panel [D8][D9]. La vía documentada es la terminal integrada (`claude --agent`) o el *setting* `agent`. Para correr el CLI en la terminal hay que instalarlo aparte: *"The VS Code extension's copy of Claude Code is for the chat panel and doesn't add the `claude` command to your terminal."* [D9]

> **Pregunta generadora.** ¿Puedo hacer que mi conversación *sea* un agente orquestador, en vez de pedirle a Claude que lance uno?
> **Preguntas de fundamento.** ¿Qué gana un orquestador que corre como hilo principal frente a uno que corre como subagente? (La lista de tipos permitidos en `Agent(...)` [D1].) ¿Qué pierde? (Por ejemplo, `omitClaudeMd` se ignora: *"Ignored when the agent runs as the main session agent via `--agent` or the `agent` setting"* [D1].)

### 2.5 Subagente

**Definición.** *"Subagents are specialized AI assistants that handle specific types of tasks."* *"Each subagent runs in its own context window with a custom system prompt, specific tool access, and your permission rules."* [D1]

**Qué recibe al arrancar.** Un subagente que no es un *fork* recibe:
- su propio *system prompt*: *"the agent's own prompt plus environment details that Claude Code appends, not the Claude Code system prompt"*;
- el mensaje de delegación;
- los `CLAUDE.md`;
- el estado de git;
- las skills precargadas en su campo `skills`.

**Qué no recibe.** *"It doesn't see your conversation history, the skills you've already invoked, or the files Claude has already read."* [D1]

**Cada lanzamiento es nuevo.** *"Each subagent invocation creates a new instance rather than continuing an earlier one."* Para continuar uno ya lanzado, hay que pedir que se reanude [D1].

**Cómo se invoca.**
- **Por delegación automática:** *"Claude automatically delegates tasks based on the task description in your request, the `description` field in subagent configurations, and current context."* [D1]
- **Por nombre**, en el pedido.
- **Con `@agent-<nombre>`** [D1].

**Dónde queda su rastro.** Cada uno deja su transcripto: *"Each transcript is stored as `agent-{agentId}.jsonl`"*, en `~/.claude/projects/{project}/{sessionId}/subagents/` [D1]. Junto a cada transcripto, el binario 2.1.332 deja un `.meta.json` con el tipo de agente (`agentType`) y la profundidad (`spawnDepth`) [L4]. Las mediciones de la sección 8 salen de esos archivos.

**Cuándo conviene y cuándo no** [D1]:

| Conviene el hilo principal cuando… | Conviene un subagente cuando… |
|---|---|
| *"The task needs frequent back-and-forth or iterative refinement"* | *"The task produces verbose output you don't need in your main context"* |
| *"Multiple phases share significant context"* | *"You want to enforce specific tool restrictions or permissions"* |
| *"Latency matters. A subagent that isn't a fork starts fresh and may need time to gather context"* | *"The work is self-contained and can return a summary"* |

> **Pregunta generadora.** ¿Por qué delegar en un subagente puede ahorrar tokens y, a la vez, gastar más?
> **Preguntas de fundamento.** ¿Qué se ahorra el contexto principal cuando el subagente devuelve sólo un resumen? ¿Qué se paga de nuevo cada vez que un subagente arranca de cero (su *system prompt*, sus skills y `CLAUDE.md`)?

### 2.6 Skill

**Definición.** *"Skills extend what Claude can do. Create a `SKILL.md` file with instructions, and Claude adds it to its toolkit."* [D2] Los comandos personalizados se unificaron con ellas: *"Custom commands have been merged into skills."* [D2]

**Ubicación.** `.claude/skills/<nombre>/SKILL.md` en el proyecto [D2].

**Carga progresiva.** Al principio sólo entra la descripción: *"skill descriptions are loaded into context so Claude knows what's available, but full skill content only loads when invoked"* [D2]. La descripción se recorta en el listado: *"the combined `description` and `when_to_use` text is truncated at 1,536 characters in the skill listing"* [D2].

**Tres formas de usarla.**

| Forma | Cómo | Qué carga |
|---|---|---|
| La invoca el modelo | Por la descripción | El contenido, cuando la invoca [D2] |
| La invoca la persona | `/nombre argumentos` en el chat | El contenido, con `$ARGUMENTS` reemplazado |
| La precarga un subagente | Campo `skills:` de la definición | *"The full skill content is injected, not only the description."* [D1] |

Con `context: fork`, la skill corre aislada en un subagente: *"Claude Code starts a new subagent of the type set in the `agent` field and gives it the skill content as its prompt."* [D2]

**Skill o CLAUDE.md.** La guía de costos lo dice así: *"Skills load on-demand only when invoked, so moving specialized instructions into skills keeps your base context smaller. Aim to keep CLAUDE.md under 200 lines by including only essentials."* [D5]

**Ejemplos en este repo.**
- Skills de especialidad, precargadas en cada especialista: [cuento-infantil](../../Ejemplo-1/.claude/skills/cuento-infantil/SKILL.md), [revision-ortografica](../../Ejemplo-1/.claude/skills/revision-ortografica/SKILL.md), [pagina-web-cuento](../../Ejemplo-1/.claude/skills/pagina-web-cuento/SKILL.md) e [ilustracion-svg](../../Ejemplo-1/.claude/skills/ilustracion-svg/SKILL.md).
- Skill de procedimiento del hilo principal: `cuento-ilustrado`, una por modo ([Modo 1](../../Ejemplo-1/.claude/skills/cuento-ilustrado/SKILL.md), [Modo 2](../../Ejemplo-2/.claude/skills/cuento-ilustrado/SKILL.md)).

> **Pregunta generadora.** ¿Cuándo un conocimiento va en una skill y cuándo en el *system prompt* de un agente?
> **Preguntas de fundamento.** ¿Qué se carga siempre y qué sólo al usarlo [D2]? ¿Qué pasa con el costo si un subagente precarga una skill que no necesita?

### 2.7 Memoria

| Artefacto | Qué es | Cuándo se carga |
|---|---|---|
| `CLAUDE.md` del proyecto (`./CLAUDE.md` o `./.claude/CLAUDE.md`) | Instrucciones persistentes del proyecto [D3] | *"CLAUDE.md and CLAUDE.local.md files in the directory hierarchy above the working directory are loaded at launch. Files in subdirectories load on demand."* [D3] |
| `~/.claude/CLAUDE.md` | Instrucciones del usuario para todos sus proyectos [D3] | Al iniciar [D3] |
| `.claude/rules/*.md` | Reglas en archivos sueltos, opcionalmente acotadas con `paths` [D3] | Según su alcance [D3] |
| Imports `@ruta` | *"CLAUDE.md files can import additional files using `@path/to/import` syntax."* [D3] | Con el archivo que los importa |
| Memoria automática | *"Auto memory is on by default in local sessions."* Vive en `~/.claude/projects/<project>/memory/` [D3] | *"up to the first 200 lines or 25KB of `MEMORY.md`"* [D3] |
| Memoria de un agente (`memory:` en la definición) | Directorio persistente por agente: `user` → `~/.claude/agent-memory/<agente>/`, `project` → `.claude/agent-memory/<agente>/`, `local` → `.claude/agent-memory-local/<agente>/` [D1] | Cuando corre ese agente |

**Los subagentes también la reciben.** Un subagente recibe *"every level of the CLAUDE.md hierarchy the main conversation loads"*, salvo Explore, Plan y web-fetch, y salvo los que declaran `omitClaudeMd: true` [D1]. Por eso cada línea de `CLAUDE.md` se paga una vez por cada agente que arranca.

> **Pregunta generadora.** ¿Qué tiene que saber *siempre* un agente de este proyecto, y qué sólo a veces?
> **Preguntas de fundamento.** ¿Cuántas veces se carga `CLAUDE.md` en una orquestación de seis agentes? ¿Qué cambia si un especialista declara `omitClaudeMd: true`?

### 2.8 Otros artefactos de Claude Code

| Artefacto | Definición, según la documentación | Dónde vive |
|---|---|---|
| **Hooks** | *"Hooks are user-defined shell commands. Claude Code runs them at specific points in its lifecycle"* [D11] | `hooks` en `settings.json` o en la definición de un agente [D1] |
| **Plugins** | *"A Claude Code plugin is a directory of skills, agents, hooks, MCP servers, or other components that Claude Code installs and loads as one unit."* [D12] | Un directorio instalable |
| **Servidores MCP** | *"MCP servers give Claude Code access to your tools, databases, and APIs."* [D13] | Configuración MCP, o `mcpServers` de un agente [D1] |
| **Output styles** | *"An output style is a set of instructions that sets Claude's role, tone, and response format for every response in a session."* [D14] Un subagente no lo hereda, salvo un *fork* [D1] | Configuración |
| **Comandos** | *"Commands control Claude Code from inside a session."* [D10] Por ejemplo `/usage` (alias `/cost`) y `/context` [D10] | Incorporados, o skills invocables con `/` |
| **`settings.json`** | Configuración compartida por la extensión y el CLI: *"The VS Code extension and the CLI share your conversation history and Claude Code settings"* [D9] | `~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json` |

> **Pregunta generadora.** ¿Qué artefacto elijo para que algo pase *siempre*, sin depender de que el modelo lo recuerde?
> **Preguntas de fundamento.** ¿Por qué un hook es determinista y una instrucción en `CLAUDE.md` no? ¿Qué artefactos agregan tokens al contexto y cuáles corren fuera de él?

---

## 3. Tipos de agentes

### 3.1 Incorporados

| Agente | Para qué, según la documentación | Modelo [D1] |
|---|---|---|
| Explore | *"A fast agent optimized for searching and analyzing codebases."* | El de la conversación |
| Plan | *"A planning agent Claude can use during plan mode to design an implementation."* | Hereda el de la conversación |
| general-purpose | *"A capable agent for complex, multi-step tasks that require both exploration and action."* | El de la conversación, por defecto |
| claude-code-guide, statusline-setup, web-fetch | Ayuda sobre Claude Code, configuración de la línea de estado y lectura web | Haiku, Sonnet y Haiku |

### 3.2 Personalizados, por alcance

Si dos agentes tienen el mismo nombre, gana el de mayor prioridad: *"When multiple subagents share the same name, Claude Code uses the one from the higher-priority location."* [D1] De mayor a menor:
1. configuración administrada (*managed settings*);
2. la opción `--agents` del CLI;
3. `.claude/agents/` del proyecto;
4. `~/.claude/agents/` del usuario;
5. `agents/` de un plugin.

### 3.3 Por forma de ejecución

| Tipo | Qué lo distingue |
|---|---|
| Subagente en primer o segundo plano | Quien lo lanza espera su resultado, o sigue trabajando mientras corre [D1] |
| Subagente anidado | Lo lanza otro subagente, hasta tres niveles por debajo del hilo principal [D1]. Por defecto usa el modelo de quien lo lanza: *"By default, a nested subagent you define runs on the model of its parent"* [D1] |
| *Fork* | *"A fork is a subagent that inherits the entire conversation so far instead of starting fresh."* [D1] |
| Agente principal | Una definición que corre como hilo principal (2.4) |

### 3.4 Agent teams (equipos)

**Qué son.** *"Agent teams let you coordinate multiple Claude Code instances working together."* [D4] Vienen apagados: *"Enable them by setting the `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` environment variable to `1`"* [D4].

| | Subagentes | Agent teams |
|---|---|---|
| Comunicación | *"Return a result to the caller"* | *"Teammates message each other directly"* |
| Coordinación | *"Main agent manages all work"* | *"Self-coordination through messages, plus a shared task list"* |
| Costo en tokens | *"Lower: results summarized back to main context"* | *"Higher: each teammate is a separate Claude instance"* |

Fuente: [D4]. La guía de costos da una cifra para un caso: *"Agent teams use approximately 7x more tokens than standard sessions when teammates run in plan mode"* [D5].

> **Pregunta generadora.** ¿Qué tipo de agente elijo para una tarea que tiene que conversar con otra?
> **Preguntas de fundamento.** ¿Por qué un equipo cuesta más que un grupo de subagentes [D4][D5]? ¿Qué ventaja da que los pares se hablen sin pasar por el hilo principal?

---

## 4. Limitaciones de la creación de agentes y subagentes

| # | Limitación | Evidencia |
|---|---|---|
| L-1 | Sólo `name` y `description` son obligatorios. Un campo mal escrito se ignora sin aviso: *"Claude Code ignores a field it doesn't recognize without reporting an error."* | [D1] |
| L-2 | El archivo se saltea si falta `name`, si falta `description`, si `name` empieza con `-`, contiene `:` o pasa de 256 caracteres, o si el YAML no se puede leer. | [D1] |
| L-3 | **Anidamiento:** *"By default, a subagent can spawn subagents of its own, up to three layers below the main conversation."* En el límite, *"Claude Code withholds the `Agent` tool from every subagent except a fork"*. Se cambia con `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`; `1` lo apaga. El binario 2.1.332 contiene esa variable. | [D1], [L3] |
| L-4 | **Lista de tipos permitidos:** `Agent(tipo, …)` vale sólo para un agente principal. En un subagente, *"any type list inside the parentheses is ignored"*. Un subagente que no debe lanzar a nadie no lleva `Agent` en `tools`. | [D1] |
| L-5 | **Concurrencia:** *"By default, at least 20 subagents can run at once in a session."* | [D1] |
| L-6 | **Descripciones:** si las descripciones de los agentes propios suman más de 15.000 tokens, Claude Code avisa al iniciar. | [D1] |
| L-7 | **Sin memoria de la conversación:** un subagente no ve el historial ni los archivos ya leídos. Lo que necesita tiene que ir en el mensaje de delegación o en archivos. | [D1] |
| L-8 | **Cada lanzamiento es una instancia nueva**, salvo que se la reanude. | [D1] |
| L-9 | **Agent teams:** experimentales; *"No nested teams: teammates cannot spawn their own teammates"*; *"One team per session"*. | [D4] |
| L-10 | **Carga de skills en subcarpetas:** *"Skills in a `.claude/skills/` directory below where you started don't load at startup."* Se cargan cuando Claude lee o edita un archivo de esa subcarpeta. Para los agentes en un `.claude/agents/` de una subcarpeta no se encontró documentación; por eso cada ejemplo se abre como carpeta de trabajo propia. | [D2] |
| L-11 | **Recarga:** Claude Code vigila `.claude/agents/` y `~/.claude/agents/`; un archivo nuevo o editado se usa *"with no restart needed"*. | [D1] |

> **Pregunta generadora.** ¿Hasta dónde puede crecer una jerarquía de agentes en Claude Code?
> **Preguntas de fundamento.** ¿Qué pasa con el trabajo de un subagente que llega al límite de profundidad [D1]? ¿Por qué la lista `Agent(tipo)` no protege a un orquestador que corre como subagente, y qué la reemplaza?

---

## 5. Cómo se organiza un proyecto en Claude Code para VS Code

### 5.1 Estructura de cada ejemplo

```
Ejemplo-N/
├── CLAUDE.md                     memoria del proyecto: carpetas y reglas comunes
├── .claude/
│   ├── agents/                   una definición por agente (AG-A … AG-F)
│   │   ├── ag-a-orquestador-cuento.md
│   │   ├── ag-b-orquestador-web.md
│   │   ├── ag-c-redactor-cuentos.md
│   │   ├── ag-d-revisor-ortografico.md
│   │   ├── ag-e-disenador-web.md
│   │   └── ag-f-disenador-grafico.md
│   └── skills/
│       ├── cuento-ilustrado/SKILL.md      procedimiento del hilo principal
│       ├── cuento-infantil/SKILL.md       especialidad de AG-C
│       ├── revision-ortografica/SKILL.md  especialidad de AG-D
│       ├── pagina-web-cuento/SKILL.md     especialidad de AG-E
│       └── ilustracion-svg/SKILL.md       especialidad de AG-F
├── PROMPTs/Crear-Pagina-Cuento-Ilustrado.md   el prompt de ejemplo
├── OUTPUTs/                      salidas parciales e intermedias
└── ARTIFACTs/                    la salida final: index.html
```

Las rutas siguen la documentación:
- **Agentes:** `.claude/agents/` [D1].
- **Skills:** `.claude/skills/<nombre>/SKILL.md` [D2].
- **Memoria:** `CLAUDE.md` en la raíz [D3].

### 5.2 Qué se carga y cuándo

| Momento | Hilo principal | Cada subagente |
|---|---|---|
| Al iniciar | *System prompt* de Claude Code, herramientas, `CLAUDE.md`, descripciones de agentes y skills [D1][D2][D3] | Su *system prompt*, el mensaje de delegación, `CLAUDE.md`, el estado de git y sus skills precargadas [D1] |
| Durante el trabajo | El contenido de una skill cuando se invoca [D2]; los resultados de los subagentes [D4] | Lo que lee de los archivos |
| Al terminar | — | Devuelve su resultado a quien lo lanzó [D4] |

### 5.3 En VS Code: panel de chat o terminal integrada

| Vía | Cómo se usa en este repo | Evidencia |
|---|---|---|
| **Panel de chat** | Abrir `Ejemplo-N/` como carpeta y escribir `/cuento-ilustrado …`. El panel usa la copia de Claude Code que trae la extensión. Esta vía no se midió en esta guía. | [D8] |
| **Terminal integrada, headless** | `Herramientas/correr-ejemplo.sh N`, con `CLAUDE_BIN` apuntando al binario de la extensión. Así se midieron los dos modos. | [D6][D7][L1] |

La extensión y el CLI comparten la configuración y el historial [D9]. Algunos comandos existen sólo en el CLI: *"Some commands and the `!` shell shortcut are available only in the CLI."* [D9]

> **Pregunta generadora.** ¿Por qué cada ejemplo tiene su propio `.claude/` en lugar de uno común?
> **Preguntas de fundamento.** ¿Qué carga Claude Code desde la carpeta de trabajo y qué desde las subcarpetas [D2][D3]? ¿Qué pasaría con la comparación si los dos modos compartieran agentes con el mismo nombre y distinto contenido?

---

## 6. Plantillas de redacción

Las plantillas salen de los archivos de este repositorio. Los campos del encabezado son los de la referencia oficial [D1][D2]; las secciones del cuerpo son una convención de este repo.

### 6.1 Especialista (subagente que no lanza a nadie)

```markdown
---
name: <tipo-en-minúsculas>
description: <Quién es en una oración>. <Cuándo usarlo en una oración>.
tools: Read, Write, Edit, Glob        # sin Agent: no puede lanzar subagentes (L-4)
model: sonnet
skills:
  - <skill-de-especialidad>           # se inyecta completa al arrancar [D1]
---

# <Código> · <Rol>

## Rol
<Qué hace y qué NO hace.>

## Entrada
- <Qué recibe en el mensaje de delegación o en qué archivo.>
- <Ruta de salida por defecto.>

## Cómo trabajar
1. <Pasos breves; el detalle técnico vive en la skill.>

## Entrega
<Respuesta de 3 líneas como máximo: rutas y cifras. Nunca el contenido completo.>
```

**Por qué la sección «Entrega» es corta.** Lo que el subagente responde entra en el contexto de quien lo lanzó [D4]. Si el contenido viaja por archivos, el contexto del orquestador no crece con el cuento ni con el HTML.

### 6.2 Orquestador que lanza a sus subordinados (Modo 1)

```markdown
---
name: <orquestador>
description: <Qué coordina>. Lanza a <A> y a <B>.
tools: Agent, Read, Write, Glob       # Agent: puede lanzar (L-3); la lista entre paréntesis se ignora en un subagente (L-4)
model: sonnet
---
## Rol           — coordina; no produce el contenido
## Subordinados  — tabla con código, tipo de agente y función; «No lances ningún otro tipo»
## Procedimiento — 1 encargo (archivo) · 2 lanzar A · 3 lanzar B · 4 aceptación (archivo) · 5 rehacer una vez
## Entrega       — veredicto, ruta y cantidad de relanzamientos
```

### 6.3 Orquestador por escrito (Modo 2)

```markdown
---
name: <orquestador>
description: <Qué coordina>. No lanza agentes; lo lanza el hilo principal para el encargo y para la aceptación.
tools: Read, Write, Glob              # sin Agent
model: sonnet
---
## Rol                           — orquesta por escrito: define y aprueba, no lanza
## Si te piden el encargo        — qué archivo escribe y qué contiene
## Si te piden la aceptación     — qué comprueba; APROBADO o REHACER, y a quién relanzar
```

### 6.4 Skill de especialidad

```markdown
---
name: <skill>
description: <Qué guía da>. Usala al <situación>.
---
# <Título>
## Reglas / Criterios
## Qué no se toca
## Entrega
```

### 6.5 Skill de procedimiento para el hilo principal

```markdown
---
name: <procedimiento>
description: <Qué produce>. Usala cuando <pedido>.
argument-hint: "<pedido>"
---
# <Título>
<diagrama de quién lanza a quién>
Pedido: $ARGUMENTS
## Pasos     — un paso por lanzamiento, con el mensaje de delegación literal
## Reglas    — qué NO hace el hilo principal (no lee contenido, no hace el trabajo de otros)
## Respuesta final
```

### 6.6 `CLAUDE.md` del ejemplo

```markdown
# <Proyecto> · <Modo>
<Una oración: qué producen los agentes y quién lanza a quién.>
## Carpetas  — agents, skills, PROMPTs, OUTPUTs, ARTIFACTs
## Reglas    — rutas relativas; sin red ni terminal; el contenido viaja por archivos
```

> **Pregunta generadora.** ¿Qué tiene que decir una definición de agente para que el agente no se salga de su rol?
> **Preguntas de fundamento.** ¿Qué parte la hace cumplir Claude Code (las `tools` [D1]) y qué parte depende de que el modelo siga el texto (el rol, la entrega)? ¿Por qué conviene que la descripción sea corta [D1]?

---

## 7. Los dos modos de orquestación de este repositorio

### 7.1 Los seis agentes

| Código | Tipo de agente | Rol |
|---|---|---|
| AG-A | `ag-a-orquestador-cuento` | Orquesta a AG-C y AG-D |
| AG-B | `ag-b-orquestador-web` | Orquesta a AG-E y AG-F |
| AG-C | `ag-c-redactor-cuentos` | Redacta el cuento infantil |
| AG-D | `ag-d-revisor-ortografico` | Revisa y corrige gramática y ortografía |
| AG-E | `ag-e-disenador-web` | Diseña la página web que muestra el cuento |
| AG-F | `ag-f-disenador-grafico` | Crea las ilustraciones, las inserta y pule lo visual |

### 7.2 Modo 1 · Jerárquico

```
hilo principal
├── AG-A ──┬── AG-C      profundidad 1 → 2
│          └── AG-D
└── AG-B ──┬── AG-E
           └── AG-F
```

- **Quién lanza a quién:** el hilo principal lanza sólo a AG-A y AG-B; cada orquestador lanza a sus dos subordinados (anidamiento, L-3).
- **Herramientas de los orquestadores:** `Agent, Read, Write, Glob`.
- **Archivos:** [Ejemplo-1/](../../Ejemplo-1/).

### 7.3 Modo 2 · Plano

```
hilo principal
├── AG-A (encargo) ── AG-C ── AG-D ── AG-A (aceptación)
└── AG-B (encargo) ── AG-E ── AG-F ── AG-B (aceptación)
        todos en profundidad 1
```

- **Quién lanza a quién:** el hilo principal lanza a los seis.
- **Cómo orquestan AG-A y AG-B:** por escrito. Escriben el encargo para sus pares y aprueban el resultado, sin la herramienta `Agent`.
- **Archivos:** [Ejemplo-2/](../../Ejemplo-2/).

### 7.4 Qué es igual y qué cambia

| Igual en los dos modos | Cambia |
|---|---|
| El pedido del prompt de ejemplo | Quién lanza a AG-C … AG-F |
| AG-C, AG-D, AG-E y AG-F (archivos idénticos) | La definición de AG-A y AG-B (con `Agent` o sin él) |
| Las cuatro skills de especialidad (idénticas) | La skill de procedimiento `cuento-ilustrado` |
| Los archivos de traspaso en `OUTPUTs/` y la salida en `ARTIFACTs/` | La cantidad de lanzamientos: 6 en el Modo 1 y 8 en el Modo 2 |
| El modelo (Sonnet en todos los agentes) y el binario (2.1.332) | — |
| Una sola posibilidad de rehacer por etapa | — |

> **Pregunta generadora.** Si los especialistas y el pedido son idénticos, ¿de dónde puede salir una diferencia de tokens?
> **Preguntas de fundamento.** ¿Qué contexto acumula cada orquestador en cada modo? ¿Cuántas veces arranca un agente desde cero en cada modo (L-8)?

---

## 8. Medición

### 8.1 Cómo se midió

**Corrida.** Cada modo se corrió una vez, el 15/12/2026 a las 20:13, en paralelo y en la misma máquina, con [Herramientas/correr-ejemplo.sh](../../Herramientas/correr-ejemplo.sh). El binario fue el de la extensión de VS Code, versión 2.1.332 [L1]. El script ejecuta, desde la carpeta del ejemplo:

```bash
printf '%s' "$PROMPT" | "$CLAUDE_BIN" -p \
  --session-id "$SID" --model sonnet --max-turns 40 \
  --permission-mode acceptEdits \
  --allowedTools "Agent,Read,Write,Edit,Glob,Skill" \
  --setting-sources project,local --strict-mcp-config \
  --output-format stream-json --verbose
```

| Opción | Para qué | Evidencia |
|---|---|---|
| `-p` | Correr sin interacción y terminar | [D6] |
| `--model sonnet` | El mismo modelo en el hilo principal; los seis agentes declaran `model: sonnet` | [D7] |
| `--max-turns 40` | Tope de turnos: *"Limit the number of agentic turns (print mode only)."* | [D7] |
| `--setting-sources project,local` | Sin la configuración del usuario (hooks, plugins y variables), para que los dos modos arranquen igual | [L1] |
| `--strict-mcp-config` sin `--mcp-config` | Sin servidores MCP | [L1] |
| `--output-format stream-json --verbose` | El evento de inicio (qué se cargó) y el de resultado (turnos, duración, costo y uso) | [D6] |

**Qué se cargó.** Según el evento de inicio [M1][M2], fue lo mismo en los dos modos:
- **Agentes:** 13 tipos, los 6 del ejemplo y 7 que no son del ejemplo.
- **Skills:** 29, las 5 del ejemplo y 24 que no son del ejemplo.
- **Herramientas:** 30.
- **Servidores MCP:** ninguno.

**Qué se contó.** [Herramientas/medir-tokens.py](../../Herramientas/medir-tokens.py) lee el transcripto del hilo principal y el de cada subagente, con su `.meta.json` [D1][L4]. Cuenta una sola vez cada solicitud a la API, por el par `(message.id, requestId)`. Las columnas son:
- **Entrada:** tokens de entrada sin caché.
- **Caché escr.:** entrada escrita en la caché.
- **Caché lect.:** entrada leída de la caché.
- **Salida:** tokens generados, incluido el razonamiento.
- **Procesados:** la suma de las cuatro. Es la medida principal, porque no depende de si la caché acertó o no.

**Control de la medición.** La suma de los agentes coincide exactamente con el `modelUsage` que informa Claude Code en el evento de resultado:

| | Modo 1 | Modo 2 |
|---|---|---|
| Entrada | 60 | 68 |
| Escritura de caché | 76.492 | 81.835 |
| Lectura de caché | 308.122 | 509.456 |
| Salida | 22.074 | 30.858 |

Fuente: `.resumen.json` y `.tokens.json` [M1][M2].

### 8.2 Resultados del Modo 1 (jerárquico) [M1]

| Agente | Prof. | Lanzado por | Solic. | Caché escr. | Caché lect. | Salida | Procesados |
|---|---|---|---|---|---|---|---|
| hilo principal | 0 | — | 4 | 12.641 | 127.122 | 776 | 140.547 |
| AG-A `ag-a-orquestador-cuento` | 1 | hilo principal | 6 | 11.449 | 46.802 | 1.635 | 59.898 |
| AG-C `ag-c-redactor-cuentos` | 2 | AG-A | 3 | 7.250 | 10.778 | 1.576 | 19.610 |
| AG-D `ag-d-revisor-ortografico` | 2 | AG-A | 3 | 5.887 | 12.618 | 2.187 | 20.698 |
| AG-B `ag-b-orquestador-web` | 1 | hilo principal | 7 | 14.628 | 68.461 | 1.792 | 84.895 |
| AG-E `ag-e-disenador-web` | 2 | AG-B | 3 | 6.480 | 13.701 | 1.952 | 22.139 |
| AG-F `ag-f-disenador-grafico` | 2 | AG-B | 4 | 18.157 | 28.640 | 12.156 | 58.961 |
| **Total** | | | **30** | **76.492** | **308.122** | **22.074** | **406.748** |

La columna «Lanzado por» sale de cruzar el `toolUseId` de cada `.meta.json` con los usos de `Agent` de cada transcripto. Confirma la jerarquía: AG-A lanzó a C y D, y AG-B a E y F, los cuatro en profundidad 2 [M1].

### 8.3 Resultados del Modo 2 (plano) [M2]

| Agente | Prof. | Lanzado por | Solic. | Caché escr. | Caché lect. | Salida | Procesados |
|---|---|---|---|---|---|---|---|
| hilo principal | 0 | — | 10 | 16.341 | 385.022 | 1.984 | 403.367 |
| AG-A (encargo) | 1 | hilo principal | 2 | 5.181 | 4.258 | 924 | 10.367 |
| AG-C | 1 | hilo principal | 3 | 4.942 | 13.696 | 1.862 | 20.506 |
| AG-D | 1 | hilo principal | 3 | 4.884 | 13.434 | 2.008 | 20.332 |
| AG-A (aceptación) | 1 | hilo principal | 3 | 4.537 | 12.562 | 1.628 | 18.733 |
| AG-B (encargo) | 1 | hilo principal | 3 | 4.214 | 10.780 | 951 | 15.951 |
| AG-E | 1 | hilo principal | 3 | 5.756 | 14.527 | 2.126 | 22.415 |
| AG-F | 1 | hilo principal | 4 | 23.613 | 33.619 | 18.574 | 75.814 |
| AG-B (aceptación) | 1 | hilo principal | 3 | 12.367 | 21.558 | 801 | 34.732 |
| **Total** | | | **34** | **81.835** | **509.456** | **30.858** | **622.217** |

### 8.4 Comparación

| Métrica | Modo 1 | Modo 2 | Modo 2 ÷ Modo 1 |
|---|---|---|---|
| Tokens procesados | 406.748 | 622.217 | 1,53 |
| Lectura de caché | 308.122 | 509.456 | 1,65 |
| Escritura de caché | 76.492 | 81.835 | 1,07 |
| Salida (incluye razonamiento: 2.372 y 5.506) | 22.074 | 30.858 | 1,40 |
| Costo informado por Claude Code (`total_cost_usd`, USD) | 0,4619 | 0,5888 | 1,27 |
| Duración (`duration_ms`) | 135,9 s | 193,2 s | 1,42 |
| Solicitudes a la API | 30 | 34 | 1,13 |
| Turnos del hilo principal (`num_turns`) | 4 | 10 | 2,50 |
| Lanzamientos de subagentes | 6 | 8 | 1,33 |
| Veredictos de AG-A y AG-B | APROBADO, APROBADO | APROBADO, APROBADO | — |

**Por capa** (los procesados de la sección 8.2 y 8.3, sumados):

| Capa | Modo 1 | Modo 2 | Diferencia | Parte de la diferencia total (215.469) |
|---|---|---|---|---|
| Coordinación: hilo principal + AG-A + AG-B | 285.340 | 483.150 | +197.810 | 92 % |
| Especialistas: AG-C + AG-D + AG-E + AG-F | 121.408 | 139.067 | +17.659 | 8 % (AG-F solo: +16.853) |
| Peso del hilo principal sobre el total | 35 % | 65 % | — | — |

**Tamaño del contexto en cada solicitud** (entrada + escritura + lectura de caché) [M1][M2]:

| Agente | Modo 1 | Modo 2 |
|---|---|---|
| Hilo principal | 34.156 → 35.630 (4 solicitudes) | 37.531 → 42.653 (10 solicitudes) |
| AG-A | 6.151 → 11.451 (6) | 4.216 → 7.116 y 4.260 → 5.183 |
| AG-B | 6.278 → 17.911 (7) | 4.291 → 5.780 y 4.292 → 15.022 |
| Especialistas, primera solicitud | 5.006 a 5.166 | 5.033 a 5.193 |

**Calidad de la salida.** Se comprobó en los dos `ARTIFACTs/index.html`:
- tres párrafos, cuyo texto coincide con `02-cuento-revisado.md`;
- cuatro SVG en línea;
- ningún comentario `ILUSTRACION` pendiente;
- `lang="es"`;
- ningún recurso externo.

Una diferencia de contenido: en el Modo 2, el encargo de AG-A fijó de 40 a 80 palabras por párrafo, por debajo de las 60 a 110 de la skill `cuento-infantil`. Los párrafos quedaron de 58, 65 y 63 palabras. En el Modo 1 quedaron de 71, 70 y 71 [M1][M2].

---

## 9. Análisis y fundamento

### 9.1 Por qué el Modo 2 consume más

1. **El turno más caro es el del hilo principal.** Cada solicitud del hilo principal procesó de 34k a 43k tokens. La de un especialista arrancó en unos 5k (8.4). La documentación explica la diferencia: el *system prompt* de un subagente es *"the agent's own prompt plus environment details that Claude Code appends, not the Claude Code system prompt"* [D1]. El hilo principal, en cambio, carga el *system prompt* de Claude Code, 30 herramientas y el listado de 29 skills y 13 agentes [M1][M2].
2. **El Modo 2 hace más turnos en el hilo principal.** Fueron 10 solicitudes: una por cada uno de los 8 lanzamientos, más la comprobación y el cierre. En el Modo 1 fueron 4. Diez solicitudes de ~40k (403.367) contra cuatro de ~35k (140.547): la diferencia es de 262.820 tokens, más que toda la diferencia entre los modos.
3. **En el Modo 1, la coordinación pasa a contextos chicos.** AG-A y AG-B hicieron 13 solicitudes de entre 6k y 18k: 144.793 tokens en total. En el Modo 2, los mismos orquestadores sumaron 79.783, pero el hilo principal sumó 262.820 más.
4. **Los resultados se acumulan en quien lanza.** Un subagente devuelve su resultado a quien lo lanzó [D4]. En el Modo 2, los ocho resultados entraron al contexto principal, que creció de 37.531 a 42.653. En el Modo 1 se repartieron entre AG-A, AG-B y el hilo principal (8.4).
5. **Casi toda la diferencia es lectura de caché.** El Modo 2 leyó 201.334 tokens más de la caché, el 93 % de la diferencia total. La caché abarata el contenido repetido [D5]; por eso el costo creció menos que los tokens procesados (1,27 contra 1,53).
6. **Los especialistas trabajaron igual.** AG-C, AG-D y AG-E difieren en menos de 1.000 tokens entre los modos. AG-F difiere en 16.853, porque generó más salida (18.574 contra 12.156). Es una variación de la generación, no de la orquestación: AG-F tiene la misma definición y el mismo pedido en los dos modos (7.4).

### 9.2 ¿Cuál es mejor?

| Criterio | Modo 1, jerárquico | Modo 2, plano | Evidencia |
|---|---|---|---|
| Tokens procesados | **35 % menos** | — | 8.4 |
| Costo informado | **22 % menos** | — | 8.4 |
| Duración | **30 % menos** | — | 8.4 |
| Calidad (veredictos y comprobaciones) | Aprobado | Aprobado | 8.4 |
| Qué recibe el hilo principal | Dos resultados, los de AG-A y AG-B. Los de C a F quedan en el contexto de cada orquestador | Los ocho resultados, uno por paso | [D4], [M1][M2] |
| Restricción de a quién lanza el orquestador | Sólo por instrucciones: en un subagente, la lista de `Agent(…)` se ignora (L-4). En la corrida se respetó | No aplica: los orquestadores no tienen `Agent` | [D1], 8.2 |
| Cambiar el orden o agregar un paso | Hay que editar el orquestador | Se edita sólo la skill del hilo principal | 6.2 y 6.5 |
| Margen de anidamiento | Usa 2 de los 3 niveles por defecto | Usa 1 | [D1] |

**Conclusión para este trabajo.** Es una cadena de pasos con traspasos por archivos. Con esa forma, el **Modo 1 (jerárquico) fue la metodología más eficiente**: procesó 406.748 tokens contra 622.217, costó US$ 0,46 contra 0,59 y tardó 136 s contra 193 s, con la misma calidad verificada.

**El principio que lo explica** (9.1): conviene sacar los turnos de coordinación del hilo principal, porque cada turno ahí cuesta unas siete veces lo que un turno de un subagente recién lanzado (~35k contra ~5k).

**Cuándo elegir el Modo 2.** Cuando la persona necesita ver y corregir cada paso desde el chat. Ese caso coincide con lo que la documentación recomienda hacer en el hilo principal: *"The task needs frequent back-and-forth or iterative refinement"* [D1].

### 9.3 Límites de la medición

- **Una corrida por modo.** La diferencia de AG-F (8.4) muestra que la generación varía de una corrida a otra. Una diferencia de 215.469 tokens, el 92 % en la capa de coordinación, es mucho mayor que esa variación, pero no hay repeticiones para estimar el error.
- **Corridas en paralelo.** Como compartieron la caché, se toma como medida principal la de tokens procesados, que no depende de la caché.
- **Modo headless.** Se midió desde la terminal, con el binario de la extensión, y no desde el panel de chat. El panel no se midió.
- **Sin configuración del usuario.** `--setting-sources project,local` deja afuera los hooks, plugins y variables del usuario. Su efecto en una sesión real no se midió.
- **Un solo modelo.** Sonnet en todos los agentes. La guía de costos sugiere modelos más chicos para subagentes simples: *"For simple subagent tasks, specify `model: haiku`"* [D5]. Eso no se probó.
- **Costo.** `total_cost_usd` es la cifra que calcula Claude Code, a precio de lista (`costBasis: "list"` en el `.resumen.json`) [M1][M2]. No es una factura.
- **Agent teams.** No se midieron: son experimentales y hay que habilitarlos con una variable [D4]. La documentación ya los describe como más caros que los subagentes [D4][D5].

### 9.4 Recomendaciones que se desprenden

| # | Recomendación | Fundamento |
|---|---|---|
| R1 | En una cadena larga, delegar la coordinación en un orquestador subagente para reducir los turnos del hilo principal | 9.1 puntos 1 a 3; [M1][M2] |
| R2 | Que el contenido viaje por archivos y que cada agente responda en tres líneas | El resultado entra al contexto de quien lanza [D4]. El hilo principal del Modo 1 generó sólo 776 tokens de salida [M1] |
| R3 | Sacar `Agent` de las `tools` de los especialistas | Así no pueden anidar: *"omit `Agent` from its `tools` list"* [D1] |
| R4 | Si hace falta restringir a quién lanza un orquestador, correrlo como agente principal con `Agent(tipo)` | La lista sólo rige con `--agent` [D1] |
| R5 | Mantener `CLAUDE.md` corto y poner la especialidad en skills precargadas | Cada subagente carga `CLAUDE.md` [D1]; las skills se cargan al usarlas [D2][D5] |
| R6 | Medir con el transcripto de cada agente y comprobar que la suma coincida con `modelUsage` | 8.1 |

> **Pregunta generadora.** ¿Dónde se gasta realmente el presupuesto de tokens de una orquestación?
> **Preguntas de fundamento.** ¿Cuánto procesa una solicitud del hilo principal y cuánto una de un subagente (8.4)? ¿Cuántas solicitudes hace el hilo principal en cada modo? ¿Qué parte de la diferencia explica la caché (9.1, punto 5)? ¿Qué haría falta para que la conclusión valga con más confianza (9.3)?

---

## 10. Preguntas para repasar

| Concepto | Pregunta generadora | Preguntas de fundamento |
|---|---|---|
| Hilo principal | ¿Desde dónde se lanza todo? | ¿Por qué el anidamiento se cuenta desde el hilo principal [D1]? |
| Contexto principal | ¿Qué hay en mi contexto y cuánto pesa? | ¿Qué devuelve un subagente al contexto [D4]? ¿Qué mide `/context` [D10]? |
| Agente principal | ¿Mi conversación puede *ser* un orquestador? | ¿Qué diferencia hay entre `--agent` y pedir un subagente [D1][L1]? |
| Subagente | ¿Cuándo delego? | ¿Qué recibe al arrancar y qué no [D1]? |
| Skill | ¿Dónde pongo un saber reutilizable? | ¿Cuándo se carga su contenido [D2]? |
| Memoria | ¿Qué debe saber siempre cada agente? | ¿Cuántas veces se carga `CLAUDE.md` en una orquestación [D1]? |
| Anidamiento | ¿Puede un subagente lanzar otro? | ¿Qué límite tiene y cómo se cambia [D1][L3]? |
| Orquestación | ¿Jerárquica o plana? | ¿Qué dicen las mediciones [M1][M2] y qué no pueden decir (9.3)? |

---

## 11. Glosario

| Término | Significado en esta guía |
|---|---|
| Agente | Instancia del modelo con su *system prompt*, sus herramientas y su contexto (2.1) |
| Definición de agente | Archivo `.md` con frontmatter en `.claude/agents/` (2.1) |
| Hilo principal | La conversación que abre la persona; la raíz de los lanzamientos (2.2) |
| Contexto principal | La ventana de contexto del hilo principal (2.3) |
| Agente principal | Una definición de agente que corre como hilo principal (2.4) |
| Subagente | Un agente lanzado con la herramienta `Agent`, con contexto propio (2.5) |
| Skill | Instrucciones en `SKILL.md` que se cargan al invocarlas o se precargan en un subagente (2.6) |
| Encargo | Archivo en `OUTPUTs/` con lo que un orquestador pide a sus subordinados (7) |
| Aceptación | Archivo en `OUTPUTs/` con el veredicto `APROBADO` o `REHACER` (7) |
| Profundidad | Nivel de un subagente bajo el hilo principal (`spawnDepth`) [L4] |
| Tokens procesados | Entrada + escritura de caché + lectura de caché + salida (8.1) |

---

## 12. Referencias

### Documentación oficial (consultada el 15/12/2026)

| Id | Página |
|---|---|
| [D1] | Create custom subagents — https://code.claude.com/docs/en/sub-agents |
| [D2] | Skills — https://code.claude.com/docs/en/skills |
| [D3] | Memory — https://code.claude.com/docs/en/memory |
| [D4] | Agent teams — https://code.claude.com/docs/en/agent-teams |
| [D5] | Costs — https://code.claude.com/docs/en/costs |
| [D6] | Headless — https://code.claude.com/docs/en/headless |
| [D7] | CLI reference — https://code.claude.com/docs/en/cli-reference |
| [D8] | VS Code — https://code.claude.com/docs/en/vs-code |
| [D9] | VS Code settings — https://code.claude.com/docs/en/vs-code-settings |
| [D10] | Commands — https://code.claude.com/docs/en/commands |
| [D11] | Hooks guide — https://code.claude.com/docs/en/hooks-guide |
| [D12] | Plugins — https://code.claude.com/docs/en/plugins/overview |
| [D13] | MCP — https://code.claude.com/docs/en/mcp |
| [D14] | Output styles — https://code.claude.com/docs/en/output-styles |

### Evidencia local (binario de la extensión de VS Code, versión 2.1.332)

| Id | Qué | Cómo verificarlo |
|---|---|---|
| [L1] | La ayuda del binario: `--agent`, `--agents`, `--model`, `--output-format`, `--permission-mode`, `--setting-sources`, `--strict-mcp-config` | `<binario> --help` |
| [L2] | El *setting* `agent` en el esquema de configuración de la extensión | `claude-code-settings.schema.json`, en la carpeta de la extensión |
| [L3] | El binario contiene `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` | `grep -a -c CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH <binario>` |
| [L4] | Cada transcripto de subagente tiene un `.meta.json` con `agentType` y `spawnDepth` | `~/.claude/projects/<proyecto>/<sesión>/subagents/*.meta.json` |

El binario está en `~/.vscode-server/extensions/anthropic.claude-code-<versión>/resources/native-binary/claude` (VS Code remoto) o en `~/.vscode/extensions/…` (VS Code local).

### Mediciones de este repositorio

| Id | Archivos |
|---|---|
| [M1] | [Mediciones/ejemplo-1.tokens.md](Mediciones/ejemplo-1.tokens.md), [.tokens.json](Mediciones/ejemplo-1.tokens.json), [.resumen.json](Mediciones/ejemplo-1.resumen.json) |
| [M2] | [Mediciones/ejemplo-2.tokens.md](Mediciones/ejemplo-2.tokens.md), [.tokens.json](Mediciones/ejemplo-2.tokens.json), [.resumen.json](Mediciones/ejemplo-2.resumen.json) |
