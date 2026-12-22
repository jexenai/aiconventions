# Fase 0: asegurar el repositorio Git

Anexo de [setup-project-context](SKILL.md).

Hazla siempre antes de editar nada, una vez comprobado el
[estado del setup](SKILL.md#estado-del-setup). El commit de esta fase es la línea
base que permite revisar y deshacer lo que cambia el setup. Además, si el
setup quedó sin terminar, la retirada de stacks lo necesita para distinguir
la plantilla de los cambios del equipo. En la primera adopción retira sin él.

1. Ejecuta `git rev-parse --show-toplevel` en la raíz del proyecto:
   - Si falla, no hay repositorio: ejecuta `git init` en la raíz del
     proyecto. No cambies la configuración de Git ni la identidad del
     usuario.
   - Si devuelve otra carpeta, el proyecto está dentro de otro repositorio
     (por ejemplo, un monorepo): trabaja sobre ese repositorio y no
     ejecutes `git init`, porque un repositorio anidado lo ocultaría al
     padre. Si ese repositorio no tiene commits, detente e infórmalo: su
     commit inicial abarca más que este proyecto y no lo decide este
     procedimiento.
2. Si el repositorio es el del proyecto y no tiene commits
   (`git rev-parse --verify HEAD` falla), crea el commit inicial con el
   estado actual, antes de cualquier cambio de este procedimiento:
   1. Revisa `git status --short --untracked-files=all` y comprueba que
      `.gitignore` excluye los ficheros de entorno, secretos, dependencias
      descargadas y resultados de compilación que aparezcan.
      Comprueba también que `.gitignore` no excluye ficheros de la plantilla
      que deben versionarse (`.claude/`, `.ai/`, `AGENTS.md` y `.mcp.json`,
      que no lleva secretos y hace llegar el sistema de diseño a todo el
      equipo; el `.gitignore` que genera el framework puede excluir varios,
      como hace el del kit de Laravel con React). Si los excluye, no edites
      `.gitignore`: haz el commit sin ellos e infórmalo en la sección
      "Comprobaciones" del informe, proponiendo retirar esas líneas y
      versionarlos después.
   2. Si algún fichero que se incluiría contiene secretos o datos
      personales, o no está claro si debe versionarse, no hagas el commit:
      detente e infórmalo.
   3. Si no, sigue [commit](../commit/SKILL.md) con el mensaje
      `chore: versiona el estado inicial del proyecto`. Prepara el staging con
      rutas explícitas, tomadas de `git ls-files --others --exclude-standard`
      una vez revisadas, y sin `git add -A` ni `git add .`. Invocar este
      procedimiento autoriza ese commit y ningún otro.
   4. Si la herramienta deniega el commit (permisos, modo automático o
      clasificador de seguridad), no lo reintentes por tu cuenta ni sigas
      sin él: plantea [C1](guion.md#preguntas-condicionales). Con `Crear el
      commit`, repítelo una sola vez con las mismas rutas y el mismo
      mensaje; si vuelve a denegarse, continúa sin commit. Con `Seguir sin
      commit` o sin respuesta, continúa sin él. En ambos casos no hay línea
      base y el informe lo indica en "Comprobaciones". En la primera
      adopción, la retirada de stacks funciona igual. Si estaba sin terminar,
      marca `Pendiente` cada componente que debería retirarse. Un
      hook que falla no es una denegación: sigue lo que indica
      [commit](../commit/SKILL.md).
3. Si el repositorio es el del proyecto y ya tiene commits, comprueba si
   la plantilla está sin versionar: ocurre cuando el generador del framework
   creó el repositorio con su commit antes de copiarla. Sin un commit que la
   incluya, la retirada de stacks no tiene línea base y lo deja todo
   `Pendiente`.
   - Las rutas de la plantilla son `AGENTS.md`, `.ai/`, `.claude/` y
     `docs/stack.yaml`. Si ninguno de sus ficheros está versionado
     (`git ls-files -- AGENTS.md .ai .claude docs/stack.yaml` no devuelve
     nada) y hay alguno sin versionar, crea el commit de la plantilla con el
     mensaje `chore: añade la plantilla de agentes`. Sigue los pasos 2.1
     a 2.4 con dos diferencias. El staging solo incluye los ficheros sin
     versionar de esas rutas, nunca otros cambios del proyecto. Y si ya hay
     algo en el staging (`git diff --cached --quiet` falla), no hagas el
     commit, porque entraría en él: infórmalo en "Comprobaciones" y
     continúa sin commit. Invocar este procedimiento autoriza este commit
     y ningún otro.
   - Si alguno de esos ficheros ya está versionado, no hagas ningún commit:
     los cambios locales se preservan como indica la fase 1, y la retirada
     de stacks marca `Pendiente` lo que no tenga referencia.
4. Si el proyecto está dentro de otro repositorio (paso 1), no hagas ningún
   commit: abarcaría más que este proyecto.
