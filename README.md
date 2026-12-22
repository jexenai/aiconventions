# Plantilla de contexto para agentes de IA

Esta plantilla da instrucciones a Claude Code sin cargar toda la
documentación en cada tarea. OpenSpec es opcional.

Este documento explica cómo usarla. Por qué está organizada así y cómo
ampliarla sin romperla está en [docs/diseno.md](docs/diseno.md).

## Archivos principales

| Archivo                      | Para qué sirve                                       |
| ---------------------------- | ---------------------------------------------------- |
| `AGENTS.md`                  | Ficha del proyecto, reglas comunes y rutas de consulta |
| `.ai/project/architecture.md` | Reglas, alcance, mapa, dominio y seguridad             |
| `.ai/project/development.md` | Comandos, base de datos de pruebas, convenciones propias, API, sistema de diseño y entrega |
| `.claude/rules/`             | Pautas de código, seguridad y pruebas                  |
| `.claude/skills/README.md`   | Catálogo de procedimientos reutilizables               |

`AGENTS.md` es el único punto de entrada; no hay `CLAUDE.md`. Claude Code lo
lee como instrucciones del proyecto desde la versión 2.1.277, siempre que no
haya un `CLAUDE.md` en la carpeta del proyecto ni en una superior: el setup
comprueba las dos cosas. La plantilla necesita la 2.1.295 o superior, por
los hooks de los agentes (`onFailure`). No añadas imports de todos los documentos: los
detalles se consultan solo cuando la tarea los necesita.

## Integraciones nativas

| Skills            | Agentes           | Reglas de código |
| ----------------- | ----------------- | ---------------- |
| `.claude/skills/` | `.claude/agents/` | `.claude/rules/` |

Los procedimientos propios de la plantilla (`commit`, las skills de setup y
`liberar-version`) son skills nativas: cada una vive entera en su carpeta de
`.claude/skills/`, y `.claude/skills/README.md` las cataloga.

### Permisos

Estos archivos aplican controles que no dependen de que el modelo obedezca:

| Archivo | Control |
| ------- | ------- |
| `.claude/settings.json` | Bloquea leer y editar `.env.prod*`, editar `.env`, `.env.local` y `.env.*.local`, y leer claves y certificados (el `.env` local sí puede leerse); permite sin preguntar las órdenes de Git del commit de la fase 0 del setup, desde Bash y desde PowerShell; pide confirmación antes de `git push` y de las migraciones y los comandos `db:` de Artisan, tanto desde Bash como desde PowerShell. Al terminar, el setup retira los permisos de `git init`, `git add` y `git commit` y añade `git commit` a `ask`: desde entonces, cada commit pide confirmación, también en modo automático |
| `.claude/hooks/revisor-solo-lectura.sh` | Los revisores solo pueden ejecutar lecturas de Git, comprobaciones estáticas y auditorías de dependencias; nunca pruebas ni comandos que escriban |
| `.claude/hooks/test-runner-solo-bloque.sh` | `test-runner` solo puede ejecutar los comandos que el setup le genera, escritos igual; nada de instalar, migrar ni corregir |

Si un hook de los agentes falla o no se encuentra, el comando se bloquea
(`onFailure: block`).

Las reglas de lectura cubren también los comandos de Bash que Claude Code
reconoce (`cat`, `head`, `tail`, `sed`), pero no un script que abra el
fichero: la protección definitiva está en no versionar secretos.

### Memoria automática

`.claude/settings.json` desactiva la memoria automática de Claude Code
(`autoMemoryEnabled: false`). Así, Claude no guarda notas por su cuenta en la
carpeta personal de cada desarrollador y todos trabajan con las mismas
instrucciones. Si una corrección es una convención del equipo, va a
`.ai/project/development.md` o a `.claude/rules/`, donde se revisa y llega a
todos.

Quien quiera la memoria para sí puede reactivarla en su
`.claude/settings.local.json`, que no se versiona:

```json
{ "autoMemoryEnabled": true }
```

## Adaptación inicial

1. Copia la plantilla en el repositorio sin sobrescribir instrucciones
   existentes. El plugin ofrece los stacks resumidos en
   [pila_tecnologica.md](pila_tecnologica.md) y copia la plantilla elegida de
   `templates/` como `docs/stack.yaml`. Las tecnologías y versiones solo se
   mantienen en cada plantilla.
2. Ejecuta `/setup-project-context`. Las skills de setup solo se ejecutan al
   invocarlas: el agente no las lanza por su cuenta. Si el proyecto no tiene
   repositorio Git o no tiene commits, el setup lo inicializa y crea el commit
   inicial antes de empezar. Si el generador del framework ya creó el
   repositorio con su commit y la plantilla está sin versionar, crea un
   commit solo con la plantilla. Si está dentro de otro repositorio (un
   monorepo), trabaja sobre ese, no crea uno anidado ni hace commits. Si la herramienta
   deniega ese commit, te pregunta si lo autorizas. Ese commit es la
   línea base que permite revisar y deshacer lo que el setup retira; el
   resultado del setup queda sin commit para que lo revises. Si `.gitignore`
   excluye ficheros de la plantilla (`.claude/`, `AGENTS.md`, `.mcp.json`…),
   como hace el del kit de Laravel, el informe propone versionarlos.
3. Responde a las tres rondas de preguntas del guion: ficha, ejecución y
   OpenSpec. Son siempre las mismas nueve preguntas; en Laravel, además, eliges
   la autenticación (SSO corporativo, sesión de Laravel o, con API REST,
   Sanctum). El setup se ejecuta una sola vez: si ya terminó, no pregunta ni
   cambia nada y solo te dice qué sigue pendiente. A partir de ahí, el agente
   completa los `[POR DEFINIR]` durante el desarrollo, con lo que averigua en
   cada tarea. Para empezar de cero, copia de nuevo la plantilla.
4. Si eliges instalar OpenSpec, la misma ejecución continúa con
   `setup-openspec` y te pide confirmación antes de la instalación. Revisa al final la tabla del informe, con una fila por
   pregunta y por fase.
5. Con las tecnologías, las vistas y la base de datos confirmadas, el setup
   retira lo de los stacks que no uses. La sección "Stacks" del informe
   indica qué se conservó y qué se retiró; lo que depende de una respuesta
   pendiente no se borra. La primera vez (ficha sin rellenar y `test-runner`
   sin comandos), la plantilla se da por recién copiada y se retira aunque
   no esté en Git. Si el setup quedó sin terminar o la ficha se rellenó a
   mano, solo se retira lo versionado y sin cambios locales. Por eso conviene no rellenar la ficha a mano antes del
   primer setup.
6. Si el stack declara servidores MCP (por ejemplo, `dsjex`, el Sistema de
   Diseño de la Junta de Extremadura, para las vistas React de Laravel), el
   setup los añade a `.mcp.json`. Apruébalos en la primera sesión: añadirlos
   no los activa. Si el servidor tiene un paso de inicio (`dsjex`:
   `iniciar_proyecto`), el setup no lo ejecuta, pero deja en la sección
   "Sistema de diseño" de `development.md` cómo adaptarlo al stack; tras
   aprobarlo, pide al agente que inicie el sistema de diseño.
7. Si quedan pendientes comandos de pruebas, lint o análisis porque falta la
   herramienta (por ejemplo, Vitest en un Laravel con vistas React), el setup
   te pregunta al final si los preparas con `setup-testing`. Si aceptas,
   continúa en la misma ejecución: te pregunta qué preparar, instala solo con
   tu confirmación, crea una prueba semilla por tipo y registra los comandos.
   Si lo dejas para más tarde, ejecuta `/setup-testing` cuando quieras.

### Qué aplica el setup según el stack

Lo que declara cada `templates/*.yaml` y el setup materializa, además de la
ficha y los documentos:

| Clave del stack | Efecto en el setup | `laravel-inertia` | `laravel-api` |
| --------------- | ------------------ | ----------------- | ------------- |
| `database` | Persistencia y base de pruebas; puede declararse por entorno | Oracle 19c en producción, SQLite en desarrollo y en pruebas | Igual |
| `auth` | Primera opción de la pregunta de autenticación; se documenta la respuesta. Si el proyecto trae otra autenticación, se informa sin retirarla | SSO corporativo (JWT) | Igual |
| `ui.bridge` | Primera opción de P4 y decisión de qué reglas y skills se retiran. El setup comprueba que el repositorio usa ese puente y, si no, recomienda la otra plantilla | Inertia.js | API REST + SPA |
| `mcp` | `.mcp.json` y, con `init`, la adaptación del paso de inicio en `development.md` | `dsjex`; `iniciar_proyecto` adaptado a Inertia, sin react-router y sustituyendo los componentes Radix del kit | `dsjex`; `iniciar_proyecto` casi tal cual, en `resources/js/` y con react-router |
| `conventions.buildTools` | Comandos propuestos en P5 y P6 y filas de "Comandos", contrastados con los scripts. Formato y lint nunca cuentan como pruebas | Scripts del kit: `composer dev`, `composer lint:check`, `npm run check`; las pruebas de vistas quedan para `setup-testing` | Los de Laravel sin kit: `php artisan test`, `vendor/bin/pint`, `npm run build` |
| `conventions.formatIgnore` | Excluye la documentación del formateador del kit | `fmt.ignorePatterns` de `vite.config.ts` | No aplica: no hay kit |

La CI declarada (GitLab CI) no se genera todavía: el setup solo la documenta.

### Elegir entre `laravel-inertia` y `laravel-api`

En Laravel, cómo se unen backend y vistas se decide al crear el proyecto, no
después: el kit oficial de React ya trae Inertia, y una API se crea sin él.
Por eso son dos stacks y el setup no lo pregunta, solo lo confirma.

- **`laravel-inertia`:** una aplicación web con un único cliente. Los
  controladores pasan los datos a páginas React, sin API ni contrato que
  mantener. El navegador no añade el JWT del SSO a las visitas: o lo inyecta
  el gateway corporativo en cada petición, o Laravel abre una sesión tras el
  acceso por SSO. Está por decidir con Identidad corporativa.
- **`laravel-api`:** la misma API sirve también a otros clientes (móvil,
  integraciones) o el equipo de interfaz trabaja aparte. La SPA obtiene el
  token del SSO y lo envía como `Bearer`, y Laravel lo valida sin estado. Si
  la SPA vive en otro repositorio, ese repositorio usa `react18`.

El kit oficial trae su propia autenticación. Cómo crear cada variante sin
ella, para usar el SSO corporativo desde el principio, está pendiente de
estudio.

### Modo automático de Claude Code

En modo automático, las reglas `allow`, `ask` y `deny` concretas de
`settings.json` se aplican primero; las `allow` demasiado amplias, como
`Bash(*)`, se ignoran. Los comandos que ninguna regla resuelve los revisa un
clasificador, que puede denegar los que ve masivos o destructivos (por
ejemplo, el script que retira los stacks no usados). Para el setup y para las
retiradas grandes, usa un modo que pida confirmación (Shift+Tab) o ejecuta tú el
comando que el agente te indique.

Los campos `[POR DEFINIR]` que no afecten al trabajo actual pueden mantenerse
pendientes. No conviertas suposiciones en datos del proyecto.

### Manifest de distribución

Antes de distribuir manualmente una versión de la plantilla, genera
`dist/manifest.json` con una versión `YY.MM.DD_HHMM`. El comando también crea
`dist/aiconventions.zip` con los mismos archivos inventariados:

```bash
bash scripts/new-manifest.sh --template-version "26.09.29_1430"
```

El script calcula los hashes SHA-256 de los archivos gestionados, añade al
manifest el hash del zip y escribe ambos artefactos en `dist/`. En Git Bash
necesita tener disponible el comando `zip`. Si quieres usar solo los archivos
ya versionados en Git, añade `--tracked-only`. Si no indicas exclusiones, el
script deja fuera `.github`, `scripts`, `.gitattributes`, `README.md` y
`pila_tecnologica.md`, `.agents`, `.codex` y `templates`. Para usar otra
lista de archivos o carpetas excluidos, añade `--exclude` una o varias veces:

```bash
bash scripts/new-manifest.sh --template-version "26.09.29_1430" --exclude "docs"
```

El workflow de GitHub Actions `Build distribution` se ejecuta en cada push a
cualquier rama. Genera una etiqueta y una release con la hora de Madrid en
formato `YY.MM.DD_HHMM`, por ejemplo `26.11.18_1020`, y publica
`manifest.json` y `aiconventions.zip` como artefactos del job y assets de la
release. Si esa etiqueta ya existe, avanza al siguiente minuto disponible.

URLs de descarga de la última release:

```text
https://github.com/jexenai/aiconventions/releases/latest/download/manifest.json
https://github.com/jexenai/aiconventions/releases/latest/download/aiconventions.zip
```

Si tu rama principal no se llama `main`, cambia `main` por el nombre real de
la rama.

### Mínimo para empezar

No es necesario completar toda la plantilla de una vez. Para comenzar con un
proyecto, basta con completar la ficha de `AGENTS.md`:

1. Su propósito principal.
2. Las tecnologías y versiones utilizadas.
3. La ruta del código de aplicación.
4. Los comandos para arrancarlo en local, uno por parte si hay varias.
5. Los comandos de pruebas habituales, uno por parte si hay varias.
6. Qué tecnología renderiza sus vistas, si sirve interfaz propia.
7. Si el proyecto usa OpenSpec o no.
8. Si el proyecto usa un sistema de diseño servido por MCP o no.

Si las pruebas usan base de datos, completa también la tabla "Base de datos
de pruebas" de `development.md`: mientras esté pendiente, el agente no
ejecutará las pruebas que la reinician.

Actualiza cada dato en su fuente correspondiente. Los detalles temporales de
un cambio pertenecen al cambio de OpenSpec, no a la documentación estable.

## OpenSpec

OpenSpec no tiene documento propio en la plantilla: su forma de trabajo la
define el workflow que él mismo instala. La decisión de adoptarlo está en
`.claude/skills/setup-openspec/SKILL.md` y queda registrada en la fila
`Especificaciones` de la ficha. Al instalarlo, `openspec/config.yaml` fija el
orden de pruebas primero en cada cambio.

Las skills de OpenSpec (`/openspec-propose`, `/openspec-apply-change`,
`/openspec-verify-change`, `/openspec-archive-change`…) no vienen en la
plantilla: las genera OpenSpec al instalarlo, en la versión que corresponde.
Sustituyen a los comandos `/opsx:*` de OpenSpec 1.x. `verify` no está en su
perfil por defecto: `setup-openspec` lo activa en tu equipo y anota en el
"Entorno local" de `development.md` cómo hacerlo en los demás. La plantilla solo aporta
`/leer-requisitos`, que lee un documento de requisitos de `docs/` (o el que
le indiques), lo divide en cambios de OpenSpec con hitos mostrables, los
crea en orden de dependencias y añade al documento el plan de
implementación. Solo planifica: no implementa nada. Si el proyecto no usa
OpenSpec, el setup lo retira.

## Manual de usuario

En proyectos con interfaz, `/liberar-version` genera el manual de usuario y
libera la versión:

1. Calcula la versión a partir del último tag (o usa la que le indiques:
   `/liberar-version v1.2.0`) y se detiene si hay cambios sin confirmar.
2. La primera vez comprueba los requisitos (Node, Playwright y su Chromium,
   simulación de la API en los e2e), te pide una sola confirmación e
   instala VitePress y `medium-zoom`. Crea `docs/manual/`, los scripts
   `manual:*` y añade el manual al build de la aplicación. También toma el
   estilo de la propia aplicación: colores, tipografías y logo.
3. Redacta o actualiza las páginas con los cambios visibles desde la última
   versión, en el orden del menú de la aplicación y con secciones por
   perfil, y añade la entrada de `novedades.md`.
4. Hace las capturas por perfil con Playwright y datos ficticios.
5. Se detiene para que lo revises con `npm run dev`, que sirve el manual en
   `/manual/` por el mismo puerto que la aplicación (con otro stack,
   `npm run manual:dev` en `http://localhost:5174/manual/`). Puedes editar el texto: en las
   versiones siguientes solo cambia los párrafos afectados.
6. Con tu confirmación, hace el commit del manual y crea el tag. Nunca hace
   push.

`npm run build` incluye el manual, que se publica con la aplicación en
`https://<servidor>/manual/`. Es contenido estático: lo ve quien llegue al
servidor, como la aplicación; si debe restringirse, hay que hacerlo en el
servidor web.

Si creas un tag a mano, la skill puede generar después su manual sin crear
otro tag, siempre que sea el último y el código no haya cambiado desde él.

Está probada con React y Vite consumiendo una API REST. Con Laravel e
Inertia aún no está disponible: se detiene y explica qué falta. Las
diferencias conocidas están anotadas en su anexo `pendiente-inertia.md`.

## Revisores

| Agente | Revisa |
| ------ | ------ |
| `java-reviewer` | Java y Spring Boot |
| `php-reviewer` | PHP y Laravel, también con Inertia |
| `react-reviewer` | React con Vite, también las páginas de Inertia |
| `security-reviewer` | Seguridad de cualquiera de los anteriores |

Solo informan; las correcciones las hace la conversación principal. Tampoco
ejecutan pruebas: Claude las ejecuta antes y les pasa el resultado. Claude
te propone pasarlos en los momentos que fija la sección "Entrega" de
[development.md](.ai/project/development.md), que es la única fuente de esa
política. También puedes pedirlos directamente sobre un cambio de OpenSpec,
ficheros, carpetas o commits: «revisa `app/Http/Controllers/Pedidos` con
php-reviewer».

## Ejecutor de pruebas

`test-runner` ejecuta formato, análisis, compilación y pruebas y devuelve
solo el resultado y los fallos, para no llenar el contexto de la
conversación principal con la salida de la suite. La plantilla lo trae
genérico y sin comandos: `setup-project-context` y `setup-testing` le
escriben los del proyecto, ya resueltos a partir de la tabla "Comandos", la
"Base de datos de pruebas" y el "Entorno local" de
[development.md](.ai/project/development.md), y los autorizan en
`.claude/settings.json`. Hasta entonces no ejecuta nada. Si cambias después
esas tablas, regenera sus comandos con `/regenerar-test-runner`.

Se le puede acotar el alcance por tipo (`formato`, `analisis`, `compilar`,
`unit`, `integration`, `e2e`), por parte en proyectos con backend y vistas,
o a una prueba concreta: «lanza test-runner solo con unit e integration de
backend». Sin alcance, ejecuta todo salvo `e2e`. No modifica código.

## Skills de código

Referencia técnica con las decisiones de la casa. Las de pruebas, JPA,
mappers y patrones de Laravel se activan solas al tocar un fichero de su
tipo (`paths:`); las demás, las de seguridad, diseño de API, accesibilidad y
contrato, las indica una regla antes de la tarea. Los revisores leen las
suyas y tú puedes invocarlas (`/api-design`; las que se activan por fichero,
una vez tocado uno de su tipo).

| Stack | Skills |
| ----- | ------ |
| Spring Boot | `springboot-security`, `jpa-patterns`, `springboot-tdd`, `openapi-mapstruct` |
| Laravel | `laravel-patterns`, `laravel-security`, `laravel-tdd` |
| Spring Boot y Laravel | `api-design` |
| React | `react-testing`, `frontend-a11y`, `e2e-testing` |
| SPA de React publicada en Apache | `apache-spa` (no aplica con Laravel) |
| API REST con SPA | `contract-first` (no aplica con Inertia) |

## Reglas de código

`.claude/rules/` contiene pautas breves por lenguaje (`comun/`, `java/`,
`php/`, `react/` e `inertia/`). Cada una se carga sola al leer, crear o editar un
fichero que coincide con su `paths:`, así que no hace falta citarlas. Las convenciones
propias del proyecto van en `development.md` y prevalecen sobre ellas.

Usa una sesión por cambio: una regla cargada no se descarga hasta que
termina la sesión o se compacta la conversación. `/context` muestra las que
hay cargadas.

## Pendientes conocidos

Lo que la plantilla todavía no resuelve, reunido aquí para no tener que
buscarlo. Cada punto enlaza el lugar donde se explica:

| Pendiente | Qué falta | Dónde está descrito |
| --------- | --------- | ------------------- |
| Token del SSO con Inertia | Decidir con Identidad corporativa si el gateway inyecta el JWT en cada petición o Laravel abre una sesión tras el acceso | [Elegir entre `laravel-inertia` y `laravel-api`](#elegir-entre-laravel-inertia-y-laravel-api) |
| Kit de Laravel sin su autenticación | Estudiar cómo crear cada variante sin la autenticación del kit, para usar el SSO desde el principio | [Elegir entre `laravel-inertia` y `laravel-api`](#elegir-entre-laravel-inertia-y-laravel-api) |
| GitLab CI | El setup solo documenta la CI declarada; `setup-testing` propone los jobs como fragmento en su informe, pero nadie genera `.gitlab-ci.yml` | [Qué aplica el setup según el stack](#qué-aplica-el-setup-según-el-stack) |
| Manual de usuario con Inertia | Probar `liberar-version` en un proyecto real con Laravel e Inertia; hasta entonces se detiene | Anexo de [liberar-version](.claude/skills/liberar-version/pendiente-inertia.md) |
| Estándar de pruebas en las plantillas | Decidir cómo declarar las herramientas de pruebas en `templates/*.yaml`; hoy las elige la tabla de `setup-testing` | [docs/diseno.md](docs/diseno.md#skills-y-agentes) |

Al resolver uno, quita su fila y la nota del lugar enlazado.
