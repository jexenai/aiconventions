---
name: springboot-tdd
description: Pruebas en Spring Boot 3 y 4 con JUnit 5, Hamcrest, Mockito, MockMvc, spring-security-test, Testcontainers y ArchUnit, con ejemplos por capa. Úsala al escribir o corregir pruebas de casos de uso, validadores, controladores o repositorios, o al implementar una funcionalidad con pruebas primero.
paths:
  - "**/src/test/**/*.java"
---

# Pruebas en Spring Boot

Complementa `.claude/rules/java/pruebas.md`, que fija herramientas, carpetas
(`unit`, `integration`, `e2e`) y nombres. Con OpenSpec, el orden de pruebas
primero lo fija `openspec/config.yaml`.

## Caso de uso y validador (unitarias)

```java
@ExtendWith(MockitoExtension.class)
class CancelarPedidoTest {

  @Mock PedidoRepository repositorio;
  @Mock PedidoValidator pedidoValidator;
  @InjectMocks CancelarPedido cancelarPedido;

  @Test
  void pedidoNoCancelable_noGuarda() {
    Pedido pedido = pedidoEnEstado(ENVIADO);
    when(repositorio.findById(1L)).thenReturn(Optional.of(pedido));
    doThrow(new PedidoNoCancelableException(1L))
        .when(pedidoValidator).validarCancelacion(pedido);

    assertThrows(PedidoNoCancelableException.class, () -> cancelarPedido.ejecutar(1L));
    verify(repositorio, never()).save(any());
  }
}

@ExtendWith(MockitoExtension.class)
class PedidoValidatorTest {

  @InjectMocks PedidoValidator pedidoValidator;

  @Test
  void pedidoEnviado_lanzaExcepcion() {
    PedidoNoCancelableException excepcion = assertThrows(PedidoNoCancelableException.class,
        () -> pedidoValidator.validarCancelacion(pedidoEnEstado(ENVIADO)));

    assertThat(excepcion.getMessage(), containsString("ya ha sido enviado"));
  }
}
```

- Cada regla se prueba en el método del validador que la aplica
  (`validarCancelacion`, `validarModificacion`...), no en el caso de uso. En
  el caso de uso basta comprobar que llama al validador antes de guardar y
  que no guarda si este lanza la excepción.

## Permisos del caso de uso

`@PreAuthorize` lo aplica el proxy de Spring: con `@InjectMocks` o con el caso
de uso simulado no se ejecuta y la prueba pasa aunque falte el permiso. Se
prueba con el caso de uso real, sin arrancar la aplicación:

```java
@SpringJUnitConfig({CancelarPedido.class, Autorizacion.class,
    CancelarPedidoPermisosTest.Seguridad.class})
class CancelarPedidoPermisosTest {

  @EnableMethodSecurity
  static class Seguridad {}

  @Autowired CancelarPedido cancelarPedido;
  @MockitoBean PedidoRepository repositorio;
  @MockitoBean PedidoValidator pedidoValidator;

  @Test
  @WithMockUser("luis")
  void pedidoAjeno_deniega() {
    when(repositorio.findById(1L)).thenReturn(Optional.of(pedidoDe("ana")));

    assertThrows(AccessDeniedException.class, () -> cancelarPedido.ejecutar(1L));
    verify(repositorio, never()).save(any());
  }

  @Test
  @WithMockUser("ana")
  void pedidoPropio_permite() { ... }
}
```

- `Autorizacion` es el bean que usa la expresión de `@PreAuthorize`; si la
  regla es solo de rol, no hace falta.
- Aquí un pedido ajeno da 403 porque el usuario ya lo ve en el listado. Si
  responde 404, el caso general (`api-design`), la excepción esperada es la
  de no encontrado.

## Controlador

```java
@WebMvcTest(PedidosController.class)
@Import(SeguridadConfig.class)   // sin él se prueba la seguridad por defecto de Spring Boot
class PedidosControllerTest {

  @Autowired MockMvc mvc;
  @MockitoBean CrearPedido crearPedido;
  @MockitoBean ListarPedidos listarPedidos;

  @Test
  @WithMockUser
  void crear_sinReferencia_devuelve422() throws Exception {
    mvc.perform(post("/pedidos").with(csrf())
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"referencia\":\"\"}"))
        .andExpect(status().isUnprocessableEntity())
        .andExpect(jsonPath("$.errors").exists());   // forma: "Formato de error" de development.md
  }

  @Test
  void listar_sinAutenticar_devuelve401() throws Exception {
    mvc.perform(get("/pedidos")).andExpect(status().isUnauthorized());
  }
}
```

- `@WebMvcTest` no carga las clases `@Configuration` de la aplicación:
  importa la de seguridad y declara con `@MockitoBean` los beans que
  necesite (con `oauth2ResourceServer`, `JwtDecoder`).
- En Spring Boot 4, la seguridad de las pruebas por capa necesita
  `spring-boot-starter-security-test`; con solo `spring-security-test`, el
  contexto falla porque no encuentra `HttpSecurity`.
- En Spring Boot 4, las anotaciones de pruebas por capa están en módulos
  propios (por ejemplo, `spring-boot-webmvc-test`): si no resuelve el
  import, falta la dependencia de ese módulo.
- Con JWT: `.with(jwt().authorities(new SimpleGrantedAuthority("ROLE_ADMIN")))`.
- Comprueba el cuerpo con `jsonPath` y cubre 422 (validación), 400 (JSON
  mal formado), 401, 403 y 404 además del
  caso correcto.

## Repositorio e integración con Testcontainers

```java
@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@Testcontainers
class PedidoRepositoryTest {

  @Container
  @ServiceConnection
  static OracleContainer oracle = new OracleContainer("gvenzl/oracle-free:slim-faststart");

  @Autowired PedidoRepository repositorio;
  ...
}
```

- `@ServiceConnection` configura la conexión sin `@DynamicPropertySource`.
- Reutiliza el contenedor entre clases con una clase base o una
  configuración `@TestConfiguration` compartida: arrancar Oracle es lento.

> Aclaración: la imagen gratuita de Oracle es 23ai, no 19c. Sirve para
> detectar la mayoría de problemas de dialecto; si el proyecto usa algo
> propio de 19c, las pruebas de integración van contra la base de datos de
> integración del equipo.

## Arquitectura con ArchUnit

`unit/ArquitecturaTest` comprueba las capas de
`.claude/rules/java/patrones.md` sobre las clases compiladas:

```java
class ArquitecturaTest {

  private static final JavaClasses CLASES = new ClassFileImporter()
      .withImportOption(new ImportOption.DoNotIncludeTests())
      .importPackages("es.organismo.aplicacion");   // paquete raíz del proyecto

  @Test
  void controladores_sinRepositoriosNiTransacciones() {
    noClasses().that().resideInAPackage("..controllers..")
        .should().dependOnClassesThat().resideInAPackage("..repositories..")
        .orShould().dependOnClassesThat().haveSimpleName("Transactional")
        .check(CLASES);
  }

  @Test
  void casosDeUso_soloExponenEjecutar() {
    methods().that().areDeclaredInClassesThat().resideInAPackage("..actions..")
        .and().arePublic()
        .should().haveName("ejecutar")
        .check(CLASES);
  }

  @Test
  void capasInternas_noDependenDeControladores() {
    noClasses().that().resideInAnyPackage(
            "..actions..", "..validator..", "..models..", "..mappers..", "..repositories..")
        .should().dependOnClassesThat().resideInAPackage("..controllers..")
        .check(CLASES);
  }

  @Test
  void auxiliares_noLlamanACasosDeUso() {
    noClasses().that().resideInAnyPackage(
            "..validator..", "..models..", "..mappers..", "..repositories..")
        .should().dependOnClassesThat().resideInAPackage("..actions..")
        .check(CLASES);
  }
}
```

- Dependencia `com.tngtech.archunit:archunit` y pruebas `@Test` normales, no
  `archunit-junit5` con `@ArchTest`: con Surefire 3.5.3 (el de Spring Boot
  3.5.0) esas pruebas no se ejecutan y la compilación sale en verde.
- `check` es la aserción; no hace falta otra.
- Una regla cuyo paquete aún no existe falla: añádela cuando el paquete tenga
  clases.
- Si el código existente ya incumple una regla, envuélvela con
  `FreezingArchRule.freeze(...)`: registra las infracciones actuales y solo
  falla con las nuevas. Necesita `freeze.store.default.allowStoreCreation=true`
  en `src/test/resources/archunit.properties` la primera vez, y la carpeta
  `archunit_store` se versiona.

## Comandos

Usa los de `development.md`. Una sola clase: `mvn test -Dtest=CancelarPedidoTest`
o `./gradlew test --tests CancelarPedidoTest`.
