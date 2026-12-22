# Fase 6: comprobación final e informe

Anexo de [setup-project-context](SKILL.md).

1. Busca los marcadores `[POR DEFINIR]` restantes y clasifícalos.
2. Comprueba que los enlaces y rutas locales añadidos existen.
3. Si el stack declara `context.mcp`, comprueba que `.mcp.json` es JSON válido,
   que conserva los servidores previos y que la ficha coincide con él.
4. Si el stack declara `context.conventions.formatIgnore`, comprueba que el
   fichero indicado contiene todos sus `patterns` en la clave `key`, o
   anota por qué el paso queda pendiente.
5. Revisa que no se hayan documentado ejemplos como configuración activa.
6. Contrasta los comandos registrados con scripts, manifiestos o CI, y
   comprueba que el bloque de `test-runner` y las reglas `allow` coinciden
   con ellos y que ninguna fila del bloque escribe ficheros. Comprueba
   también que `allow` ya no contiene las reglas del commit inicial.
7. Comprueba que no queda ningún artefacto de los componentes retirados y
   que ningún fichero de `.claude/` ni `development.md` los cita sin la
   salvedad «si existe». Busca por el nombre de cada carpeta, agente y skill
   retirados.
8. Revisa el diff para detectar datos inventados, duplicaciones y cambios fuera
   del alcance documental.
9. Si se cumple la condición de [S1](guion.md#preguntas-condicionales), plantéala.
   Con `Sí, ejecutar setup-testing`, sigue [setup-testing](../setup-testing/SKILL.md)
   desde su fase 1, con sus propias preguntas y su confirmación antes de
   instalar, y añade su informe a continuación de este. Con `Más tarde` o sin
   respuesta, no lo ejecutes.

Termina siempre con un informe con estas secciones, en este orden:

1. **Guion:** una tabla con una fila por pregunta, de `P1` a `P9`, más `A1`,
   `C1` y `S1`, con las columnas `Pregunta`, `Respuesta` y `Estado` (`Confirmada`,
   `Sin confirmar`, `Pendiente` o `No planteada`). No omitas filas.
2. **Fases:** el estado (primera adopción o sin terminar) y por qué, y una
   tabla con una fila por fase, de 0 a 6, con `Hecha` u `Omitida` y el
   motivo. Una fase solo puede omitirse por un límite de este
   procedimiento.
3. **Documentos:** documentos y secciones completados.
4. **Evidencia:** fuentes utilizadas y datos tomados de `docs/stack.yaml`, con
   sus diferencias respecto al código. Si el puente observado no coincide con
   el declarado, dilo al principio de la sección y recomienda volver a
   generar `docs/stack.yaml` con la plantilla que corresponde (por ejemplo,
   `laravel-inertia` en lugar de `laravel-api`), copiar de nuevo la
   plantilla y ejecutar el setup.
5. **MCP:** servidores añadidos a `.mcp.json` y aviso de que el usuario debe
   aprobarlos; en ejecuciones desatendidas se cargan sin preguntar. Si un
   servidor declara `init`, indica la herramienta que hay que pedir al
   agente tras aprobarlo y que su adaptación quedó en `development.md`.
6. **Stacks:** la tabla que devuelve el script de
   [Retirar los stacks no usados](retirar-stacks.md), con una fila por
   componente. No omitas filas.
7. **Pendientes:** marcadores restantes con su motivo concreto. Indica que
   se completan durante el desarrollo y que el setup no se repite. Si algún
   comando de pruebas, lint o análisis sigue pendiente porque falta la
   herramienta, indica la respuesta a S1. Incluye las filas omitidas del
   bloque de `test-runner` y su motivo.
8. **Comprobaciones:** comprobaciones ejecutadas y limitaciones de la revisión,
   incluida la versión de Claude Code de la fase 1. Si es anterior a 2.1.295
   o no se pudo obtener, recomienda actualizarlo antes de trabajar con la
   plantilla y avisa de que los hooks de los agentes no bloquean si fallan;
   si es anterior a 2.1.277, también de que no cargará `AGENTS.md`. Si hay un
   `CLAUDE.md` en el proyecto o en una carpeta superior, avisa de que
   sustituye a `AGENTS.md`.
   Indica también si la fase 0 creó el repositorio, el commit inicial o el
   de la plantilla (y, si se planteó C1, su respuesta y el resultado), o
   si el proyecto está dentro de otro repositorio, y si la versión del
   intérprete local es inferior a la declarada. Indica que las reglas del
   commit inicial se han retirado de `.claude/settings.json` y que, desde
   ahora, `git commit` pide confirmación, también en modo automático.
