# Fase 4: actualizar los documentos

Anexo de [setup-project-context](SKILL.md). Aplica las respuestas del guion y
la clasificación de la fase 2:

- `AGENTS.md`: ficha del proyecto con las respuestas de P1 a P6 y P8. La
  ficha no tiene fila de base de datos: P7 va a `architecture.md`. La fila
  `Especificaciones` se resuelve en la fase 5.
- `architecture.md`: alcance, componentes, mapa, dominio, decisiones de
  arquitectura y seguridad del sistema, con la persistencia de P7 y, si se
  planteó, la autenticación de A1. Si A1 difiere de `context.auth`, añade
  una fila en "Decisiones de arquitectura" con la diferencia; no edites
  `docs/stack.yaml`.
- `development.md`: comandos de P5 y P6, con una fila por parte si hay
  varias; la base de datos de pruebas, solo con la evidencia de la
  configuración de pruebas (`phpunit.xml`, `.env.testing`,
  `application-test.*`) y sin leer el `.env`; convenciones propias del
  proyecto y decisiones de la sección "API" con evidencia (endpoints
  existentes, manejador de errores, contrato OpenAPI). No copies ahí las pautas generales
  de código, seguridad ni pruebas: están en `.claude/rules/` y este
  procedimiento no las edita. Completa también la sección "Entorno local" con
  lo anotado en la fase 1.
- `.mcp.json` y la sección "Sistema de diseño" de `development.md`: según P8,
  aplicando
  [Materializar los servidores MCP](#materializar-los-servidores-mcp), más abajo.
- `vite.config.*`: solo si el stack declara `context.conventions.formatIgnore`,
  aplicando
  [Excluir la documentación del formateador](#excluir-la-documentación-del-formateador), más abajo.
- `.claude/` y `development.md`: retira lo de los stacks que el proyecto no
  usa, aplicando
  [Retirar los stacks no usados](retirar-stacks.md).
- `.claude/agents/test-runner.md` y `.claude/settings.json`: al final, con
  los documentos ya actualizados, aplica
  [Generar los comandos de test-runner](../regenerar-test-runner/SKILL.md)
  y, después,
  [Retirar los permisos del commit inicial](#retirar-los-permisos-del-commit-inicial).

Mantén cada dato en una única fuente. Enlaza documentos relacionados en lugar
de copiar reglas completas entre ellos.

## Materializar los servidores MCP

Aplica en la fase 4 cuando P8 confirme uno o más servidores de `context.mcp`.
Materializar la configuración no activa nada, porque la aprobación del
servidor es del usuario y la pide su herramienta en la primera sesión
interactiva.

1. Por cada entrada, lee su clave `server`: es el objeto que describe la
   conexión. Si falta, el stack está mal formado; informa del error y no
   inventes la configuración del servidor.
2. Fusiona cada entrada en el `.mcp.json` de la raíz con el script, que lo
   crea si falta, conserva los servidores ya declarados y no sustituye uno
   con el mismo nombre y valores distintos. Pásale `name` y la clave
   `server` convertida a JSON, tal cual:

   ```bash
   bash .claude/skills/setup-project-context/scripts/fusionar-mcp.sh      --nombre dsjex --servidor '{"type":"http","url":"https://dsjex.socialytech.es/mcp/"}'
   ```

3. Lleva al informe lo que devuelva por servidor: `añadido`, `sin cambios`
   o `conflicto` (con los dos valores). Si devuelve `pendiente` (no hay
   `node` ni `php`), haz tú la edición que indica.
4. Si la entrada declara `requires`, comprueba si ese archivo existe. Informa
   de su ausencia sin crearlo: lo genera la herramienta del stack, no este
   procedimiento.
5. Registra en la ficha de `AGENTS.md` el sistema de diseño y el servidor que
   sirve su catálogo, o `No se usa` si esa fue la respuesta a P8.
6. Si la entrada declara `init`, no llames a su herramienta: el servidor aún
   no está aprobado. Añade a la tabla de "Sistema de diseño" de
   `development.md` la fila `Inicio del sistema de diseño`, con la
   herramienta (`init.tool`) y cada punto de `init.adaptation`, que dice cómo
   aplicar su plan en este stack. Así, quien pida después al agente iniciar
   el sistema de diseño sigue el plan adaptado y no el genérico del servidor.

## Excluir la documentación del formateador

Aplica en la fase 4 solo si el stack declara `context.conventions.formatIgnore`.
El kit de Laravel con React formatea con `npm run check` todo el repositorio,
incluidos los Markdown de la plantilla y de OpenSpec, que no siguen su formato
y lo hacen fallar sin que el código tenga ningún defecto. La plantilla no trae
`vite.config.ts`: lo genera el kit al crear el proyecto, por eso el ajuste es
un paso del setup y no un fichero de la plantilla.

1. Lee `file` (`vite.config.ts`). Si no existe, o no tiene la sección `fmt`,
   no lo crees ni lo inventes: informa de que el paso queda pendiente hasta
   que exista el fichero.
2. Añade a la lista `key` (`fmt.ignorePatterns`) los `patterns` que falten,
   sin quitar ni reordenar los existentes. Si el proyecto ya no usa OpenSpec
   o no tiene `docs/`, añade igualmente los patrones: no cuestan nada y
   evitan un fallo si aparecen después.
3. Si el formateador declara otra clave o el fichero usa otro formato que no
   puedes editar con seguridad, no lo modifiques: informa del ajuste manual.
4. Ejecuta `npm run check` si hay `node_modules/` y anota si termina sin
   errores. No ejecutes `npm run check:fix` para resolverlo: reescribiría
   los documentos.

## Retirar los permisos del commit inicial

Aplica siempre al final de la fase 4, aunque la fase 0 no haya creado ningún
commit: que falte `Bash(git init)` es también lo que indica que el setup ya
se ejecutó. La plantilla permite sin preguntar
las órdenes del commit inicial para que la fase 0 no dependa de
confirmaciones. Terminado el setup, esas reglas dejarían cualquier commit
posterior sin confirmación. Quitarlas no basta: en modo automático decide el
clasificador, sin preguntar. Una regla `ask` pregunta también en ese modo.

1. Quita de `permissions.allow` de `.claude/settings.json` estas reglas, si
   están: `Bash(git init)`, `Bash(git add *)`, `Bash(git commit *)`,
   `Bash(xargs -0 git add *)`, `PowerShell(git init)`,
   `PowerShell(git add *)` y `PowerShell(git commit *)`. Quita también
   `Bash(git rm:*)`, que traían versiones anteriores de la plantilla y ya
   no usa nada.
2. Añade a `permissions.ask`, si no están, `Bash(git commit *)` y
   `PowerShell(git commit *)`. No lo hagas antes de este momento: `ask`
   prevalece sobre `allow` y el commit de la fase 0 pediría confirmación.
3. No toques las demás reglas: las lecturas de Git siguen permitidas y
   `git push` sigue pidiendo confirmación.
