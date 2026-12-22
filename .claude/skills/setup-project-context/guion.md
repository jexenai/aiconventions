# Fases 2 y 3: propuestas y guion de preguntas

Anexo de [setup-project-context](SKILL.md). Las preguntas se plantean con
el [mecanismo de preguntas](SKILL.md#mecanismo-de-preguntas): una llamada a
`AskUserQuestion` por ronda, sin omitir, fusionar, reescribir ni añadir
preguntas.

## Fase 2: preparar las propuestas

Sin editar todavía, prepara para cada pregunta del guion sus opciones:

1. **Primera opción:** el valor actual de la ficha si no es `[POR DEFINIR]`;
   si lo es, el valor deducido de la evidencia. Añade `(Recomendado)` a la
   etiqueta solo si lo respalda una fuente del repositorio o de
   `docs/stack.yaml`, y cita esa fuente en la descripción de la opción.
2. **Alternativas:** las que aporte la evidencia, como una versión distinta en
   el manifiesto o las `bridgeOptions` del stack. No inventes alternativas
   para completar el número de opciones.
3. **Última opción:** `Dejar pendiente`, y además `No aplica` en las preguntas
   que lo admitan.

Cada pregunta tiene entre dos y cuatro opciones. Si la evidencia aporta más
alternativas, conserva las que tengan fuente más directa y cita las demás en
la descripción de la primera opción. Si no hay ninguna propuesta con
evidencia, la primera opción es `Sin evidencia: indícalo tú`, cuya
descripción remite a escribir el valor propio.

Clasifica también los demás `[POR DEFINIR]` de `architecture.md` y
`development.md`, que no tienen pregunta propia:

- **Demostrable:** se completa en la fase 4 con una fuente verificable.
- **No aplicable:** se sustituye por `No aplica` y una razón breve únicamente
  cuando la ausencia pueda demostrarse.
- **Pendiente:** conserva el marcador y explica en el informe qué evidencia o
  decisión falta.

## Fase 3: preguntar con el guion

Son siempre estas nueve preguntas, en este orden y en estas tres rondas. En
Laravel se añade [A1](#preguntas-condicionales) tras la ronda 2.

### Ronda 1: ficha

| Id  | Cabecera    | Pregunta                                            | Opciones                                                                                                                                                                                                                                                     |
| --- | ----------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| P1  | Propósito   | ¿Cuál es el propósito principal del proyecto?       | Propuesta deducida del README o del código · Dejar pendiente                                                                                                                                                                                                 |
| P2  | Tecnologías | ¿Qué tecnologías y versiones usa el proyecto?       | Declaradas en `context.declared` · Las del manifiesto, si difieren · Dejar pendiente                                                                                                                                                                         |
| P3  | Código      | ¿Dónde está el código de aplicación?                | Ruta de `context.conventions.paths.code` si existe · Ruta observada, si difiere · Dejar pendiente                                                                                                                                                            |
| P4  | Vistas      | ¿Qué tecnología renderiza las vistas y dónde viven? | Con `context.ui`: la declarada con su `bridge` o, si está sin fijar, una opción por cada `bridgeOptions` · El puente observado, si la fase 1 detectó que no coincide · Dejar pendiente. Sin `context.ui`: vistas del framework · No aplica · Dejar pendiente |

### Ronda 2: ejecución

| Id  | Cabecera   | Pregunta                                              | Opciones                                                                                                                                     |
| --- | ---------- | ----------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| P5  | Arranque   | ¿Con qué comandos se arranca el proyecto en local?    | Comandos respaldados por scripts, wrapper o CI, uno por parte si hay varias · Dejar pendiente                                                |
| P6  | Pruebas    | ¿Con qué comandos se ejecutan las pruebas habituales? | Comandos respaldados por scripts, wrapper o CI, uno por parte si hay varias · Dejar pendiente                                                |
| P7  | Base datos | ¿Qué base de datos usa el proyecto?                   | Declarada en `context.database`, por entorno si la declara así · La de la configuración, si difiere · No aplica · Dejar pendiente            |
| P8  | Diseño     | ¿Qué sistema de diseño consume el proyecto por MCP?   | Con `context.mcp`: una sola opción con todos sus servidores y su propósito · Dejar pendiente. Sin `context.mcp`: No se usa · Dejar pendiente |

### Ronda 3: OpenSpec

| Id  | Cabecera | Pregunta                                                   | Opciones  |
| --- | -------- | ---------------------------------------------------------- | --------- |
| P9  | OpenSpec | ¿El proyecto va a usar OpenSpec para las especificaciones? | Ver abajo |

Opciones de P9 según el estado:

- **`openspec/` existe:** `Registrar OpenSpec <versión> (Recomendado)` ·
  `Dejar pendiente`.
- **No existe:** `Sí, instalarlo ahora` · `No se usa` · `Decidir más tarde`.
  Ninguna lleva `(Recomendado)`: es una decisión de equipo.

## Preguntas condicionales

Se plantean solo cuando se da su condición, cada una en una ronda propia y
en el momento que indica su fase, con el mismo mecanismo que las demás.
Ninguna opción lleva `(Recomendado)`.

| Id  | Cuándo                                                                                                                         | Cabecera | Pregunta                                                                                  | Opciones                                               |
| --- | ------------------------------------------------------------------------------------------------------------------------------ | -------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| A1 | Tras la ronda 2: P2 incluye Laravel | Acceso | ¿Qué autenticación usa la aplicación? | La declarada en `context.auth` (por ejemplo, `SSO corporativo (JWT)`) · `Sesión de Laravel` · `Sanctum`, solo si P4 indica API REST · `Dejar pendiente` |
| C1  | Fase 0: la herramienta deniega el commit inicial o el de la plantilla                                                          | Commit   | La herramienta ha denegado el commit de la fase 0. ¿Lo creo con tu autorización?          | `Crear el commit` · `Seguir sin commit`                |
| S1  | Fase 6: algún comando de pruebas, lint o análisis queda pendiente porque falta la herramienta, o una parte no tiene `test` (P6) | Pruebas  | Faltan herramientas de pruebas en `<partes>`. ¿Las preparo ahora con `setup-testing`?     | `Sí, ejecutar setup-testing` · `Más tarde`             |

En A1, la descripción de la opción declarada cita `docs/stack.yaml`, y la de
la que ya esté implementada en el repositorio lo indica. Si `context.auth` no
existe, omite esa opción.

En la descripción de `Crear el commit`, indica el mensaje, cuántos
ficheros incluye y el motivo de la denegación si la herramienta lo dio. En la
de `Sí, ejecutar setup-testing`, indica qué falta en cada parte y que
`setup-testing` preguntará qué preparar y pedirá confirmación antes de
instalar nada.

## Respuestas ausentes

Si una ronda no obtiene respuesta porque la herramienta no está disponible, la
ejecución no es interactiva o el usuario la rechaza, no vuelvas a preguntar ni
preguntes en texto. Para cada pregunta de esa ronda:

- Aplica la primera opción solo si lleva `(Recomendado)`, e indícalo en el
  informe como "sin confirmar".
- En los demás casos, y siempre en P4 cuando el `bridge` esté sin fijar y en
  P9, conserva `[POR DEFINIR]`.
- En A1, documenta `context.auth` como "sin confirmar"; si no existe,
  conserva `[POR DEFINIR]`.
- En C1, sigue sin commit; en S1, no ejecutes `setup-testing` y deja
  pendiente lo que faltaba.

Continúa con la ronda siguiente.
