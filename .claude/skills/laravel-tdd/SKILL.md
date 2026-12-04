---
name: laravel-tdd
description: Pruebas en Laravel que no están en las reglas - tokens con capacidades en la API, entorno de phpunit.xml y conexión de pruebas con Oracle. Úsala al escribir o corregir pruebas PHP.
paths:
  - "**/tests/**/*.php"
  - "**/phpunit.xml"
  - "**/phpunit.xml.dist"
---

# Pruebas en Laravel

Complementa `.claude/rules/php/pruebas.md`. Con OpenSpec, el orden de
pruebas primero lo fija `openspec/config.yaml`.

Estados de *factory* con nombre en lugar de repetir atributos.

## API

```php
$this->withToken($user->createToken('prueba', ['pedidos:leer'])->plainTextToken)
    ->getJson('/pedidos')
    ->assertOk();
```

Lo externo, con los *fakes* de Laravel (`Http::fake()`, `Storage::fake()`,
`Queue::fake()`…).

## Entorno

- `phpunit.xml` con `BCRYPT_ROUNDS=4`, `QUEUE_CONNECTION=sync`,
  `MAIL_MAILER=array` y `CACHE_STORE=array`.
- Una sola prueba: `php artisan test --filter=PedidoApiTest`. Una carpeta:
  `php artisan test tests/Feature`.
- La conexión de pruebas es la de la tabla "Base de datos de pruebas" de
  `development.md`. Con Oracle, hacen falta la extensión `oci8` y el Instant
  Client en el equipo y en la imagen de CI; la skill `setup-testing` indica
  qué falta y propone el job de CI.
