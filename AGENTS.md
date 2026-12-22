# Instrucciones comunes del proyecto

Este es el punto de entrada para los agentes de desarrollo. Las instrucciones
de la plataforma y del usuario tienen prioridad.

## Ficha del proyecto

Datos mínimos para trabajar. Los completa la skill `setup-project-context`
con evidencia del repositorio; no ejecutes literalmente los marcadores. Si
el proyecto tiene varias partes, arranque y pruebas llevan un comando por
parte (`Backend: …` · `Vistas: …`).

| Dato | Valor |
| ---- | ----- |
| Propósito | [POR DEFINIR] |
| Tecnologías y versiones | [POR DEFINIR] |
| Código de aplicación | [POR DEFINIR] |
| Arrancar en local | [POR DEFINIR] |
| Pruebas habituales | [POR DEFINIR] |
| Especificaciones | [POR DEFINIR] |
| Capa de vistas | [POR DEFINIR] |
| Sistema de diseño | [POR DEFINIR] |

## Reglas generales

- Comunícate y redacta documentación en español de España. Conserva los
  identificadores y convenciones existentes en el código.
- No incluyas secretos ni datos personales reales en código, ejemplos o
  salidas. Si detectas una vulnerabilidad crítica o un secreto expuesto,
  detente e infórmalo antes de seguir, sin reproducir su valor: borrarlo del
  fichero no lo revoca ni lo quita del historial.
- En los procedimientos que fijan su propio guion de preguntas, plantea
  exactamente las del guion.
- No hagas commits, pushes, despliegues, publicaciones, migraciones
  destructivas ni cambios sobre sistemas compartidos sin una petición
  explícita para ese entorno. Excepción: para un commit basta con que la
  intención del usuario sea clara, mencione «commit» o lo pida con otras
  palabras («guarda los cambios en git»), según
  [commit](.claude/skills/commit/SKILL.md).
- El setup inicial solo lo lanza el usuario escribiendo
  `/setup-project-context`, porque borra ficheros y puede crear un commit. Si
  lo pide de otra forma («prepara el contexto del proyecto», «ejecuta el
  setup»), indícale ese comando y no sigas los pasos de la skill por tu
  cuenta. Si solo pide completar datos o documentos concretos, haz únicamente
  eso.

## Contexto necesario

Lee solo el documento de la tarea:

| Necesidad | Documento |
| --------- | --------- |
| Entender el proyecto, sus rutas, arquitectura, dominio o seguridad | [.ai/project/architecture.md](.ai/project/architecture.md) |
| Implementar, revisar calidad de código o ejecutar pruebas | [.ai/project/development.md](.ai/project/development.md) |
| Usar un procedimiento reutilizable del proyecto | [.claude/skills/README.md](.claude/skills/README.md) |

Filas de la ficha que cambian la forma de trabajar:

- `Especificaciones`: con `[POR DEFINIR]`, antes de una tarea no trivial
  (salvo los setups, que ya lo incluyen) pregunta si se usará OpenSpec; hasta
  decidirlo, no trabajes con especificaciones. Con `OpenSpec <versión>`, sigue
  su workflow. Para instalarlo, o si `openspec --version` no responde o faltan
  las skills `openspec-*`, sigue
  [setup-openspec](.claude/skills/setup-openspec/SKILL.md). Con `No se usa`, no
  lo propongas salvo que se pida.
- `Capa de vistas`: crea y modifica vistas solo con la tecnología declarada,
  aunque no sea la del framework. `No aplica`: no hay interfaz propia.
- `Sistema de diseño`: si tiene valor, el catálogo lo sirve ese servidor MCP
  y sus reglas de uso están en `development.md`.

No leas toda `.ai/`, todas las especificaciones ni el histórico: amplía el
contexto solo ante una dependencia, un riesgo o una contradicción relevante.

## Forma de trabajo

- El código y la configuración muestran el comportamiento implementado; las
  especificaciones y la petición, el esperado. Si discrepan, señala la
  diferencia y resuélvela con evidencia o pide aclaración cuando afecte al
  resultado.
- Si existe un cambio de OpenSpec inequívocamente relacionado, sigue su
  workflow instalado y consulta únicamente sus artefactos necesarios.
- El setup se ejecuta una sola vez; después, el contexto se completa durante
  el desarrollo. Cuando una tarea demuestre el valor de un `[POR DEFINIR]` de
  la ficha, `architecture.md` o `development.md`, o que un dato registrado ya
  no es cierto, actualízalo en esa misma tarea y dilo al terminar. No busques
  datos ajenos a la tarea ni los supongas; lo que sea decisión del equipo,
  pregúntalo cuando la tarea dependa de ello.
- Si lo averiguado cambia los comandos, regenera los de `test-runner` como
  indica `development.md`. Si confirma un stack que quedó pendiente, propón
  aplicar [retirar-stacks](.claude/skills/setup-project-context/retirar-stacks.md).
- Si al terminar un cambio queda algo estable que el contexto no recoge (un
  término, una capacidad, una decisión o una regla de seguridad), añádelo a
  `architecture.md` o `development.md`. Registra solo lo implementado.
