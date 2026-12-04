---
name: setup-openspec
description: Decide con el usuario si el proyecto usará OpenSpec y, si lo adopta, lo instala e inicializa y registra la decisión en la ficha del proyecto. Úsalo al adoptar la plantilla o cuando se plantee usar OpenSpec.
disable-model-invocation: true
---

# Adoptar OpenSpec

Utiliza este procedimiento cuando haya que decidir si el proyecto usará
OpenSpec y, si la respuesta es afirmativa, instalarlo e inicializarlo. La
skill `setup-project-context` deriva aquí esa decisión al adoptar la
plantilla; también puede invocarse más adelante.

El resultado es la decisión registrada en la ficha de `AGENTS.md` y, cuando se
adopta, OpenSpec inicializado en el repositorio. La forma de trabajar con
especificaciones y cambios la define el propio OpenSpec mediante el workflow
que instala; esta plantilla no la duplica.

## Límites

- Instala la CLI y ejecuta OpenSpec solo con confirmación explícita del
  usuario en el momento (O1). Es una excepción a la regla general de no
  instalar dependencias, como la de `setup-testing` para las herramientas de
  pruebas, y no se extiende a ninguna otra herramienta.
- Instala las skills siempre en el proyecto (`--scope project`), nunca en el
  perfil del usuario: así se versionan con el repositorio y llegan a todo el
  equipo. No borres skills del perfil del usuario; si encuentras las de
  OpenSpec allí, indícalo en el informe.
- No sobrescribas una instalación existente. Si ya hay `openspec/`, no
  reinicialices su configuración: limítate a comprobar la CLI y las skills
  del proyecto ([Decidir](#decidir), paso 1) y a registrar la decisión.
- No crees, modifiques ni archives especificaciones ni cambios durante la
  adopción.
- No hagas commits ni pushes de lo generado.
- No copies los workflows ni las skills que genera OpenSpec en `AGENTS.md`,
  en `.ai/project/` ni en las skills propias de `.claude/skills/`.

## Preguntas

Este procedimiento solo plantea las preguntas de esta sección, con su
cabecera, texto y opciones, usando el mecanismo de
[Mecanismo de preguntas](../setup-project-context/SKILL.md#mecanismo-de-preguntas):
`AskUserQuestion`. No preguntes en texto libre ni añadas otras preguntas.

| Id | Cabecera | Pregunta | Opciones |
| -- | -------- | -------- | -------- |
| P9 | OpenSpec | ¿El proyecto va a usar OpenSpec para las especificaciones? | `Sí, instalarlo ahora` · `No se usa` · `Decidir más tarde` |
| O1 | Instalación | ¿Ejecuto la instalación y la inicialización? | `Ejecutar <comandos>` · `Cancelar y dejar pendiente` |

P9 es la misma pregunta que la ronda 3 de `setup-project-context`: si llegas
desde allí con la respuesta `Sí, instalarlo ahora`, no la repitas. Ninguna
opción lleva `(Recomendado)`.

Si una ronda no obtiene respuesta, no vuelvas a preguntar: conserva
`[POR DEFINIR]`, no instales nada y decláralo pendiente.

## Decidir

1. Comprueba si ya existe `openspec/` o `openspec/config.yaml`. Si existe, no
   plantees P9 ni edites su configuración. Este es el caso de quien clona un
   proyecto que ya usa OpenSpec:
   1. Aplica [Comprobar la CLI](#comprobar-la-cli).
   2. Comprueba que las skills están en el proyecto
      (`.claude/skills/openspec-*`). Si faltan, prepara
      `openspec init --tools claude --scope project` con los flags de
      [Instalar](#instalar), paso 1, para regenerarlas; con `openspec/` ya
      creado, la inicialización conserva `openspec/config.yaml`. Compruébalo
      después comparándolo con una copia previa y, si ha cambiado, restáuralo.
   3. Si hay algo que instalar o regenerar, plantea O1 solo con esos
      comandos. Si no, no preguntes.
   4. Registra la decisión con la versión de la CLI y termina. Si a su
      `config.yaml` le faltan las entradas de `rules` u `operations` del paso
      5 de [Instalar](#instalar), indícalas en el informe como pendientes sin
      editarlo.
2. Si no existe, plantea P9. La pregunta es obligatoria: no elijas por el
   usuario ni dejes la decisión implícita. Si la ficha dice `No se usa` y el
   usuario invoca este procedimiento, trátalo como una petición de
   reconsiderar la decisión y plantea P9 igualmente.
3. Si la respuesta es `No se usa`, regístralo en la ficha y no instales ni
   ejecutes nada. `leer-requisitos` solo sirve con OpenSpec: retíralo con
   el script de la retirada de stacks, que comprueba antes que no tenga
   cambios locales, sin repetir a mano lo que hace. Ejecútalo desde la raíz
   del proyecto, con `pendiente` en las demás opciones para no tocar nada
   más, e incluye en el informe la fila `OpenSpec` de su tabla:

   ```bash
   bash .claude/skills/setup-project-context/scripts/retirar-stacks.sh \
     --java pendiente --php pendiente --react pendiente --oracle pendiente \
     --inertia pendiente --openspec no
   ```
4. Si la respuesta es `Decidir más tarde` o no hay respuesta, conserva
   `[POR DEFINIR]` y decláralo pendiente. No lo conviertas en `No se usa` por
   omisión.

## Comprobar la CLI

Las skills de OpenSpec solo guían al agente: el trabajo lo hacen llamando al
comando `openspec` (`status`, `new`, `instructions`, `archive`…). Sin la CLI
aparecen en Claude Code, pero fallan al usarlas.

1. Ejecuta `openspec --version`. Si responde, anota la versión y no la
   reinstales ni la actualices, aunque haya una más reciente: indícalo en el
   informe.
2. Si no responde, prepara su instalación global con npm:
   `npm install -g @fission-ai/openspec@<versión>`. La versión es la de la
   ficha (`OpenSpec <versión>`) si ya está registrada, para que todo el
   equipo use la misma; si no, la última publicada
   (`npm view @fission-ai/openspec version`).
3. Comprueba en la documentación oficial la versión mínima de Node.js que
   exige y compárala con `node -v`. Si Node.js falta o es inferior, no
   instales nada: indica en el informe qué falta y deja la CLI pendiente.
4. La instalación se ejecuta solo tras aceptar O1, junto con los demás
   comandos del procedimiento. Después, comprueba que `openspec --version`
   devuelve la versión instalada.

## Instalar

1. Consulta la documentación oficial vigente para el comando de instalación e
   inicialización y sus opciones, y contrástala con `openspec init --help`.
   No des por fijos los nombres de los flags: compruébalos antes de
   ejecutarlos. La inicialización necesita, como mínimo, el flag que elige
   solo Claude Code (`--tools claude`) y el que deja las skills en el
   proyecto (`--scope project`). Si la versión instalada no admite este
   último, no inicialices: indícalo y deja la instalación pendiente.
2. Aplica [Comprobar la CLI](#comprobar-la-cli).
3. Prepara los comandos y plantea O1. En su descripción indica los comandos
   exactos (la instalación de la CLI solo si falta), el gestor de paquetes,
   que la CLI se instala de forma global y las skills en el proyecto, y que
   requiere acceso a red. Si el usuario cancela, aplica el paso 4 de
   [Decidir](#decidir).
4. Ejecuta la inicialización en la raíz de forma no interactiva, porque el
   modo interactivo puede bloquearse en un entorno sin terminal
   (`openspec init --tools claude --scope project --no-animation` en
   OpenSpec 2.x). Comprueba en su salida que las skills han quedado en el
   proyecto: `.claude/skills/openspec-*`, que es lo que lee Claude Code, y la
   copia compartida en `.agents/skills/`. En Windows son copias y no enlaces.
   Si la salida indica que se han instalado en el perfil del usuario
   (`~/.agents/skills/` o `~/.claude/skills/`), no se ha aplicado el ámbito
   del proyecto: detente e infórmalo.
5. Sustituye el contenido que genera la inicialización de `openspec/config.yaml`,
   que suele ser una plantilla comentada, por un contexto breve y la política de
   pruebas. `rules` y `operations` son claves propias de OpenSpec: úsalas para
   fijar el orden de las pruebas en lugar de describirlo aparte. El bloque
   `context` es lo único que varía según el proyecto; `rules` y `operations` se
   escriben tal cual:

   ```yaml
   schema: spec-driven

   context: |
     Las reglas comunes están en AGENTS.md.
     La documentación estable está en .ai/project/.
     Lee solo el contexto y los artefactos necesarios para el cambio.
     Idioma: redacta todos los artefactos en español de España, incluidos
     títulos, nombres de requisitos y escenarios, tareas y comentarios, y
     traduce los encabezados de las plantillas (Capacidades, Impacto,
     Contexto, Objetivos y no objetivos, Decisiones, Riesgos...). Deja
     literalmente en inglés la sintaxis de OpenSpec, con el texto que la
     sigue en español: `## Why`, `## What Changes`, `## Purpose`,
     `## Requirements`, `## ADDED Requirements` (y MODIFIED, REMOVED,
     RENAMED), `### Requirement:`, `#### Scenario:`, `SHALL`/`MUST` y
     `**GIVEN**`/`**WHEN**`/`**THEN**`/`**AND**`; traducir los encabezados
     hace fallar `validate`, `show` o `change list`.
     Nombra los cambios en español, en kebab-case y sin tildes ni eñes
     (`registro-solicitudes`), salvo los términos que nombran un componente
     técnico (`autenticacion-sso`, `exportacion-excel`); las capacidades, en
     kebab-case y preferiblemente en inglés, como el código.
     Si una petición tiene varios requisitos, crea un cambio OpenSpec por cada
     capacidad que pueda especificarse, implementarse y revisarse de forma
     independiente, con su carpeta en openspec/changes/ y una propuesta,
     deltas y tareas limitados a un objetivo cohesionado y a un resultado
     concreto y comprobable; no las conviertas en hitos o bloques de tareas
     de un único cambio. Agrúpalas solo si no pueden entregarse, revisarse o
     mantenerse por separado, y documenta la dependencia que lo obliga.

   rules:
     specs:
       - Cada escenario en Given/When/Then, verificable de forma automática.
       - Cada requisito incluye `SHALL` o `MUST` ("El sistema SHALL mostrar…").
     tasks:
       - Toda tarea que cambie comportamiento empieza por la prueba del
         escenario que cubre, y esa prueba debe fallar antes de implementar.
       - Indica en la tarea qué escenario del delta cubre.
       - Limita las tareas a la capacidad del cambio; si aparece otra
         independiente, crea un cambio aparte.
       - Divide las tareas de un mismo cambio en pasos concretos y
         secuenciales, con casillas `- [ ] 1.1`; indica las dependencias con otros cambios cuando
         existan.

   operations:
     apply:
       guidance:
         - Antes de escribir una prueba nueva, lee una prueba existente del
           mismo tipo; así se cargan las reglas de pruebas del proyecto.
         - Por cada tarea, escribe primero la prueba del escenario que cubre,
           con el nombre del escenario en su descripción visible
           (`@DisplayName`, `it` o `test`, descripción de Pest o
           `#[TestDox]`).
         - Ejecútala y comprueba que falla por el motivo esperado; un error
           de compilación o de configuración no cuenta.
         - Implementa lo mínimo para que pase y refactoriza con las pruebas
           en verde.
         - Si una tarea declara otra verificación que no es una prueba
           automática, dilo al informar en lugar de darla por probada.
         - Antes de dar el cambio por aplicado, ejecuta las pruebas del área
           afectada con el agente test-runner, si existe, y conserva el
           resultado para la verificación.
         - Al ejecutar pruebas, filtra al escenario o al área y muestra solo
           el resumen y los fallos.
     archive:
       guidance:
         - Antes de archivar, aplica la sección "Entrega" de
           .ai/project/development.md; si tras verificar no se ofrecieron
           los revisores, ofrécelos ahora.
   ```

   Estas claves son la única fuente del orden de pruebas primero: OpenSpec
   entrega `rules` al generar cada artefacto y `operations` al ejecutar apply
   y archive. `verify` no admite guía propia; lo que se hace tras verificar
   está en la sección "Entrega" de `.ai/project/development.md`. Comprueba en
   la documentación vigente de OpenSpec que `rules` y `operations` siguen
   admitiendo estas claves antes de escribirlas. Si el esquema elegido no es
   `spec-driven`, ajusta los nombres de artefacto a los que declare.

6. Revisa todos los archivos generados antes de versionarlos: `openspec/`, las
   skills de `.claude/skills/openspec-*` y `.agents/skills/` y los marcadores
   internos que deje (`.agents/skills/.openspec-target`). Comprueba también si ha modificado `AGENTS.md`; si añade
   bloques, resuelve las duplicidades ajustando el texto de la plantilla, no
   el bloque gestionado por OpenSpec. Si ha creado un `CLAUDE.md`, indícalo
   en el informe: el único punto de entrada es `AGENTS.md`.

## Registrar la decisión

Actualiza la fila `Especificaciones` de la ficha de `AGENTS.md` con uno de
estos valores:

- `OpenSpec <versión>` cuando esté inicializado. La ruta siempre es
  `openspec/`, así que no la repitas en la ficha.
- `No se usa` cuando el usuario lo haya descartado.
- `[POR DEFINIR]` mientras la decisión siga pendiente.

Cuando quede inicializado, añade a la tabla "Entorno local" de
`.ai/project/development.md`, si no está, la fila `CLI de OpenSpec` con el
comando de instalación de la versión registrada
(`npm install -g @fission-ai/openspec@<versión>`), la versión mínima de
Node.js y la nota de que las skills están versionadas en
`.claude/skills/openspec-*` y se actualizan con `openspec update` en el
proyecto. Así, quien clone el repositorio sabe qué instalar.

## Comprobación final

1. Comprueba que `openspec/` y su configuración existen, que
   `openspec --version` responde y que la versión registrada coincide con la
   instalada.
2. Comprueba que existen las skills `.claude/skills/openspec-*` en el
   proyecto y que esta ejecución no ha creado skills de OpenSpec en
   `~/.agents/skills/` ni en `~/.claude/skills/`.
3. Comprueba que `openspec/config.yaml` es YAML válido y conserva `context`,
   `rules` y `operations` con sus entradas `apply` y `archive`.
4. Revisa que la ficha de `AGENTS.md` no contradiga el estado real.
5. Revisa el diff para detectar archivos generados fuera de lo esperado.

Al terminar, informa de lo siguiente. Si llegas desde `setup-project-context`,
añádelo a su informe, con O1 como fila adicional de la tabla del guion:

- Una tabla con las filas P9 y O1 y las columnas `Pregunta`, `Respuesta`
  y `Estado`, marcando `No planteada` las que este procedimiento no requirió.
- La decisión del usuario y dónde ha quedado registrada.
- Versión de la CLI encontrada o instalada, y comandos ejecutados.
- Dónde han quedado las skills, y si había skills de OpenSpec en el perfil
  del usuario.
- Archivos generados o modificados, y los que quedan pendientes de revisar.
- Comprobaciones ejecutadas y limitaciones.
