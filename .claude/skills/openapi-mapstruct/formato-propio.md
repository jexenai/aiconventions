# Texto con formato propio

Anexo de [openapi-mapstruct](SKILL.md).

Aplica si el contrato transporta fechas o importes como texto con un formato
que no es ISO ni punto decimal (por ejemplo, `dd/mm/aaaa` o `1.160,50`). Sin
indicación, MapStruct convierte `String` a `LocalDate` o `BigDecimal` con su
conversión implícita: compila, pero falla en ejecución sin un error de
validación del campo.

- Salida: añade el conversor del proyecto a `uses` de `MapeoConfig`; sus
  métodos estáticos de un parámetro (`String texto(LocalDate)`) se aplican
  solos.
- Entrada: `expression` con el conversor y el nombre del campo, para que el
  error 400 lo indique.

```java
@Mapping(target = "fechaEntrega",
    expression = "java(FormatoEspanol.fecha(nuevo.getFechaEntrega(), \"fechaEntrega\"))")
Pedido toEntidad(NuevoPedido nuevo, Cliente cliente);
```

La variable de la `expression` es el nombre del parámetro del método, y el
mapper declara `imports = FormatoEspanol.class`.

Para que olvidar la `expression` rompa la compilación, añade también a
`uses` de `MapeoConfig` una clase con dos métodos por tipo de destino. La
conversión se vuelve ambigua y MapStruct falla con un mensaje que ya indica
qué hacer:

```java
// Workaround: dos métodos por tipo hacen ambigua la conversión implícita String -> fecha/decimal
// y MapStruct falla al compilar; obliga a usar expression con el conversor y el nombre del campo.
public final class ConversionImplicitaBloqueada {

    private static final String MENSAJE = "Usa expression con el conversor y el nombre del campo";

    private ConversionImplicitaBloqueada() {
    }

    public static LocalDate fechaUsaExpressionConElConversor(String valor) {
        throw new UnsupportedOperationException(MENSAJE);
    }

    public static LocalDate fechaIndicaElNombreDelCampo(String valor) {
        throw new UnsupportedOperationException(MENSAJE);
    }

    // Igual para Instant, LocalDateTime y BigDecimal si el contrato los usa.
}
```

Registra el conversor y este bloqueo en las convenciones de
`development.md`.
