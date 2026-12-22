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
- Llamadas salientes (SSRF): el servidor de destino sale de la configuración
  o de una lista blanca comparada por igualdad, nunca de una URL que envía el
  cliente. Desactiva las redirecciones, que Spring Boot sigue por defecto y
  permiten saltarse esa lista: `redirects: dont-follow`, junto a los tiempos
  de espera de `patrones.md`.
- Logs: un salto de línea en un dato del cliente falsifica entradas. Usa el
  registro estructurado (`logging.structured.format.console` o `.file`,
  desde Spring Boot 3.4), que los codifica; con otro formato, elimínalos
  antes de escribir el dato.
- No deserialices con `ObjectInputStream` datos que vienen de fuera ni de la
  base de datos: usa JSON con un tipo concreto. Al leer XML, desactiva las
  declaraciones DOCTYPE en el analizador.
- Actuator expone solo `health`
  (`management.endpoints.web.exposure.include=health`), nunca `*`: `env` y
  `heapdump` revelan secretos. Si hace falta otro, con un rol propio en la
  cadena de filtros; estar autenticado no basta. Protégelo por su ruta
  (`requestMatchers("/actuator/**").hasRole(...)`), no con `EndpointRequest`
  ni `PathRequest`: sin parchear, una barra final en la URL se salta la regla
  (CVE-2026-59414).
- Formularios y parámetros enlazados a un objeto: sin
  `initDirectFieldAccess()` en `@InitBinder`. Un índice enorme en la petición
  agota la memoria (CVE-2026-123897).
- Ficheros subidos: tamaño máximo (`spring.servlet.multipart.max-file-size`
  y `max-request-size`), lista blanca de tipos comprobada sobre el
  contenido, no sobre la extensión ni el `Content-Type` que envía el
  cliente, y nombre generado por el servidor; el original se guarda solo como
  dato. Se almacenan fuera de lo que publica el servidor web y se descargan a
  través de la aplicación, con autorización y
  `Content-Disposition: attachment`.
