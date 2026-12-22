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
  equipo. Lo único que se cambia en ese perfil es la configuración de
  OpenSpec, para [activar verify](#activar-verify). No borres skills del
  perfil del usuario; si encuentras las de OpenSpec allí, indícalo en el
  informe.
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
   1. Aplica [Comprobar la CLI](#comprobar-la-cli) y
      [Activar verify](#activar-verify).
   2. Comprueba que las skills están en el proyecto
      (`.claude/skills/openspec-*`), incluida `openspec-verify-change`. Si
      falta alguna, prepara `openspec init --tools claude --scope project`
      con los flags de [instalar.md](instalar.md), paso 1, para regenerarlas; con
      `openspec/` ya creado, la inicialización conserva
      `openspec/config.yaml`. Compruébalo después comparándolo con una copia
      previa: solo puede haber añadido `skillsScope: project`. Si ha cambiado
      algo más, restáuralo y conserva esa clave.
   3. Si hay algo que instalar o regenerar, plantea O1 solo con esos
      comandos. Si no, no preguntes.
   4. Registra la decisión con la versión de la CLI y termina. Si a su
      `config.yaml` le faltan entradas de `skillsScope`, `rules` u
      `operations` de la [plantilla](config.yaml), indícalas en el informe
      como pendientes sin editarlo.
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
     --inertia pendiente --diseno pendiente --openspec no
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

## Activar verify

El perfil por defecto de OpenSpec (`core`) no instala la skill
`openspec-verify-change`, con la que se comprueba un cambio antes de ofrecer
los revisores y de archivarlo. Los workflows elegidos se guardan en la
configuración personal de OpenSpec, no en el proyecto, así que cada miembro
del equipo los activa una vez en su equipo.

1. Mira la lista `workflows` de `openspec config list`. Si incluye `verify`,
   no cambies nada.
2. Si no, prepara estos comandos, con todos los workflows que ya tenía y
   `verify` al final. Ejecútalos con `bash`, por las comillas:

   ```bash
   openspec config set profile custom
   openspec config set workflows '["propose","explore","apply","update","sync","archive","verify"]'
   ```

3. Se ejecutan solo tras aceptar O1 y antes de inicializar o regenerar las
   skills. Sin CLI instalada todavía, inclúyelos en O1 con la lista del
   ejemplo y contrástala con `openspec config list` después de instalarla.

## Instalar

Lee [instalar.md](instalar.md) y síguelo entero: comandos, O1,
inicialización y configuración. Si la conversación se compacta, vuelve a
leerlo antes de seguir.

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
Node.js, los comandos de [Activar verify](#activar-verify) y la nota de que
las skills están versionadas en `.claude/skills/openspec-*` y se actualizan
con `openspec update` en el proyecto. Avisa ahí de que hay que activar
`verify` antes: `openspec update` borra del proyecto las skills que no estén
en la configuración de quien lo ejecuta. Así, quien clone el repositorio sabe
qué instalar.

## Comprobación final

1. Comprueba que `openspec/` y su configuración existen, que
   `openspec --version` responde y que la versión registrada coincide con la
   instalada.
2. Comprueba que existen las skills `.claude/skills/openspec-*` en el
   proyecto, incluida `openspec-verify-change`, y que esta ejecución no ha creado skills de OpenSpec en
   `~/.agents/skills/` ni en `~/.claude/skills/`.
3. Comprueba que `openspec/config.yaml` es YAML válido y conserva
   `skillsScope: project`, `context`, `rules` y `operations` con sus entradas `apply` y `archive`.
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
