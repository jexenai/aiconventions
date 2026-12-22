---
name: laravel-security
description: Seguridad en Laravel 12 o superior - Sanctum (SPA y tokens), sesión, policies, validación, CSRF, CORS, cabeceras, límite de peticiones y registro de eventos de seguridad. Úsala al añadir o cambiar autenticación, autorización, endpoints expuestos o configuración de producción.
disable-model-invocation: true
---

# Seguridad en Laravel

Complementa `.claude/rules/comun/seguridad.md` y
`.claude/rules/php/seguridad.md`. Aquí va cómo se configura.

> Aclaración: el *middleware* se registra en `bootstrap/app.php` y los
> límites de peticiones, en `AppServiceProvider`. No existen
> `app/Http/Kernel.php` ni `RouteServiceProvider`.

## Autenticación

Usa la que elija el usuario, registrada en la fila "Autenticación" de
"Seguridad del sistema" (`.ai/project/architecture.md`). Si está
`[POR DEFINIR]` o "sin confirmar", antes de crearla o cambiarla pregúntala
con `AskUserQuestion`, con el texto y las opciones de A1 del
[guion](../setup-project-context/guion.md#preguntas-condicionales), y registra
la respuesta en esa fila.

- **SSO corporativo (JWT):** la identidad llega del SSO. No instales Sanctum
  ni un login propio para los usuarios de la aplicación.
- **Sesión de Laravel o Sanctum:** sigue el apartado siguiente.

### Identidad gestionada por Laravel

- **Vistas React con Inertia:** no necesitan Sanctum. Las rutas van en
  `routes/web.php` con el guard de sesión `web`, y el *middleware* `web` ya
  aplica la sesión y el CSRF. Añade Sanctum solo si además hay clientes
  externos.
- **SPA React en el mismo dominio que consume una API REST:** Sanctum en
  modo SPA con sesión. El frontend pide antes `/sanctum/csrf-cookie`, y las
  rutas de la API usan `auth:sanctum` con el *middleware* de estado. Declara
  los dominios en `SANCTUM_STATEFUL_DOMAINS`.
- **Clientes externos:** tokens con capacidades y caducidad.

```php
$token = $user->createToken('integracion', ['pedidos:leer'])->plainTextToken;

Route::middleware(['auth:sanctum', 'abilities:pedidos:leer'])
    ->get('/pedidos', [PedidoController::class, 'index']);
```

- `'expiration'` en `config/sanctum.php`; `null` significa que no caducan.
- Regenera la sesión al iniciar sesión (`$request->session()->regenerate()`)
  e invalídala al cerrarla (`invalidate()` y `regenerateToken()`).
- Cookies de sesión `secure`, `http_only` y `same_site` en
  `config/session.php`.

## Autorización

```php
final class PedidoPolicy
{
    public function update(User $user, Pedido $pedido): bool
    {
        return $pedido->user_id === $user->id;
    }
}

// Controlador
$this->authorize('update', $pedido);

// Ruta
Route::put('/pedidos/{pedido}', ...)->middleware('can:update,pedido');
```

- Una *policy* por modelo, registrada o descubierta por convención.
- `authorize()` del `FormRequest` para la autorización ligada a la petición.
- `Gate::before()` para superadministradores solo si es una decisión
  explícita del proyecto.
- En la API, un recurso ajeno responde 403 o 404, nunca los datos.

## CSRF y CORS

- Excluye de CSRF solo rutas con otra verificación, como *webhooks*
  firmados; nunca `api/*` en bloque si hay rutas con sesión.
- `config/cors.php`: `allowed_origins` explícitos desde el entorno y
  `supports_credentials => true` solo si se usa Sanctum en modo SPA.

## Límite de peticiones

```php
RateLimiter::for('login', fn (Request $request) =>
    Limit::perMinute(5)->by($request->input('email').'|'.$request->ip()));
```

Aplícalo con `throttle:login` en el inicio de sesión, la recuperación de
contraseña y los envíos de correo. Configura `TrustProxies` solo con las IP
del proxy: con `*`, cualquiera falsifica la IP de origen.

## Cabeceras y producción

- *Middleware* propio o del servidor con `X-Content-Type-Options: nosniff`,
  `Referrer-Policy`, `Content-Security-Policy` y
  `frame-ancestors 'none'`.
- HTTPS forzado (`URL::forceScheme('https')` en producción o en Apache).
- `php artisan config:cache` en el despliegue; `APP_KEY` nunca compartida
  entre entornos.

## Registro de eventos de seguridad

Canal propio (`Log::channel('security')`) para inicios de sesión fallidos,
cambios de rol y accesos denegados, con usuario e IP, y sin contraseñas ni
tokens.

## Dependencias

`composer audit` en CI. `composer.lock` versionado y `composer update` solo
de forma deliberada, nunca en el despliegue.
