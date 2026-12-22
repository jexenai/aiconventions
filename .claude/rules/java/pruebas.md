---
paths:
  - "**/src/test/**/*.java"
---
# Java: pruebas

JUnit 5, Hamcrest y Mockito.

## Carpetas

Bajo `src/test/java/<paquete raíz>/`, con la misma ruta que el código
probado dentro de cada una:

| Carpeta | Qué se prueba | Cómo |
| ------- | -------------- | ---- |
| `unit` | Caso de uso, validador y mapper | Sin contexto de Spring: `@ExtendWith(MockitoExtension.class)` |
| `integration` | Controlador, permisos del caso de uso, repositorio y consultas | `@WebMvcTest` con los casos de uso simulados y la configuración de seguridad importada; `@SpringJUnitConfig` con el caso de uso real para sus permisos; `@DataJpaTest` contra la base de datos real, solo para métodos personalizados (`@Query` o de nombre derivado) — no se prueban los heredados de `JpaRepository`/`CrudRepository` |
| `e2e` | Flujo completo | `@SpringBootTest(webEnvironment = RANDOM_PORT)`, solo para los flujos críticos |

`unit/actions/convocatorias/CrearConvocatoriaTest`,
`integration/controllers/ConvocatoriasControllerTest`.

## Arquitectura

Si el proyecto tiene ArchUnit, `unit/ArquitecturaTest` comprueba las capas de
`patrones.md` (ejemplo en la skill `springboot-tdd`). Si falla, corrige el
código: no relajes la regla ni añadas excepciones sin confirmarlo con el
usuario.

## Permisos

`@PreAuthorize` solo actúa si Spring crea el caso de uso: ni una prueba
unitaria ni un `@WebMvcTest` con el caso de uso simulado lo comprueban. Cada
caso de uso con una regla de autorización lleva su prueba en `integration`
(`integration/actions/pedidos/CancelarPedidoPermisosTest`), con el caso
denegado y el permitido.

## Aserciones

- Hamcrest (`MatcherAssert.assertThat` y sus *matchers*) para las
  aserciones, siempre que encaje con el tipo de prueba: es más legible y
  compone bien. Conserva las aserciones idiomáticas de MockMvc
  (`status()`, `jsonPath()`) y las comprobaciones especializadas que no
  tengan una alternativa Hamcrest clara.
- Excepciones con `assertThrows` de JUnit y, sobre la excepción capturada,
  un *matcher* de Hamcrest para el mensaje o los datos del caso.

## Convenciones

- Nombre de la prueba: `metodo_condicion_resultado`, por ejemplo
  `crear_conEmailDuplicado_lanzaExcepcion`. En casos de uso y en los
  métodos del validador, cuyo nombre ya expresa la acción, basta
  `condicion_resultado` (`conCodigoDuplicado_lanzaExcepcion`). Si cubre un
  escenario de OpenSpec, su nombre va en `@DisplayName`.
- Dobles en el contexto de Spring con `@MockitoBean` desde Spring Boot 3.4,
  donde `@MockBean` queda obsoleto (se elimina en Spring Boot 4). Con una
  versión anterior a la 3.4, `@MockBean`: `@MockitoBean` aún no existe.
- Código asíncrono con Awaitility, no con `Thread.sleep()`.
- Toda prueba lleva al menos una aserción (de Hamcrest o, con MockMvc, un
  `andExpect`), también las de arranque del contexto (p. ej.
  `assertThat(contexto, notNullValue())`):
  Sonar marca como bloqueante (`java:S2699`) una prueba sin aserciones.
- Cobertura con JaCoCo si está configurado. Su informe XML (con Maven, en la
  fase `verify`) es el que lee Sonar, si el proyecto lo usa.
