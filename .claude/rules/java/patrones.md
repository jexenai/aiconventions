---
paths:
  - "**/*.java"
---
# Java: patrones de Spring Boot

Al crear un endpoint o cambiar uno ya expuesto, lee antes
`.claude/skills/api-design/SKILL.md`, si existe.

## Paquetes

Bajo el paquete raíz de la aplicación. Las carpetas de entidad van en plural,
en minúsculas y sin separadores (`motivosdenegacion`).

| Paquete | Contenido |
| ------- | --------- |
| `controllers` | Controladores REST |
| `actions/{entidades}` | Casos de uso: `actions/convocatorias/CrearConvocatoria` |
| `validator` | Un validador por entidad: `validator/ConvocatoriaValidator` |
| `models` | Entidades JPA y sus `enum` |
| `mappers` | Mappers de MapStruct y `MapeoConfig` (`datos.md`) |
| `repositories` | Repositorios de Spring Data |
| `configurations` | Configuración y `@RestControllerAdvice`; las excepciones, en `configurations/exceptions` |

Crea estos solo cuando hagan falta:

| Paquete | Contenido |
| ------- | --------- |
| `auth` | Usuario autenticado y datos de identidad propios de la aplicación |
| `collections` | Colecciones de dominio con comportamiento propio (árboles, agrupaciones); no respuestas de la API |
| `constants` | Valores literales compartidos (perfiles, mensajes) en clases `final` con constructor privado. Un conjunto cerrado de valores es un `enum` en `models` |
| `interfaces/{capacidad}` | Capacidades que comparten varias entidades (`interfaces/deshabilitable/Deshabilitable`), solo con dos o más implementaciones reales |
| `middlewares` | `HandlerInterceptor` y filtros HTTP |
| `projections` | Modelos de lectura: proyecciones de Spring Data o datos calculados en memoria. Nunca salen a la API |

Lo transversal se organiza igual, como una entidad más:
`actions/auditorias/RegistrarAuditoria`.

## Capas

Qué es un caso de uso y un validador, cómo se nombran y qué hace cada uno
está en `comun/organizacion-backend.md`. Aquí, solo lo propio de Spring Boot:

- Caso de uso: una clase `@Service` en `actions/{entidades}`. Recibe el DTO
  de entrada, lo convierte con el mapper, carga las referencias con su
  repositorio y devuelve la entidad. Lleva `@Transactional` (con
  `readOnly = true` en las lecturas); nunca transacciones en controladores.
- Que el caso de uso reciba el DTO generado es deliberado: es el contrato
  de entrada y evita mantener un tercer modelo. Si otro caso de uso o un
  proceso sin HTTP (tarea programada, mensaje) necesita la misma operación,
  no construyas un DTO para llamarlo: extrae el paso común a un caso de uso
  que reciba la entidad o los valores del dominio, y el que recibe el DTO
  delega en él.
- Validador: una clase `@Component` en `validator`. Para las reglas que
  dependen del estado persistido, usa repositorios y otros componentes de
  lectura.
- La autorización (rol y propiedad del recurso) no es regla de negocio y no
  va en el validador: `@PreAuthorize` en `ejecutar` o, si necesita la
  entidad cargada, en el caso de uso tras cargarla
  (`.claude/skills/springboot-security/SKILL.md`, si existe).
- El caso de uso llama al método del validador justo antes de guardar:
  `convocatoriaValidator.validarCreacion(convocatoria); repositorio.save(convocatoria);`.
- El formato de la entrada (obligatorios, longitudes, patrones) lo declara
  el contrato OpenAPI y lo aplica Bean Validation al entrar en el
  controlador.
- Controlador: HTTP, sin lógica. Recibe el DTO, llama al caso de uso y
  convierte el resultado con el mapper.
- Repositorio: acceso a datos, sin reglas de negocio.
- `JdbcTemplate` solo para consultas que JPA no cubre (p. ej. objetos de
  base de datos fuera del modelo de entidades), siempre dentro de un
  repositorio. Al insertar con `KeyHolder`, pide la columna de la clave
  (`new String[] {"ID"}`) y protege `getKey()` con `Objects.requireNonNull`
  y un mensaje que diga qué inserción no devolvió su identificador.
- El contrato OpenAPI se actualiza antes de crear o cambiar una operación, y
  el código se implementa después sobre las interfaces generadas.
- La API devuelve DTO generados del contrato y rellenados con MapStruct
  (`datos.md`), nunca entidades JPA ni proyecciones.
- Errores centralizados en `@RestControllerAdvice`, que traduce cada
  excepción de dominio a su código HTTP y los errores de Bean Validation a
  422 (`api-design`).

## Transacciones

- Spring solo deshace la transacción con excepciones no comprobadas. Si
  `ejecutar` lanza una comprobada (`IOException`), lo guardado hasta entonces
  se confirma: conviértela en una excepción de dominio o declara
  `rollbackFor = Exception.class`.
- `@Transactional`, `@PreAuthorize`, `@Async` y `@Cacheable` solo actúan
  cuando la llamada llega desde otro bean. En un método privado o llamado
  desde la propia clase no hacen nada, y sin avisar.
- No captures la excepción de otro caso de uso para seguir adelante: la
  transacción es la misma y ya está marcada para deshacerse, así que falla al
  confirmar con `UnexpectedRollbackException`. Comprueba antes la condición.
- Transacciones cortas: las llamadas HTTP, los correos y los mensajes van
  después de confirmar. El caso de uso publica un evento y otro lo atiende con
  `@TransactionalEventListener` en su `ejecutar`. Si este guarda datos,
  necesita además `@Transactional(propagation = Propagation.REQUIRES_NEW)`:
  sin él, lo guardado se pierde sin ningún error. El evento no se atiende si
  se publica fuera de una transacción, ni se reintenta si falla.

## Configuración

- Configuración en clases `@ConfigurationProperties` tipadas, no en `@Value`
  repartidos.

## Llamadas a otros servicios

- Toda llamada HTTP saliente lleva tiempo máximo de conexión y de lectura:
  sin él, un servicio que no responde retiene los hilos del servidor hasta
  agotarlos. Se fijan en `application.yml`, con `connect-timeout` y
  `read-timeout` bajo `spring.http.clients` en Spring Boot 4 y bajo
  `spring.http.client` en 3.4 y 3.5. Con una versión anterior no existen esas
  propiedades: configúralos en la `ClientHttpRequestFactory` del cliente.
- Crea el cliente a partir del `RestClient.Builder` inyectado.
  `RestClient.create()`, `RestClient.builder()` y `new RestTemplate()`
  ignoran esa configuración. En Spring Boot 4, el *builder* lo aporta
  `spring-boot-starter-restclient`.
- El destino sale de la configuración y las redirecciones se desactivan
  (`java/seguridad.md`).

## JPA

- Entidades con el nombre del dominio, sin sufijo `Entity` ni variantes, en
  `models/`. Son modelos de persistencia de soporte, sin reglas de negocio
  ni métodos que decidan si una operación está permitida: eso es del
  validador. Sin campos que el contrato o el esquema no requieran.
- Nombres de tablas, columnas y secuencias por la convención de Spring Boot:
  sin `@Table`, sin `name` en `@Column` ni en `@JoinColumn` y sin
  `@SequenceGenerator`. `ConvocatoriaParametro` se guarda en la tabla
  `convocatoria_parametro`, `fechaInicio` en la columna `fecha_inicio`, la
  relación `zona` en `zona_id`, y el identificador usa la secuencia
  `convocatoria_parametro_seq`. Las migraciones crean esos nombres.
  Excepciones, con `name` explícito y un comentario que lo explique: una
  tabla heredada que no sigue la convención, o un nombre que resultaría ser
  una palabra reservada de la base de datos (`oracle.md`, si existe).
- `CascadeType.ALL` y `orphanRemoval` solo si el hijo no existe sin el padre.
