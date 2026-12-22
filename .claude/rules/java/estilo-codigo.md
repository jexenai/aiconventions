---
paths:
  - "**/*.java"
---
# Java: estilo de código

- Formateo y análisis con Spotless, Checkstyle y Error Prone, si están
  configurados. Un error de Error Prone para la compilación: corrige el
  código, no lo silencies con `@SuppressWarnings` ni lo desactives.
- Sufijos por rol (`*Controller`, `*Repository`, `*Mapper`, `*Exception`,
  `*Interceptor`, `*Validator`) y una clase pública por fichero. Los casos
  de uso no llevan sufijo (`comun/estilo-codigo.md`).
- `Optional` solo como retorno, nunca en campos ni parámetros, y sin
  `get()`: usa `orElseThrow()`, `map()` u `orElse()`.
- Excepciones de dominio no comprobadas y con el nombre del caso
  (`PedidoNoEncontradoException`). Solo el manejador centralizado captura
  `Exception`.
- Recursos JDBC y de E/S (`Connection`, `PreparedStatement`, `ResultSet`,
  flujos) con `try-with-resources`. Solo se dejan abiertos si se ceden a otro
  objeto que los cierra (p. ej. un flujo que se copia a la respuesta): en ese
  caso, un comentario lo explica y el `catch` los cierra si falla antes de la
  cesión.

> Aclaración: los *record patterns* y el *pattern matching* en `switch` son
> de Java 21; con Java 17 (plantilla `springboot3`) no están disponibles.
