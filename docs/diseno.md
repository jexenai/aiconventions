# Diseño de la plantilla

Este documento es para quien mantiene o amplía la plantilla. Explica por qué
cada pieza está donde está. Cómo se usa está en el [README](../README.md).
Los agentes no lo leen durante su trabajo.

## Principios

- **Carga bajo demanda.** De lo que aporta el proyecto, solo `AGENTS.md` y
  las descripciones de los subagentes y de las skills que el modelo puede
  invocar están siempre en contexto. La
  memoria automática de Claude Code está desactivada en
  `.claude/settings.json` para que todo el equipo trabaje con las mismas
  instrucciones. El resto se lee cuando la tarea lo necesita: documentos enlazados desde la tabla
  "Contexto necesario", reglas por ruta y skills.
- **Una sola fuente por pauta.** Cada dato o decisión vive en un único sitio;
  los demás enlazan. Las fuentes de referencia son:

  | Tema | Fuente única |
  | ---- | ------------ |
  | Datos mínimos del proyecto | Ficha de `AGENTS.md` |
  | Comandos, base de datos de pruebas, convenciones propias y API | `.ai/project/development.md` |
  | Cuándo ofrecer los revisores y qué hacer con sus hallazgos | Sección "Entrega" de `development.md` |
  | Cuándo delegar en `test-runner` | Sección "Comandos" de `development.md` |
  | Comandos que ejecuta `test-runner` (derivados de "Comandos") | Bloque generado en `.claude/agents/test-runner.md` |
  | Orden de pruebas primero | `rules` y `operations` de `openspec/config.yaml` |
  | Pautas generales de código, seguridad y pruebas | `.claude/rules/` |
  | Tecnologías y versiones del estándar | `templates/*.yaml` |

- **Controles que no dependen del modelo.** Lo que no debe ocurrir nunca va
  en `.claude/settings.json` o en un hook, no solo en texto.
  Las reglas de `Bash(…)` no cubren la herramienta PowerShell que Claude
  Code ofrece en Windows: cada regla `ask` se declara para las dos, y
  también los `allow` del commit de la fase 0. Esos permisos (`git init`,
  `git add`, `git commit`) solo existen para la fase 0 del setup, que los
  retira al terminar y pasa `git commit` a `ask`. Sin esa regla, en modo
  automático «no hagas commits sin petición» dependería del texto y del
  clasificador. No la pongas ya en la plantilla: `ask` prevalece sobre
  `allow` y el commit de la fase 0 pediría confirmación.
  Los hooks de los agentes llevan `onFailure: block` (Claude Code 2.1.295):
  sin él, un hook que falla o no se encuentra deja pasar el comando.

## Skills y agentes

- Una **skill** define un procedimiento reutilizable y es la opción normal para
  tareas como preparar contexto o crear un commit.
- Un **agente** aporta un contexto aislado, herramientas o permisos propios.
  Úsalo solo cuando ese aislamiento, especialización o paralelismo aporte valor.
- La conversación principal invoca la skill o delega en el agente. Una skill
  puede solicitar delegación cuando su procedimiento lo necesite, pero no debe
  hacerlo por defecto para tareas breves y dependientes del contexto actual.
- El commit se ejecuta directamente mediante su skill. No necesita un agente
  intermedio y nunca debe lanzarse automáticamente sin petición del usuario.
- Las skills de setup solo se ejecutan al invocarlas: lo fija
  `disable-model-invocation` en su `SKILL.md`.
- Los procedimientos propios de la plantilla son skills nativas de Claude
  Code: cada uno vive entero en su carpeta de `.claude/skills/`, con sus
  plantillas al lado si las tiene (`liberar-version`). No hay una fuente
  aparte con adaptadores: la plantilla solo se dirige a Claude Code (usa
  `AskUserQuestion`, hooks, reglas por ruta y subagentes), y mantener dos
  copias enlazadas no aportaba nada. `.claude/skills/README.md` es el
  catálogo que enlaza `AGENTS.md`.
- Las skills `openspec-*` no se versionan en la plantilla: las genera
  OpenSpec al instalarlo y así corresponden a su versión. Desde la 2.0
  sustituyen a los comandos `/opsx:*`. `setup-openspec` activa `verify`, que
  no está en el perfil por defecto. OpenSpec guarda esa elección en la
  configuración de cada usuario y `openspec update` borra del proyecto las
  skills que no estén en ella; por eso `development.md` tiene una
  alternativa para cuando falte.
- La configuración que se escribe en `openspec/config.yaml` es un fichero de
  la skill (`setup-openspec/config.yaml`) que se copia, no un bloque de su
  texto: no ocupa contexto ni depende de que el modelo lo transcriba bien. La única skill
  propia ligada a OpenSpec es `/leer-requisitos`, que por eso tiene su
  fila en la tabla de retirada del setup. Como crea cambios de OpenSpec,
  solo se ejecuta al invocarla (`disable-model-invocation`).
- Solo tres procedimientos pueden instalar, y siempre con confirmación en el
  momento: `setup-openspec` (OpenSpec), `setup-testing` (herramientas de
  pruebas y análisis, como dependencias de desarrollo) y `liberar-version`
  (VitePress, `medium-zoom` y el navegador de Playwright, la primera vez que
  se genera el manual). El resto de la plantilla prohíbe instalar.
- `setup-testing` elige las herramientas en su propia tabla, no en
  `templates/`, hasta que se decida cómo declarar el estándar de pruebas en
  las plantillas. Las versiones las toma de la documentación oficial,
  compatibles con el manifiesto. Sus pruebas semilla dejan una prueba
  real de cada tipo que sirve de ejemplo para las siguientes.

### Revisores

- La `description` de cada agente está siempre en el contexto, así que es
  breve (unas 30 palabras) y remite a la "Entrega" de `development.md` para
  saber cuándo ofrecerlo. No repitas esa política en otro sitio: la guía de
  archive de `openspec/config.yaml` también remite a ella.
- En un cambio de OpenSpec leen las especificaciones delta: cada escenario
  debe tener una prueba que lo nombre y compruebe su *Then*. Un escenario sin
  prueba es un hallazgo ALTO.
- No ejecutan pruebas: las ejecuta la conversación principal, que conoce la
  "Base de datos de pruebas", y les pasa el resultado sobre el mismo árbol.
  Así ningún revisor reinicia una base de datos y varios en paralelo no se
  pisan.
- Lo que pueden ejecutar no depende del prompt: un hook `PreToolUse` en su
  frontmatter (`.claude/hooks/revisor-solo-lectura.sh`) solo deja pasar
  lecturas de Git, comprobaciones estáticas (compilación, formato en modo
  comprobación, lint, tipos, análisis) y auditorías de dependencias, y
  bloquea todo lo demás, incluido lo que no reconoce. Si el proyecto usa
  otro comando de comprobación, añádelo a la lista del script. Necesita
  `bash` (en Windows, Git Bash).
  Las listas son cerradas a propósito: `npm audit` pasa pero `npm audit fix`
  no, `tsc` solo con `--noEmit` y `-p`, y `npx` solo ejecuta lo que ya está
  en `node_modules` (o con `--no-install`), porque si no descargaría el
  paquete. Los scripts de `npm run` y `composer` admitidos son los que
  declaran `templates/*.yaml` y `setup-testing`; al añadir un comando de
  comprobación a una plantilla, añádelo también al hook.
- Su bloque «Además de las reglas» solo contiene lo que las reglas no
  cubren (concurrencia, flujos con estado, entrada peligrosa, escenarios).
  La arquitectura y las convenciones las comprueban leyendo las reglas: no
  las repitas en los revisores. De estilo, formato y legibilidad no
  informan: un revisor siempre encuentra algo, y corregirlo todo añade
  cambios que no arreglan nada.
- Usan las reglas de `.claude/rules/` como lista de comprobación. Algunos
  leen además una skill cuando el alcance lo requiere: `java-reviewer`,
  `jpa-patterns`; `react-reviewer`, `frontend-a11y`; `java-reviewer` y
  `php-reviewer`, `api-design` si se tocan controladores de la API; y
  `security-reviewer`, la de seguridad del stack y `apache-spa`.

### Ejecutor de pruebas

- Un único `test-runner` para todos los stacks. Lo que cambia entre stacks
  son los comandos, no el trabajo: la plantilla lo trae genérico, con un
  bloque de comandos vacío, y el setup lo especializa.
- Usa `haiku`, que no debe interpretar una tabla con huecos, filas
  compartidas o comandos que corrigen. Por eso el criterio va en
  [Generar los comandos de test-runner](../.claude/skills/regenerar-test-runner/SKILL.md),
  que aplica un modelo capaz con el usuario delante: elige solo comandos de
  lectura, compila sin pruebas, separa unitarias e integración, marca las
  inclusiones, incorpora el "Entorno local" y bloquea las filas con base de
  datos sin confirmar. El agente solo ejecuta las filas del bloque.
- La fuente sigue siendo la tabla "Comandos" de `development.md`, que usa
  también la conversación principal. El bloque es derivado: lo regeneran
  `setup-project-context`, `setup-testing`, `/regenerar-test-runner` y cualquier tarea que cambie la
  tabla, la "Base de datos de pruebas" o el "Entorno local".
- El bloque y sus permisos los escribe
  `scripts/generar-test-runner.sh` de la skill `regenerar-test-runner`, con las filas
  que decide el modelo: comprueba su forma, rechaza los comandos que
  escriben ficheros y sincroniza `permissions.allow` (quita las reglas de
  las filas anteriores y añade las nuevas), para que el agente no dependa de
  confirmaciones al ejecutarse en segundo plano. Las añade como `Bash(…)` y
  como `PowerShell(…)`: el agente declara las dos herramientas y una regla
  de una no cubre la otra.
- Ejecuta pruebas, así que no lleva el hook de los revisores, sino el suyo
  (`.claude/hooks/test-runner-solo-bloque.sh`): solo deja pasar los
  comandos del bloque generado, escritos igual, y bloquea las filas
  marcadas «no ejecutar». Así, que no instale, no arregle ni lance una
  migración no depende de que un modelo pequeño obedezca su prompt. Los dos
  hooks comparten la lectura del comando en `leer-comando.sh`, y el de
  `test-runner` lee las celdas del bloque con `.claude/lib/celdas.sh`, el mismo fichero
  que usa `generar-test-runner.sh` al escribirlo: así no pueden leerlas de
  forma distinta. Su valor está en no llenar el contexto principal con la salida
  de la suite.

### Skills de código

Detalle y ejemplos que no caben en las reglas, en las que se basan sin
repetirlas. Solo recogen decisiones de la casa y ejemplos con sus nombres: lo
que un modelo actual ya sabe del framework (códigos HTTP, buenas prácticas
de Testing Library o de WCAG) no se repite. Hay dos grupos, según qué marca
el momento de usarlas (el mismo criterio que en las reglas):

- **Por tipo de fichero**, con `paths:` en su cabecera: `springboot-tdd`,
  `laravel-tdd` y `react-testing` (ficheros de prueba), `e2e-testing`
  (`tests/e2e/` y la configuración de Playwright), `jpa-patterns`
  (`models/`, `repositories/` y migraciones), `openapi-mapstruct`
  (`mappers/`) y `laravel-patterns` (`app/Actions`, `app/Validator` y
  `app/Models`). Claude Code no las carga al arrancar: al leer, crear o
  editar un fichero que coincide, registra su descripción y el modelo
  decide invocarla. Se comprobó con una skill de sonda: Opus y Sonnet la
  invocaron solos al escribir una prueba; Haiku, no. Por eso no llevan
  `disable-model-invocation` (con él, `paths` no tendría efecto para el
  modelo) y las reglas ya no dicen «léela antes de…». Hasta que se toca un
  fichero que coincide, tampoco están disponibles como `/comando`.
- **Por acción**, con `disable-model-invocation: true`: `api-design` al
  crear o cambiar un endpoint, `springboot-security` y `laravel-security`
  al cambiar la seguridad o la autenticación, `frontend-a11y` antes de
  crear o cambiar un formulario o un componente interactivo y
  `contract-first` antes de cambiar el contrato de la API y `apache-spa` al
  publicar la SPA en Apache, añadir carga diferida o un origen externo.
  Ningún fichero delata ese momento, así que una línea de la regla indica
  leerlas. La lectura funciona aunque la skill no sea invocable por el
  modelo, y el programador puede invocarlas (`/api-design`).

Los revisores leen las suyas con Read si el alcance lo requiere, sea cual
sea su grupo.

### Manual de usuario

`liberar-version` genera y mantiene el manual de usuario. Decisiones:

- **Una versión liberada es un tag en un commit que ya contiene su manual.**
  Git no avisa al crear un tag y un manual generado después quedaría fuera
  de él, así que la skill es la que crea el tag, tras la revisión del
  usuario. Los tags se pueden seguir creando a mano: la skill documenta
  después el último tag si el código no ha cambiado desde él, o recoge sus
  cambios en la siguiente versión. No hay hook que bloquee `git tag`.
- **Una sola versión del manual, la última.** Las aplicaciones web solo
  tienen una versión en uso; el historial queda en los tags y en
  `novedades.md`.
- **VitePress, publicado con la aplicación en `/manual/`.** El build de la
  aplicación encadena el del manual dentro de su carpeta de salida, así que
  se despliega sin pasos extra. Es contenido estático: lo ve quien llegue al
  servidor, igual que la aplicación.
- **El texto lo redacta Claude y lo edita el usuario.** En cada versión solo
  se tocan los párrafos afectados por cambios visibles, para no pisar sus
  ediciones. El orden sale de la interfaz (menú y recorrido de cada
  pantalla) y el contenido de las especificaciones; si discrepan, manda lo
  implementado.
- **Capturas deterministas.** Playwright contra un build de la aplicación
  servido aparte (el servidor de desarrollo compila al vuelo y las capturas
  en paralelo fallan), con la API simulada con datos ficticios, la sesión
  fijada por perfil y los elementos de desarrollo ocultos. Se versionan en
  `docs/manual/img/`; el HTML no.
- **El estilo es el de la aplicación de cada proyecto.** La plantilla de
  `custom.css` lleva valores neutros; la skill los sustituye por los tokens
  de la aplicación (o del servidor MCP de sistema de diseño) y comprueba el
  resultado en claro, oscuro y móvil.

## Reglas de código

| Regla | Se carga al leer, crear o editar |
| ----- | ---------------- |
| `comun/estilo-codigo.md` | Cualquier fichero de código de los stacks (`.java`, `.php`, `.js`, `.jsx`, `.ts`, `.tsx`) |
| `comun/seguridad.md` | Solo backend: `.java`, `.php` y `.sql` |
| `comun/organizacion-backend.md` | Solo backend: `.java` y `.php`. Casos de uso y validadores; se separó de `estilo-codigo.md` para no cargarla con React |
| `comun/pruebas.md` y `<lenguaje>/pruebas.md` | Solo ficheros de prueba: `tests/**/*.php`, `phpunit.xml`, `src/test/**/*.java`, `*.test.*`, `*.spec.*` y `__tests__/`. La configuración de Vitest, Playwright o Vite solo carga `react/pruebas.md` |
| `<lenguaje>/estilo-codigo.md`, `patrones.md` y `seguridad.md` | Cualquier fichero de su lenguaje (`java/seguridad.md` también `application*.yml`/`.properties`) |
| `java/datos.md` | Solo los paquetes donde se mapea o podría mapearse a mano: `mappers`, `controllers`, `actions`, `validator` y `models` |
| `java/oracle.md` | Solo `models`, `repositories`, `.sql`, `db/migration/` y `db/changelog/` |
| `php/oracle.md` | Cualquier `.php` y `.sql`. El setup retira las dos de Oracle si la base de datos no lo es |
| `java/despliegue.md` | Solo `pom.xml`, `build.gradle`, `weblogic.xml`, `jboss-deployment-structure.xml`, la clase `*Application` y `application*.yml` |
| `react/dependencias.md` | Solo `package.json`, `.npmrc` y `vite.config.*`. Versiones mínimas con su fecha de revisión: caducan, así que van aparte de las reglas que se cargan con cualquier componente. Las de Java, en «Dependencias» de `springboot-security` |
| `inertia/patrones.md` | Páginas, componentes de entidad y layouts de `resources/js/` (`pages/`, `features/`, `layouts/`), controladores, `HandleInertiaRequests` y `routes/web.php`. El setup la retira si las vistas no usan Inertia |
| `inertia/seguridad.md` | Controladores y `HandleInertiaRequests` |
| `inertia/pruebas.md` | Pruebas PHP de `tests/` |

- Cada regla declara `paths:` en su cabecera, así que Claude Code solo la
  carga al leer, crear o editar un fichero que coincide: una tarea sin código no las carga, y
  un proyecto Java no carga las de PHP ni React aunque estén copiadas.
- Que la regla y la skill por tipo de fichero actúan ya sobre el primer
  fichero creado, sin leer antes otro del mismo tipo, se comprobó con una
  sonda en Claude Code 2.1.285. Por eso `development.md` y `setup-testing`
  ya no piden leer antes un fichero vecino ni las reglas. Es lo que más
  importa en una aplicación nueva, donde casi todo se crea desde cero. Si
  una versión posterior cambia la carga, repite la sonda: una regla que
  pida una marca inconfundible (por ejemplo, el comentario
  `// sonda-regla` en la primera línea) y una sesión nueva que cree el
  primer fichero de ese tipo sin leer nada antes. Si ese primer `Write`
  no lleva la marca, recupera la lectura previa de las reglas en
  `setup-testing` y en `development.md`.
- Elige la herramienta según lo que marca el momento. Si lo marca un tipo de
  fichero (una prueba, el `pom.xml`, una migración), usa una regla con un
  `paths:` preciso. Si lo marca una acción que ningún fichero delata (crear
  un endpoint, cambiar la seguridad, desplegar), usa una skill y una línea en
  la regla que diga «léela antes de…».
- Una regla cargada no se descarga hasta que termina la sesión o se compacta
  la conversación. Con Inertia, controlador y página forman un mismo
  contrato: trabájalos en la misma sesión aunque el cambio sea grande.
- No añadas a `.claude/rules/` ficheros sin `paths:`, tampoco un README:
  Claude Code los cargaría en todas las sesiones.
- Las de `comun/` no se repiten en las de cada lenguaje, que solo añaden lo
  propio de su tecnología. Qué es un caso de uso y un validador, cómo se
  nombran y qué hace cada uno está solo en `comun/organizacion-backend.md`; los
  `patrones.md` de cada stack añaden la carpeta, las anotaciones y el
  acceso a datos. La política de avisos de Sonar también vive ahí, porque
  es la única regla que se carga con cualquier código. Cuando una regla de variante contradice a otra
  (Inertia frente a los datos por API de `react/patrones.md`), lo declara al
  principio y la otra remite a ella con la salvedad «si existe».
- `java/datos.md` y `java/oracle.md` se acotan por paquete y dependen de
  la estructura de `java/patrones.md`. Si un proyecto usa otros paquetes
  (convenciones propias de `development.md`), ajusta sus `paths`.
- Son breves a propósito: se cargan cada vez que se toca código. El detalle
  extenso va en skills, que solo se leen cuando hacen falta.

> Aclaración: la regla de React se activa con cualquier `.js`/`.ts`, también
> con los estáticos de un proyecto Spring Boot (`src/main/resources/static/`).
> El coste es pequeño.

## Plantillas de stack y setup

- Cada `templates/*.yaml` declara en `context` lo que el setup propone: las
  tecnologías, la base de datos, las vistas y su puente (`bridge`), las rutas
  y los comandos candidatos. Son la intención del estándar, no la prueba de
  lo implementado: el setup los contrasta con el repositorio.
- Una plantilla por decisión que se toma al crear el proyecto. En Laravel,
  Inertia o API REST condiciona el kit, los scripts, cómo se inicia
  el sistema de diseño y cómo llega el token del SSO, así que son dos
  plantillas (`laravel-inertia` y `laravel-api`) con `bridge` fijado.
  `bridgeOptions` queda para los stacks en los que el puente pueda elegirse
  después de crear el proyecto.
- El setup se ejecuta una sola vez. Repetirlo volvía a plantear preguntas ya
  resueltas; después, el agente completa los `[POR DEFINIR]` con lo que
  averigua en cada tarea, según "Forma de trabajo" de `AGENTS.md`. Lo que
  indica que ya terminó es que falte `Bash(git init)` en
  `permissions.allow`, que se retira al final de la fase 4: si cambias esas
  reglas en la plantilla, ajusta "Estado del setup" de su `SKILL.md`.
- En Laravel la autenticación se pregunta (A1) en lugar de imponer la del
  stack: `context.auth` es la primera opción y `laravel-security` sigue la
  respuesta registrada en `architecture.md`.
- Los servidores MCP no se configuran a mano: cada plantilla declara en
  `context.mcp` los suyos con su configuración completa, y el setup los
  fusiona en `.mcp.json` solo cuando el stack los declara. Así un backend sin
  interfaz no arrastra un catálogo de componentes.
- La plantilla trae las reglas, revisores y skills de todos los stacks, y el
  setup retira lo que el proyecto no usa con
  `.claude/skills/setup-project-context/scripts/retirar-stacks.sh`. Cualquier
  artefacto nuevo que dependa de un stack necesita su entrada en la lista
  `componentes` de ese script, y las referencias a él desde otros ficheros,
  la salvedad «si existe». Si es una parte de un fichero que se conserva,
  rodéala con las marcas `<!-- stack:<marca>:inicio -->` y `:fin`, como
  las secciones de `development.md`.
- El setup es una skill larga y de muchas preguntas, así que es fácil que la
  conversación se compacte a mitad. Tras compactar, Claude Code solo
  conserva los primeros 5.000 tokens de cada skill invocada. Por eso su
  `SKILL.md` es un núcleo breve (límites, orden de fases, mecanismo de
  preguntas) y el detalle de cada fase está en un anexo que se lee al
  empezarla. Lo mecánico (retirar stacks, escribir el bloque de
  `test-runner`, fusionar `.mcp.json`) lo hacen scripts de `scripts/`, que
  usan `node` o, si no hay, `php` para el JSON; sin ninguno de los dos,
  indican la edición que hay que hacer a mano.
