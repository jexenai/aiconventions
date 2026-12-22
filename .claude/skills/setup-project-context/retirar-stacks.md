# Retirar los stacks no usados

Anexo de [setup-project-context](SKILL.md). Se aplica en la fase 4 y,
después del setup, cuando se resuelve una respuesta que quedó pendiente.

La plantilla trae reglas, revisores y skills de Claude Code para Spring Boot,
Laravel, React, Inertia y Oracle. Las reglas y las skills no consumen
contexto si no se usan, pero la descripción de cada agente está siempre
cargada y un revisor de otro stack puede acabar propuesto. Las reglas de
Inertia, además, contradicen las de una API REST si se quedan en un proyecto
que no lo usa.

La retirada la hace un script: qué artefactos tiene cada componente, cuándo
se conserva y qué se comprueba antes de borrar están en él, no aquí. Tú solo
le pasas las respuestas del guion.

1. Traduce las respuestas a las opciones del script. Cada una vale `si`,
   `no` o `pendiente`. Solo una respuesta `Confirmada` da `si` o `no`; si
   está `Sin confirmar` o `Pendiente`, pasa `pendiente`.

   | Opción | Pregunta | `si` cuando |
   | ------ | -------- | ----------- |
   | `--java` | P2 | Incluye Java o Spring Boot |
   | `--php` | P2 | Incluye PHP o Laravel |
   | `--react` | P2 o P4 | Alguna incluye React |
   | `--oracle` | P7 | Incluye Oracle en algún entorno |
   | `--inertia` | P4 | Indica Inertia |
   | `--diseno` | P8 | Hay un sistema de diseño (con `No se usa`, `no`) |
   | `--openspec` | P9 | No es `No se usa` (con `No se usa`, `no`; sin respuesta o `Decidir más tarde`, `pendiente`) |

2. Ejecútalo desde la raíz del proyecto:

   ```bash
   bash .claude/skills/setup-project-context/scripts/retirar-stacks.sh \
     --java no --php si --react si --oracle si --inertia si --diseno si \
     --openspec pendiente
   ```

   En la [primera adopción](SKILL.md#estado-del-setup),
   añade `--primera-adopcion`. Con `--simular` muestra lo que haría sin
   borrar nada.

3. Copia su tabla en la sección "Stacks" del informe, tal cual. El script
   conserva y marca `Pendiente` un componente si su condición depende de una
   respuesta sin confirmar o si alguno de sus artefactos versionados tiene
   cambios locales. Fuera de la primera adopción, también si no hay commit
   de referencia o si algún artefacto no está versionado.
4. Si el script lista referencias a lo retirado sin la salvedad «si existe»,
   revísalas: las que remiten a un artefacto retirado como si existiera
   (por ejemplo, la lista de revisores de la "Entrega" de `development.md`)
   corrígelas; el resto, menciónalas en "Comprobaciones".

Después del setup, hazlo solo si el usuario acepta la retirada. Pasa `si` o
`no` en lo que la documentación del proyecto ya confirma y `pendiente` en el
resto, sin `--primera-adopcion`.

También retira de `development.md` las secciones "Sistema de diseño" y
"Pruebas primero con especificaciones" si el proyecto no los usa, para que no
se lean en cada tarea de código.

Los artefactos retirados se recuperan copiándolos de nuevo desde la
plantilla si el proyecto incorpora ese stack, un sistema de diseño u OpenSpec
más adelante.
