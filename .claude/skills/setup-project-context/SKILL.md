---
name: setup-project-context
description: Analiza un repositorio y completa con evidencia la documentación estable y los campos pendientes de contexto. Úsalo una sola vez, al adoptar la plantilla.
disable-model-invocation: true
---

# Preparar el contexto del proyecto

Utiliza este procedimiento una sola vez, al incorporar la plantilla a un
repositorio. Lo que quede `[POR DEFINIR]` y los cambios posteriores se
completan durante el desarrollo, como indica "Forma de trabajo" de
`AGENTS.md`, no repitiendo el setup.

El resultado debe describir el proyecto real con evidencia suficiente, sin
convertir convenciones habituales ni preferencias del agente en decisiones del
equipo.

El flujo es fijo: comprueba primero el estado del setup y, si procede
ejecutarlo, recorre las fases en orden, sin saltarte ninguna, y plantea
siempre las mismas preguntas del [guion](guion.md) de la misma manera.

## Estado del setup

Decídelo antes de la fase 0, solo leyendo la ficha de `AGENTS.md`, el bloque
de comandos de `.claude/agents/test-runner.md` y `permissions.allow` de
`.claude/settings.json`. La regla `Bash(git init)` viene en la plantilla y se
retira al final de la fase 4, así que su ausencia indica que el setup terminó.

| Estado | Cuándo | Qué hacer |
| ------ | ------ | --------- |
| Ya ejecutado | `allow` no contiene `Bash(git init)` y alguna fila de la ficha tiene valor | No ejecutes el setup: aplica [Si ya se ejecutó](#si-ya-se-ejecutó) |
| Primera adopción | Todas las filas de la ficha valen `[POR DEFINIR]` y el bloque de `test-runner` dice «Sin generar.» | Ejecútalo. La plantilla es una copia sin modificar: la retirada de stacks usa `--primera-adopcion` y retira lo que no esté en Git aunque no haya commit de referencia |
| Sin terminar | En cualquier otro caso: el setup se interrumpió o se rellenó la ficha a mano | Ejecútalo entero. La plantilla puede tener cambios del equipo: la retirada de stacks solo borra lo versionado y sin cambios locales |

Indica el estado en el informe.

### Si ya se ejecutó

No recorras ninguna fase, no hagas preguntas, no edites nada y no crees
commits. Responde brevemente:

1. El setup ya se ejecutó y no se repite.
2. Qué sigue `[POR DEFINIR]` en la ficha, `architecture.md` y
   `development.md`. Se completa durante el desarrollo, cuando una tarea lo
   averigua.
3. Si procede, la skill que resuelve cada pendiente concreto:
   `/setup-testing` (herramientas de pruebas), `/setup-openspec`
   (especificaciones) o `/regenerar-test-runner` (comandos de
   `test-runner`).
4. Para empezar de cero, por ejemplo con otra plantilla de stack, hay que
   copiar de nuevo la plantilla: con la ficha y los permisos originales, el
   setup vuelve a ejecutarse.

## Fases

Este fichero tiene los límites, el orden y lo común a todas las fases. El
detalle de cada fase está en un anexo de esta carpeta: **léelo al empezar la
fase** y síguelo entero. Si la conversación se ha compactado, vuelve a leer
el anexo de la fase en curso antes de seguir: tras compactar solo se
conserva este fichero, no los anexos.

| Fase | Qué hace | Anexo |
| ---- | -------- | ----- |
| 0 | Asegura el repositorio Git y un commit de referencia que incluya la plantilla | [fase-0-git.md](fase-0-git.md) |
| 1 | Recopila evidencia, solo lectura; incluida la versión de Claude Code | [fase-1-evidencia.md](fase-1-evidencia.md) y [stack-declarado.md](stack-declarado.md) |
| 2 | Prepara las propuestas de cada pregunta y clasifica los demás `[POR DEFINIR]` | [guion.md](guion.md) y [stack-declarado.md](stack-declarado.md) |
| 3 | Plantea las nueve preguntas en tres rondas y, con Laravel, A1 | [guion.md](guion.md) |
| 4 | Actualiza los documentos, `.mcp.json` y el formateador; retira los stacks no usados; genera los comandos de `test-runner`; retira los permisos del commit inicial | [fase-4-documentos.md](fase-4-documentos.md), [retirar-stacks.md](retirar-stacks.md) y [regenerar-test-runner](../regenerar-test-runner/SKILL.md) |
| 5 | Registra la decisión sobre OpenSpec | [fase-5-openspec.md](fase-5-openspec.md) |
| 6 | Comprobación final, pregunta S1 si procede e informe | [fase-6-informe.md](fase-6-informe.md) |

Las tareas mecánicas las hacen scripts, que se ejecutan con `bash` desde la
raíz del proyecto: los de `scripts/` retiran los stacks y fusionan
`.mcp.json`, y el de [regenerar-test-runner](../regenerar-test-runner/SKILL.md)
escribe el bloque de `test-runner` con sus permisos. Lo que exige criterio
(qué responde cada pregunta, qué comando va en cada fila) lo decides tú y se
lo pasas. No repitas a mano lo que hace un script; si un script termina con
`pendiente`, haz tú solo la parte que indica.

## Límites

- No instales dependencias, levantes servicios, conectes con bases de datos ni
  accedas a entornos externos para completar la documentación.
- No instales, inicialices, sincronices ni archives OpenSpec desde este
  procedimiento. Si el usuario decide adoptarlo, continúa con
  [setup-openspec](../setup-openspec/SKILL.md) en la fase 5.
- No instales herramientas de pruebas desde este procedimiento. Si el
  usuario decide prepararlas en S1, continúa con
  [setup-testing](../setup-testing/SKILL.md) en la fase 6.
- No modifiques código de aplicación ni configuración funcional salvo que el
  usuario amplíe expresamente el alcance. La única excepción es el ajuste
  del formateador que fija el stack declarado
  ([fase-4-documentos.md](fase-4-documentos.md#excluir-la-documentación-del-formateador)).
  En `AGENTS.md` edita solo su ficha. En `.claude/agents/test-runner.md` y
  `.claude/settings.json`, solo lo que indican
  [regenerar-test-runner](../regenerar-test-runner/SKILL.md) y
  [Retirar los permisos del commit inicial](fase-4-documentos.md#retirar-los-permisos-del-commit-inicial).
- No borres ficheros, salvo los que retira el script de
  [retirar-stacks.md](retirar-stacks.md).
- No llames a las herramientas de los servidores MCP: hasta que el usuario
  los apruebe no están disponibles. Sus pasos de inicio se registran para
  después, como indica
  [Materializar los servidores MCP](fase-4-documentos.md#materializar-los-servidores-mcp).
- No sobrescribas cambios ajenos ni sustituyas datos existentes sin comprobar
  que han quedado obsoletos.
- No reproduzcas secretos ni datos personales encontrados durante la revisión.
- No apruebes servidores MCP, no los arranques ni instales sus dependencias.
  Materializar su configuración no es activarlos.
- No edites `docs/stack.yaml`: lo genera el plugin a partir de la plantilla de
  stack elegida.
- No hagas preguntas fuera del guion, que incluye las
  [preguntas condicionales](guion.md#preguntas-condicionales) A1, C1 y S1. Lo que
  no cubra el guion se resuelve con evidencia o queda pendiente en el informe.
- No hagas commits, salvo el commit inicial o el de la plantilla de la
  [fase 0](fase-0-git.md).
  No configures remotos ni hagas push.

## Mecanismo de preguntas

Plantea siempre las preguntas del guion, en su orden y agrupadas en sus
rondas, aunque el valor ya esté en la ficha o parezca evidente. Cuando un
dato ya esté resuelto, la pregunta sirve de confirmación: su primera opción
es el valor actual. No omitas preguntas, no las fusiones, no cambies su
redacción y no añadas otras.

Haz una llamada a `AskUserQuestion` por ronda, con la cabecera, el texto y
las opciones del guion. Nunca preguntes en texto libre: si la herramienta no
está disponible o el usuario la rechaza, sigue la regla de
[respuestas ausentes](guion.md#respuestas-ausentes).

La opción de escribir un valor propio siempre está disponible: la añade la
herramienta como `Other`.

## Al terminar

Termina siempre con el informe de [fase-6-informe.md](fase-6-informe.md),
con todas sus secciones y en su orden, aunque alguna fase se haya omitido.
