---
paths:
  - "**/*.java"
  - "**/application*.yml"
  - "**/application*.yaml"
  - "**/application*.properties"
---
# Java: seguridad

Al crear o cambiar la configuración de Spring Security (cadena de filtros,
autenticación, CSRF, CORS, cabeceras o sesión), lee antes
`.claude/skills/springboot-security/SKILL.md`, si existe.

- `@Valid` en todo `@RequestBody` y restricciones (`required`,
  `maxLength`, `pattern`...) en el contrato OpenAPI, que el generador
  traslada a los DTO como Bean Validation.
- SQL con condiciones dinámicas: los fragmentos (columnas, `WHERE`, `AND`,
  `ORDER BY`) salen solo de literales del código o de una lista blanca, y
  todos los valores van como parámetros enlazados, también en
  `@Query(nativeQuery = true)` y `JdbcTemplate`. Si el proyecto usa Sonar,
  avisa de estos casos (`java:S2077`); si cumplen lo anterior, se marcan en
  Sonar como falso positivo con ese motivo.
- Protege las operaciones sensibles con `@PreAuthorize`.
- Actuator expone solo `health`
  (`management.endpoints.web.exposure.include=health`), nunca `*`: `env` y
  `heapdump` revelan secretos. Si hace falta otro, con un rol propio en la
  cadena de filtros; estar autenticado no basta.
- Ficheros subidos: tamaño máximo (`spring.servlet.multipart.max-file-size`
  y `max-request-size`), lista blanca de tipos comprobada sobre el
  contenido, no sobre la extensión ni el `Content-Type` que envía el
  cliente, y nombre generado por el servidor; el original se guarda solo como
  dato. Se almacenan fuera de lo que publica el servidor web y se descargan a
  través de la aplicación, con autorización y
  `Content-Disposition: attachment`.
