---
paths:
  - "**/tests/**/*.php"
  - "**/phpunit.xml"
  - "**/phpunit.xml.dist"
---
# PHP: pruebas

- PHPUnit, o Pest si el proyecto ya lo usa; no mezcles los dos.
- Tres carpetas: `tests/Unit` sin arrancar el framework ni acceder a base de
  datos (validadores cuyas reglas no consultan la base, *enums* y lógica
  pura); `tests/Feature`, la carpeta de integración que crea Laravel, para
  HTTP, autorización, validación,
  persistencia y los casos de uso y validadores que usan Eloquent, que no
  se prueban sin framework ni base de datos; el
  extremo a extremo, en `tests/e2e` con Playwright, solo para los flujos
  críticos. Cada `testsuite` de `phpunit.xml` apunta a su carpeta.
- Datos con *factories* y aislamiento con `RefreshDatabase` o
  `DatabaseTransactions`, solo contra la base de datos de pruebas de
  `development.md`.
- En la API, `getJson()`, `postJson()`...: sin ellos, los errores 401 y 422
  redirigen en lugar de responder JSON. Con `Http::fake()`, añade
  `Http::preventStrayRequests()` para que falle toda llamada no simulada.
- Autenticación con `actingAs()` o `Sanctum::actingAs()` cuando el proyecto
  usa el sistema de autenticación de Laravel. Si la identidad llega de un
  SSO externo sin guard de Laravel (`auth` en `docs/stack.yaml`), autentica
  como indique `development.md`, normalmente con las cabeceras o el token de
  prueba que espera el middleware de identidad.
- En las pruebas de integración, comprueba el código de estado y la
  estructura (`assertJson`, `assertJsonStructure`), los casos 401/403 y 422,
  y el efecto en base de datos (`assertDatabaseHas`, `assertDatabaseMissing`).
- Cada ruta protegida lleva la prueba del acceso denegado: sin identidad, sin
  permiso y, si trabaja con un recurso, con el de otro usuario. En las rutas
  anidadas, también con un hijo de otro padre (404).

> Aclaración: la cobertura (`--coverage`) necesita Xdebug o PCOV.
