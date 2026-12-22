---
name: jpa-patterns
description: Patrones de JPA e Hibernate en Spring Boot con Oracle - entidades, relaciones, consultas, proyecciones, transacciones, bloqueo optimista, migraciones y conexión en WebLogic o JBoss. Úsala al diseñar o cambiar entidades, repositorios o consultas, o al resolver problemas de N+1, transacciones o rendimiento de acceso a datos.
paths:
  - "**/{models,repositories}/**/*.java"
  - "**/db/{migration,changelog}/**"
---

# Patrones de JPA

Complementa `.claude/rules/java/patrones.md` y
`.claude/rules/java/oracle.md`, si existe, con las restricciones de Oracle
19c. Aquí va el detalle.

## Entidades

```java
// Tabla pedido, secuencia pedido_seq y columna cliente_id, por convención.
@Entity
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Pedido {

  @Id
  @GeneratedValue(strategy = GenerationType.SEQUENCE)
  private Long id;

  @Version
  private Long version;

  @Column(nullable = false, length = 200)
  private String referencia;

  @Enumerated(EnumType.STRING)
  @Column(nullable = false, length = 20)
  private EstadoPedido estado;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  private Cliente cliente;

  // Las líneas no existen sin su pedido: cascada y orphanRemoval (patrones.md).
  @OneToMany(mappedBy = "pedido", cascade = CascadeType.ALL, orphanRemoval = true)
  @Builder.Default
  private List<LineaPedido> lineas = new ArrayList<>();

  private LocalDateTime creadoEn;
  private LocalDateTime actualizadoEn;

  @PrePersist
  void alCrear() {
    creadoEn = LocalDateTime.now();
    actualizadoEn = creadoEn;
  }

  @PreUpdate
  void alActualizar() {
    actualizadoEn = LocalDateTime.now();
  }
}
```

- Los nombres físicos los deriva Spring Boot
  (`CamelCaseToUnderscoresNamingStrategy`): la clase `LineaPedido` va a la
  tabla `linea_pedido`, el campo `fechaEntrega` a `fecha_entrega` y la
  relación `cliente` a `cliente_id`. No los fijes con `@Table`, `name` ni
  `@SequenceGenerator`; la migración usa esos mismos nombres.
- La secuencia por defecto es `{tabla}_seq` con un `allocationSize` de 50:
  créala con `INCREMENT BY 50`. Si no coinciden, se generan identificadores
  duplicados o con huecos inesperados.
- `@Version` para bloqueo optimista en entidades que se editan de forma
  concurrente. El manejador centralizado traduce a 409
  `ObjectOptimisticLockingFailureException`, de Spring: la
  `OptimisticLockException` de JPA no llega a él y el conflicto acabaría en
  un 500.
- Sin `@Data`, `@EqualsAndHashCode` ni `@ToString` de Lombok: recorren las
  relaciones perezosas y basan el *hash* en campos que cambian. Si la entidad
  va a un `Set` o es clave de un mapa, escribe `equals` y `hashCode` sobre su
  clave natural (única e inmutable, nunca el identificador generado), con
  `instanceof` y *getters*, porque el otro objeto puede ser un *proxy*.
- Relaciones `LAZY` siempre, también `@ManyToOne`, que es `EAGER` por
  defecto. Carga lo necesario con `JOIN FETCH` o `@EntityGraph`, y pagina
  los listados con `Pageable`.

## Auditoría

- `creadoEn` y `actualizadoEn` en toda entidad, y `borradoEn` si admite baja
  lógica, los tres `LocalDateTime`, con columnas `creado_en`,
  `actualizado_en` y `borrado_en` por convención.
- Los rellenan `@PrePersist` y `@PreUpdate` de la propia entidad; nunca se
  fijan a mano desde el caso de uso. Excepción: las actualizaciones masivas
  ("Consultas").
- `@JsonIgnore` en los tres si la entidad llega a serializarse fuera del
  mapper (por ejemplo, en un log); con MapStruct y DTO del contrato
  (`datos.md`), la entidad nunca sale directamente, así que no suele hacer
  falta.
- Con baja lógica, las consultas de listado excluyen `borradoEn IS NOT NULL`
  (`@SQLRestriction` de Hibernate, que sustituye al `@Where` obsoleto, o la
  condición en el repositorio); la de detalle
  por identificador puede incluir los borrados si el caso de uso lo pide
  explícitamente.

## Consultas

```java
public interface PedidoRepository extends JpaRepository<Pedido, Long> {

  @EntityGraph(attributePaths = {"cliente", "lineas"})
  Optional<Pedido> findWithDetalleById(Long id);

  // Proyección: solo las columnas que se muestran
  Page<PedidoResumen> findByEstado(EstadoPedido estado, Pageable pageable);

  @Modifying(flushAutomatically = true, clearAutomatically = true)
  @Query("""
      update Pedido p
      set p.estado = :estado, p.actualizadoEn = :ahora, p.version = p.version + 1
      where p.id in :ids
      """)
  int actualizarEstado(@Param("estado") EstadoPedido estado,
      @Param("ahora") LocalDateTime ahora, @Param("ids") List<Long> ids);
}

public record PedidoResumen(Long id, String referencia, EstadoPedido estado) {}
```

- Lecturas para pantallas o listados con proyecciones (`record` o interfaz),
  no con entidades completas. La proyección no sale a la API: se mapea con
  MapStruct al DTO generado del contrato.
- `JOIN FETCH` sobre una colección junto con `Pageable` pagina en memoria
  (Hibernate avisa con `HHH90003004`): pagina los identificadores y carga
  el detalle en una segunda consulta. Para que falle en lugar de avisar,
  `spring.jpa.properties.hibernate.query.fail_on_pagination_over_collection_fetch=true`.
- Una actualización masiva (`@Modifying`) va directa a la base de datos: no
  ejecuta `@PreUpdate` ni incrementa `@Version`. La propia consulta asigna
  `actualizadoEn` y suma uno a `version`; si no, la auditoría queda sin
  actualizar y el bloqueo optimista no detecta el cambio.
- `@Modifying` lleva los dos atributos: `clearAutomatically` evita leer datos
  obsoletos del contexto de persistencia y `flushAutomatically` guarda antes
  los cambios pendientes, que al vaciarlo se perderían sin ningún error.
- Altas o cambios de muchas entidades (`saveAll`): sin configurarlo,
  Hibernate envía una sentencia por fila. Activa
  `hibernate.jdbc.batch_size` (50, como el `allocationSize`),
  `hibernate.order_inserts` y `hibernate.order_updates`, bajo
  `spring.jpa.properties`. En procesos de miles de filas, confirma por bloques
  en lugar de abrir una sola transacción larga.

## Transacciones

- Las reglas de `@Transactional` están en `.claude/rules/java/patrones.md`.
- `spring.jpa.open-in-view=false`: evita consultas perezosas desde la capa
  web, que ocultan N+1 y alargan la conexión.

## Conexión y esquema

- En WebLogic o JBoss, `spring.datasource.jndi-name` apunta al *datasource*
  del servidor. El pool lo gestiona el servidor: la configuración de Hikari
  no aplica.
- `spring.jpa.hibernate.ddl-auto=validate` o `none`. El esquema cambia con
  migraciones versionadas (Flyway o Liquibase), nunca con Hibernate.
- Migraciones solo aditivas en un mismo despliegue: añadir antes de quitar,
  y borrar columnas en una versión posterior.

## Pruebas

`@DataJpaTest` con `@AutoConfigureTestDatabase(replace = NONE)` contra la base
de datos real. Comprueba el número de consultas en los casos con relaciones
cuando el rendimiento importe (estadísticas de Hibernate o
`spring.jpa.properties.hibernate.generate_statistics=true` en pruebas).
