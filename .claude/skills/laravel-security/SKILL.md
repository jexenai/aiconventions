---
name: laravel-security
description: Seguridad en Laravel 13 - Sanctum (SPA y tokens), sesión, contraseñas, policies, validación, CSRF, CORS, límite de peticiones, subida de ficheros, cabeceras y registro de eventos de seguridad. Úsala al añadir o cambiar autenticación, autorización, endpoints expuestos, subida de ficheros o configuración de producción.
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
// bootstrap/app.php: sin estos alias, `abilities` no existe
->withMiddleware(function (Middleware $middleware): void {
    $middleware->alias([
        'abilities' => CheckAbilities::class,      // todas las capacidades
        'ability' => CheckForAnyAbility::class,    // al menos una
    ]);
})

$token = $user->createToken('integracion', ['pedidos:leer'])->plainTextToken;

Route::middleware(['auth:sanctum', 'abilities:pedidos:leer'])
    ->get('/pedidos', [PedidoController::class, 'index']);
```

- `'expiration'` en `config/sanctum.php`; `null` significa que no caducan.
- Regenera la sesión al iniciar sesión (`$request->session()->regenerate()`)
  e invalídala al cerrarla (`invalidate()` y `regenerateToken()`).
- Cookies de sesión `secure`, `http_only` y `same_site` en
  `config/session.php`.
- Caducidad por inactividad: `SESSION_LIFETIME`, en minutos. Laravel trae 120,
  demasiado para OWASP, que recomienda de 15 a 30 en aplicaciones de riesgo
  bajo y de 2 a 5 en las de riesgo alto. El valor lo decide el equipo:
  pregúntalo y regístralo en `architecture.md`.

### Contraseñas

Solo si las gestiona Laravel; con el SSO corporativo no hay contraseñas en la
aplicación.

```php
// AppServiceProvider::boot()
Password::defaults(fn () => Password::min(15));

// FormRequest de cambio de contraseña
'password_actual' => ['required', 'current_password'],
'password' => ['required', 'confirmed', Password::defaults()],
```

- Longitud en lugar de composición: OWASP ASVS pide 8 caracteres como mínimo,
  recomienda 15 y descarta exigir mayúsculas, números o símbolos.
- Se guardan con el `cast` `hashed` del modelo o con `Hash::make()`.
- `uncompromised()` rechaza contraseñas filtradas, pero consulta un servicio
  externo (envía solo los cinco primeros caracteres del *hash*). Sin salida a
  Internet, espera hasta 30 segundos y da la contraseña por buena: añádelo
  solo si el servidor puede llegar a él.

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
Gate::authorize('update', $pedido);

// Ruta
Route::put('/pedidos/{pedido}', ...)->middleware('can:update,pedido');
```

- `Gate::authorize()` y no `$this->authorize()`: el `Controller` base de
  Laravel está vacío y no incluye ese método.
- Una *policy* por modelo, registrada o descubierta por convención.
- `authorize()` del `FormRequest` para la autorización ligada a la petición.
- `Gate::before()` para superadministradores solo si es una decisión
  explícita del proyecto.
- En la API, un recurso ajeno responde 403 o 404, nunca los datos.

## CSRF y CORS

- El *middleware* es `PreventRequestForgery`, ya incluido en el grupo `web`.
  `VerifyCsrfToken` y `ValidateCsrfToken` son alias obsoletos: no los uses en
  código nuevo.
- Acepta la petición si la cabecera `Sec-Fetch-Site` indica el mismo origen y,
  si no, comprueba el token. El navegador solo la envía por HTTPS, así que en
  local sin HTTPS siempre se comprueba el token.
- No actives `originOnly` ni `allowSameSite` sin una decisión explícita del
  proyecto: el primero quita la comprobación del token y el segundo confía en
  todos los subdominios.
- Excluye de CSRF solo rutas con otra verificación, como *webhooks*
  firmados; nunca `api/*` en bloque si hay rutas con sesión:

  ```php
  // bootstrap/app.php
  ->withMiddleware(function (Middleware $middleware): void {
      $middleware->preventRequestForgery(except: ['webhooks/*']);
  })
  ```

- `config/cors.php`: `allowed_origins` explícitos desde el entorno y
  `supports_credentials => true` solo si se usa Sanctum en modo SPA.

## Límite de peticiones

El grupo `api` no trae ninguno por defecto. Actívalo y define el límite
general; el valor de 60 es orientativo, ajústalo al uso real:

```php
// bootstrap/app.php
->withMiddleware(function (Middleware $middleware): void {
    $middleware->throttleApi();
})

// AppServiceProvider::boot()
RateLimiter::for('api', fn (Request $request) =>
    Limit::perMinute(60)->by($request->user()?->id ?: $request->ip()));

RateLimiter::for('login', fn (Request $request) =>
    Limit::perMinute(5)->by($request->input('email').'|'.$request->ip()));
```

- `throttle:login` en el inicio de sesión y la recuperación de contraseña.
  Para lo costoso (envíos de correo, exportaciones, subidas), otro límite con
  nombre, por usuario.
- Las rutas de `routes/web.php`, incluidas las de Inertia, no pasan por el
  grupo `api`: ponles `throttle` a las sensibles o costosas.
- Si la identidad la fija un *middleware* propio y no un guard de Laravel,
  `$request->user()` puede estar vacío: usa en `by()` el identificador ya
  verificado y ejecuta ese *middleware* antes que `ThrottleRequests`
  (`prependToPriorityList()`). Si no, todos los usuarios que salen por la
  misma IP comparten el límite.
- Configura `trustProxies()` solo con las IP del proxy: con `*`, cualquiera
  falsifica la IP de origen; sin configurarlo, todos llegan con la del proxy.
- Al superarlo, Laravel responde 429 con `Retry-After`.

## Subida de ficheros

```php
// FormRequest (File es Illuminate\Validation\Rules\File)
'documento' => ['required', File::types(['pdf'])->max('10mb'), 'extensions:pdf'],

// Caso de uso: nombre generado, disco privado
$ruta = $documento->store('solicitudes', 'local');

// Descarga: siempre por una ruta que autoriza
Gate::authorize('view', $solicitud);

return Storage::disk('local')->download($solicitud->ruta, $solicitud->nombre_original);
```

- Lista cerrada de tipos y tamaño máximo. `File::types()` mira el contenido y
  `extensions`, la extensión que envía el usuario: hacen falta las dos.
- Nunca construyas la ruta ni el nombre en disco con datos del usuario:
  `store()` genera uno aleatorio. El original (`getClientOriginalName()`) se
  guarda solo como dato para mostrarlo.
- En la descarga, la ruta sale del registro, no de la petición.
  `response()->download()` con una ruta del usuario puede entregar hasta el
  `.env`. `Storage` impide salir del disco con `../`, pero no que se pida el
  fichero de otro usuario: autoriza siempre.
- Disco `local` (`storage/app/private`), no `public` ni una carpeta de
  `public/`: ahí Apache podría servirlo o ejecutarlo sin autorización.
- Ajusta `upload_max_filesize` y `post_max_size` de PHP al máximo permitido,
  y limita la frecuencia con `throttle`.
- Evita aceptar SVG, HTML, XML o ZIP; si el proyecto los necesita, sigue la
  [guía de OWASP](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html).

## Cabeceras y producción

- *Middleware* propio o del servidor con `X-Content-Type-Options: nosniff`,
  `Referrer-Policy`, `Content-Security-Policy` y
  `frame-ancestors 'none'`.
- HTTPS forzado (`URL::forceScheme('https')` en producción o en Apache).
- `Strict-Transport-Security` se pone donde termina el HTTPS (balanceador o
  Apache). Es decisión de sistemas: no la añadas por tu cuenta; si falta,
  indícalo.
- `APP_ENV=production` y `APP_DEBUG=false`: con la depuración activa, una
  página de error muestra configuración y datos internos.
- `php artisan config:cache` en el despliegue; `APP_KEY` nunca compartida
  entre entornos.
- `php.ini` de producción. Lo aplica quien administra el servidor:

  ```ini
  display_errors = Off
  log_errors = On
  expose_php = Off
  ; Sin los argumentos de las funciones en las trazas de error
  zend.exception_ignore_args = On
  ```

  No copies entero el ejemplo de la
  [guía de OWASP](https://cheatsheetseries.owasp.org/cheatsheets/PHP_Configuration_Cheat_Sheet.html):
  su `disable_functions` incluye funciones que Laravel necesita (`mkdir`,
  `rename`, `move_uploaded_file`), y sus ajustes `session.*` no afectan a la
  sesión de Laravel, que se configura en `config/session.php`.

## Registro de eventos de seguridad

Canal propio (`Log::channel('security')`) para inicios de sesión fallidos,
cambios de rol y accesos denegados, con usuario e IP, y sin contraseñas ni
tokens.

## Dependencias

`composer audit` en CI. `composer.lock` versionado y `composer update` solo
de forma deliberada, nunca en el despliegue.
