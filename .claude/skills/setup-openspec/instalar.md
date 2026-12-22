# Instalar e inicializar OpenSpec

Anexo de [setup-openspec](SKILL.md). Se sigue solo cuando el usuario ha
respondido `Sí, instalarlo ahora` a P9.

1. Consulta la documentación oficial vigente para los comandos de instalación
   e inicialización y sus opciones; si la CLI ya está instalada, contrástalos
   con `openspec init --help`. La inicialización necesita, como mínimo, el
   flag que elige solo Claude Code (`--tools claude`) y el que deja las
   skills en el proyecto (`--scope project`).
2. Aplica [Comprobar la CLI](SKILL.md#comprobar-la-cli) y
   [Activar verify](SKILL.md#activar-verify).
3. Prepara los comandos y plantea O1. En su descripción indica los comandos
   exactos (la instalación de la CLI solo si falta), el gestor de paquetes,
   que la CLI se instala de forma global y las skills en el proyecto, que
   activar `verify` cambia la configuración personal de OpenSpec y que
   requiere acceso a red. Si el usuario cancela, aplica el paso 4 de
   [Decidir](SKILL.md#decidir).
4. Si acabas de instalar la CLI, comprueba ahora los flags con
   `openspec init --help`. Si alguno ha cambiado de nombre, vuelve a plantear
   O1 con los comandos corregidos. Si no hay forma de dejar las skills en el
   proyecto, no inicialices: indícalo y deja la instalación pendiente.
5. Ejecuta la inicialización en la raíz de forma no interactiva, porque el
   modo interactivo puede bloquearse en un entorno sin terminal
   (`openspec init --tools claude --scope project --no-animation` en
   OpenSpec 2.x). Comprueba en su salida que las skills han quedado en el
   proyecto: `.claude/skills/openspec-*`, que es lo que lee Claude Code, y la
   copia compartida en `.agents/skills/`. En Windows son copias y no enlaces.
   Si la salida indica que se han instalado en el perfil del usuario
   (`~/.agents/skills/` o `~/.claude/skills/`), no se ha aplicado el ámbito
   del proyecto: detente e infórmalo.
6. Sustituye `openspec/config.yaml`, que la inicialización deja casi todo
   comentado, por la plantilla. Cópiala tal cual, sin reescribirla:

   ```bash
   cp .claude/skills/setup-openspec/config.yaml openspec/config.yaml
   ```

   Si el fichero generado tenía alguna clave activa que la plantilla no
   lleva, añádela. `skillsScope: project` debe quedar: sin ella, un
   `openspec init` sin `--scope` en otro equipo instala las skills en el
   perfil del usuario.

   Las claves `rules` y `operations` son la única fuente del orden de pruebas
   primero: OpenSpec entrega `rules` al generar cada artefacto y `operations`
   al ejecutar apply y archive. `verify` no admite guía propia; lo que se
   hace tras verificar está en la sección "Entrega" de
   `.ai/project/development.md`. Comprueba en la documentación vigente que
   OpenSpec sigue admitiéndolas. Si el esquema elegido no es `spec-driven`,
   ajusta los nombres de artefacto a los que declare.
7. Revisa todos los archivos generados antes de versionarlos: `openspec/`, las
   skills de `.claude/skills/openspec-*` y `.agents/skills/` y los marcadores
   internos que deje (`.agents/skills/.openspec-target`). Comprueba también si
   ha modificado `AGENTS.md`; si añade bloques, resuelve las duplicidades
   ajustando el texto de la plantilla, no el bloque gestionado por OpenSpec.
   Si ha creado un `CLAUDE.md`, indícalo en el informe: el único punto de
   entrada es `AGENTS.md`.
