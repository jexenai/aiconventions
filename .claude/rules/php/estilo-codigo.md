---
paths:
  - "**/*.php"
---
# PHP: estilo de código

- Formato con Pint y el preset del proyecto (`pint.json`; si no hay, el
  `laravel` que Pint aplica por defecto). Si hay PHPStan o Larastan, el código nuevo no
  añade errores al nivel configurado.
- `declare(strict_types=1);` solo si el proyecto ya lo usa: Laravel no lo
  incluye por defecto.
- Sufijos `*Controller`, `*Request`, `*Resource`, `*Policy` y `*Validator`.
  Los casos de uso no llevan sufijo (`comun/estilo-codigo.md`).
- Lo no previsto lo gestiona el manejador de excepciones de Laravel; no lo
  captures en cada controlador.
