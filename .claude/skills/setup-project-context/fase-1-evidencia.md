# Fase 1: recopilar evidencia

Anexo de [setup-project-context](SKILL.md). Solo lectura: no edites nada en esta fase.

1. Lee `AGENTS.md`, el `README` principal, `.ai/project/architecture.md` y
   `.ai/project/development.md`. Decide el
   [modo](SKILL.md#modo-primera-adopción-o-repetición) con la ficha de
   `AGENTS.md` y el bloque de comandos de `.claude/agents/test-runner.md`,
   y anótalo para la fase 4 y el informe.
2. Lee `docs/stack.yaml` si existe y aplica la sección
   [Usar el stack declarado](stack-declarado.md).
3. Comprueba si OpenSpec está inicializado buscando `openspec/config.yaml` o
   el directorio `openspec/`, y obtén su versión si lo está.
4. Revisa el estado de Git para distinguir el contenido existente de cambios
   locales que deban preservarse.
5. Obtén un mapa acotado del repositorio, excluyendo dependencias descargadas,
   binarios generados y resultados de compilación.
6. Consulta únicamente las fuentes necesarias para completar cada dato:
   manifiestos, archivos de bloqueo, scripts, configuración, CI, pruebas,
   contenedores, despliegue y documentación vigente.
7. Comprueba que las rutas y comandos citados existen. Distingue claramente
   entre comandos observados y comandos realmente ejecutados.
8. Comprueba la versión de Claude Code con `claude --version`. La plantilla
   necesita la 2.1.277 o superior: es la primera que lee `AGENTS.md` como
   instrucciones del proyecto sin un `CLAUDE.md`, y ya incluye
   `omitClaudeMd` (2.1.271), que declaran los revisores y `test-runner`.
   Con una versión anterior, Claude Code no carga `AGENTS.md` y el agente
   trabaja sin la ficha ni las reglas generales. Comprueba también que no
   hay un `CLAUDE.md` en la raíz del proyecto ni en una carpeta superior
   (un monorepo): si lo hay, Claude Code lo lee en lugar de `AGENTS.md`.
   No actualices la herramienta ni crees o borres ficheros: anota lo
   observado para el informe.
9. Si `context.declared.language` fija una versión, consulta la del intérprete
   instalado (`php -v`, `java -version`, `node -v`). Si es inferior a la
   declarada, anótalo para el informe sin instalar ni cambiar nada. Anota
   también el sistema operativo y la distribución del entorno (por ejemplo,
   Laragon en Windows) para la sección "Entorno local" de `development.md`.
10. Si `context.ui.bridge` está fijado, comprueba que el repositorio usa ese
    puente. En Laravel, `inertiajs/inertia-laravel` en `composer.json` o
    `@inertiajs/react` en `package.json` indican Inertia; `routes/api.php` sin
    ninguno de los dos indica API REST. Si el observado no coincide con el
    declarado, la plantilla elegida no corresponde al proyecto: anótalo para
    P4 y para "Evidencia". Los ajustes que dependen del stack (formateador,
    adaptación del sistema de diseño, reglas que se retiran) serían los de la
    otra plantilla.

Solo ejecuta comprobaciones locales rápidas y sin efectos cuando aporten
evidencia necesaria, como consultar la versión de una herramienta ya
instalada.
