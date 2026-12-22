---
name: liberar-version
description: Libera una versión para el usuario final. Actualiza el manual de usuario (sitio VitePress en docs/manual con capturas por perfil), registra las novedades y, tras la revisión del usuario, hace el commit y crea el tag. Úsalo solo cuando el usuario pida liberar una versión o generar el manual.
argument-hint: "[versión, opcional; p. ej. v1.2.0]"
disable-model-invocation: true
---

Libera la versión `$ARGUMENTS`. Una versión liberada con esta skill es un
tag de Git en un commit que ya contiene su manual de usuario actualizado.
Los tags también pueden crearse sin la skill; en ese caso no hay manual
para esa versión y la siguiente ejecución de la skill recoge sus cambios.

**Resultado**: `docs/manual/` actualizado (texto, capturas y novedades), un
commit con esos cambios y un tag anotado sobre ese commit.

**Fuera de alcance**: push, despliegue y publicación del manual; cambios en
el código de la aplicación. Si para capturar una pantalla hiciera falta
tocar la aplicación, detente y explícalo.

## 1. Comprobaciones previas

1. Lee los tags existentes con `git tag --sort=-v:refname`. La versión
   anterior es el primero con formato de versión.
2. **Con argumento**, úsalo como versión. Debe seguir el formato de los tags
   existentes (`vMAYOR.MENOR.PARCHE` si no hay ninguno) y ser mayor que la
   versión anterior, o ser ese mismo tag (modo tag existente, punto 4).
3. **Sin argumento**, decide la versión:
   - Si el último tag no tiene entrada en `docs/manual/novedades.md` y
     cumple las condiciones del punto 4, documenta ese tag (se creó a mano y
     le falta el manual).
   - Si no, calcula la siguiente.
   - Sin tags anteriores: `v0.1.0`.
   - Con cambios visibles para el usuario desde la versión anterior (paso
     3): incrementa MENOR y pon PARCHE a 0 (`v1.2.3` → `v1.3.0`).
   - Solo correcciones o cambios internos: incrementa PARCHE
     (`v1.2.3` → `v1.2.4`).
   - MAYOR nunca se incrementa automáticamente: solo si el usuario lo pide.

   Indica al usuario la versión calculada y el motivo; puede cambiarla en
   la revisión del paso 7.
4. Comprueba si el tag ya existe (`git rev-parse -q --verify
   "refs/tags/<versión>"`). Si existe, se trabaja en **modo tag existente**:
   se genera su manual y no se crea, mueve ni borra ningún tag. Solo es
   posible si se cumplen estas tres condiciones; si falla alguna, detente y
   explica por qué:
   - Es el último tag de versión. El manual describe el código actual, no
     el de una versión antigua.
   - `docs/manual/novedades.md` aún no tiene su entrada. Si ya la tiene, ese
     manual ya existe.
   - El código de la aplicación no ha cambiado desde el tag:
     `git diff --quiet <versión> HEAD -- <código de aplicación de la ficha>`.
     Si ha cambiado, el manual describiría cosas que el tag no contiene;
     propón liberar una versión nueva.

   El commit del manual queda después del tag, no dentro de él. Díselo al
   usuario.
5. Lee la ficha de `AGENTS.md`. Con `Capa de vistas: No aplica` no hay
   manual: informa y detente sin crear nada. Si las vistas se sirven con
   Inertia (ficha, `docs/stack.yaml` o `@inertiajs/react` en
   `package.json`), detente también: esa variante está pendiente y sin
   probar. Explica al usuario las diferencias del
   [anexo](pendiente-inertia.md) y no prepares nada.
6. Ejecuta `git status`. Si hay cambios sin confirmar fuera de
   `docs/manual/`, detente: el tag no los incluiría y el manual describiría
   algo distinto de lo liberado. Pregunta si se confirman antes o se dejan
   fuera.
7. Si el proyecto ya tiene manual (`docs/manual/.vitepress/config.mts`),
   comprueba solo lo que cambia de un equipo a otro: las dependencias
   instaladas y el navegador de Playwright (filas 2 y 4 de la tabla de
   [preparacion.md](preparacion.md)). La primera vez, sigue el paso 2.

## 2. Preparación (solo la primera vez)

Si no existe `docs/manual/.vitepress/config.mts`, el proyecto aún no tiene
manual: lee [preparacion.md](preparacion.md) y síguelo entero antes de seguir
con el paso 3. Contiene los requisitos, la instalación (con una única confirmación del
usuario), la configuración de las capturas y el estilo del manual.

## 3. Qué ha cambiado

- **Sin manual previo** (no existe `docs/manual/novedades.md` con
  entradas): redacta el manual completo con las fuentes de la tabla de
  abajo.
- **Con versión anterior** `<previo>` (el último tag, tenga o no manual; en
  modo tag existente, el anterior a ese tag):
  - `git log --oneline <previo>..HEAD`
  - `git diff --stat <previo>..HEAD` sobre el código de aplicación de la
    ficha.
  - Los cambios de OpenSpec archivados en ese intervalo
    (`git diff --name-only --diff-filter=A <previo>..HEAD -- openspec/changes/archive`):
    su `proposal.md` y sus deltas dicen qué cambió para el usuario.
  - Si hay tags intermedios creados sin la skill, el intervalo empieza en
    el último tag que tiene entrada en `novedades.md`, para no perder sus
    cambios.

Cada fuente responde a una pregunta distinta:

| Fuente | Qué aporta | Qué no aporta |
| ------ | ---------- | ------------- |
| Especificaciones de OpenSpec (`openspec list --specs`, `openspec show <id> --type spec`), si el proyecto las usa | Qué hace cada función, sus reglas, permisos por perfil y casos límite | Cómo se ve ni en qué orden la encuentra el usuario: están organizadas por capacidad, no por pantalla |
| Rutas, menú y componentes de la aplicación | Qué pantallas hay, cómo se llega a ellas y qué textos, botones, columnas y avisos muestra cada una | El porqué de las reglas |
| Capturas y e2e | Cómo se ve de verdad y qué recorridos hace el usuario | Todos los casos |

Clasifica cada cambio como **visible para el usuario** (pantalla, campo,
acción o mensaje nuevos o distintos; algo que deja de existir) o
**interno** (refactorización, pruebas, configuración). Solo los visibles
llegan al manual. Comprueba en el código que cada cambio visible está
implementado tal como lo vas a describir.

## 4. Redacción

Escribe para el usuario final, en español de España y en segunda persona.

**El manual sigue lo que el usuario ve, no cómo está especificado.** Las
especificaciones son la fuente de qué hace cada función, pero el orden y
la forma del manual salen de la interfaz:

- **Orden de las páginas**: el de uso. Primero el acceso y la navegación
  general (zonas de la pantalla, menú, cabecera); después las áreas en el
  orden del menú de la aplicación; las de administración, al final. Una
  función que aparece en varias especificaciones se explica una vez, en la
  pantalla donde el usuario la usa.
- **Orden dentro de cada página**: el recorrido visual de la pantalla.
  Primero qué es y cómo se llega; después una captura de la pantalla
  completa y sus zonas de arriba abajo (filtros, listado, acciones);
  después las tareas, cada una con sus pasos en el orden en que el usuario
  pulsa; al final los avisos, mensajes y estados vacíos que puede
  encontrarse.
- **Comprueba cada descripción con la interfaz.** El nombre de un botón,
  una columna o un mensaje sale del código o de la captura, nunca de la
  especificación. Si discrepan, manda lo implementado; anota la
  discrepancia para el resumen del paso 7.

- Una página por área funcional (`docs/manual/<area>.md`), orientada a
  tareas: "Para dar de alta una aplicación, …". Numera los pasos.
- Cuando una pantalla se comporte distinto según el perfil, usa secciones
  `## Perfil <nombre>`. Lo común a todos los perfiles va antes, sin sección.
- Sin jerga técnica: nada de API, endpoints, identificadores de
  especificaciones, nombres de componentes ni variables de entorno. Usa los
  textos que el usuario ve en pantalla, en **negrita**.
- No describas funciones que no estén implementadas ni comportamientos que
  no hayas comprobado.
- Inserta las capturas con texto alternativo descriptivo:
  `![Listado de expedientes con el filtro por estado](./img/expedientes-basico.png)`.
- **Respeta las ediciones del usuario.** Con un tag anterior, modifica solo
  los párrafos afectados por los cambios visibles; no reescribas ni
  reordenes lo demás. Las páginas nuevas sí se redactan completas.
- Si algo deja de existir, elimina su texto y sus capturas.
- Mantén `themeConfig.sidebar` de `docs/manual/.vitepress/config.mts` al
  día con las páginas.

Añade en `docs/manual/novedades.md`, encima de la entrada anterior:

```markdown
## v1.2.0 (20/10/2026)

- Ahora puedes exportar el listado de expedientes a Excel. [Ver cómo](./expedientes#exportar)
- La ficha del expediente muestra su historial de cambios.
```

Usa siempre el encabezado `## <versión> (<dd/mm/aaaa>)`: la skill lo busca
para saber desde qué versión hay manual. Si no hay cambios visibles, escribe
una sola línea: "Mejoras internas sin cambios para el usuario".

## 5. Capturas

1. Añade o ajusta en `capturas.config.ts` una entrada por captura que
   referencie el texto. El nombre del fichero es
   `<pantalla>-<perfil>`, en kebab-case. Rellena `esperar` con un texto
   visible que solo aparezca cuando la pantalla ya pintó sus datos; sin él
   se pueden capturar estados de carga.
2. Ejecuta `npm run manual:capturas`. Si falla, corrige la configuración, no
   la aplicación.
3. Abre con Read **todas** las capturas nuevas o cambiadas (si son muchas,
   al menos una de cada pantalla). Comprueba que sale la pantalla esperada,
   con el perfil correcto, sin elementos de desarrollo, sin errores ni
   estados de carga, que no se corta nada por el borde (si hay contenido
   cortado, ensancha `viewport` en el `playwright.config.ts` de las
   capturas) y que no aparecen datos que parezcan reales ni textos del
   navegador en otro idioma.
4. Borra de `docs/manual/img/` las imágenes que ya no se referencian.

**Anota las anomalías de la aplicación** que veas en las capturas (títulos
de cabecera que no corresponden a la pantalla, contenido que se sale de su
sitio, textos que contradicen la especificación). No las corrijas ni las
reproduzcas en el manual: descríbelas tal como funcionan y pásalas al
resumen del paso 7.

## 6. Comprobación

Ejecuta `npm run manual:build`: VitePress falla con enlaces rotos. Corrige
hasta que pase.

Comprueba que el estilo sigue siendo el de la aplicación: compara los
valores de `.vitepress/theme/custom.css` con sus tokens de origen (los
comentarios dicen cuáles). Si la aplicación los ha cambiado desde la versión
anterior, actualízalos y repite la comprobación visual del apartado
"Estilo de la aplicación" de [preparacion.md](preparacion.md).

## 7. Revisión del usuario

Detente y presenta:

- La versión que se va a liberar y, si la calculaste, por qué. En modo tag
  existente, que no se creará ningún tag.
- Las discrepancias entre especificaciones e interfaz que hayas encontrado y
  las anomalías de la aplicación anotadas en el paso 5.
- Las páginas creadas o modificadas y un resumen de cada cambio.
- La entrada de novedades.
- Cómo revisarlo: `npm run dev` y `/manual/` en el puerto de la aplicación
  (con Vite); si no, `npm run manual:dev` en `http://localhost:5174/manual/`.

Espera la respuesta. Si el usuario edita el texto o pide cambios, aplícalos.
Si afectan a las capturas o al índice, repite los pasos 5 y 6.

## 8. Commit y tag

Solo con la confirmación explícita del usuario:

1. Sigue la skill `commit` con los ficheros de `docs/manual/` y, la primera
   vez, `package.json`, `package-lock.json` y `.gitignore`. Mensaje:
   `docs: actualiza el manual de usuario para <versión>`.
2. Crea el tag anotado sobre ese commit:
   `git tag -a <versión> -m "Versión <versión>"`.
   En modo tag existente, no: termina en el commit.
3. Confirma con `git show --stat <versión>` que el tag apunta al commit del
   manual. En modo tag existente, confirma con `git log --oneline -1` que
   el commit del manual se ha creado.

No hagas push. Indica al usuario el comando para publicarlo
(`git push origin <versión>`, o solo `git push` en modo tag existente) y
recuerda que el build de la aplicación ya incluye el manual: al desplegarla,
queda en `https://<servidor>/manual/`.
