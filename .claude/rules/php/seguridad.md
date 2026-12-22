---
paths:
  - "**/*.php"
---
# PHP: seguridad

Al crear o cambiar la autenticación, las contraseñas, Sanctum, las
*policies*, la sesión, CSRF, CORS, el límite de peticiones, la subida o
descarga de ficheros, las peticiones a URL externas, el registro de seguridad,
las dependencias o la configuración de producción, lee antes
`.claude/skills/laravel-security/SKILL.md`, si existe.

- `$fillable` en cada modelo y nunca `$guarded = []` junto con
  `$request->all()`. Crea y actualiza con `$request->validated()`.
- Nada de `forceFill()` ni `forceCreate()` con datos de la petición: se
  saltan `$fillable`. Lo que fija el servidor se asigna campo a campo
  (`$convocatoria->estado = ...`).
- No redirijas a una URL que llegue en la petición: `redirect($url)` acepta
  dominios externos. Usa `redirect()->route()` o, tras el inicio de sesión,
  `redirect()->intended()`; si el destino es variable, recibe una clave y
  tradúcela con una lista blanca.
- Descarga ficheros por el identificador de su registro, tras autorizarlo,
  nunca por un nombre o una ruta que llegue en la petición.
- En `DB::raw()`, `whereRaw()` y `selectRaw()`, los valores van como
  *bindings*, nunca interpolados.
- Operador siempre explícito en `whereRelation()`, `wherePivot()` y
  `whereNot()` (`whereNot('estado', '=', $estado)`): sin él, versiones sin
  parchear toman el dato del usuario como operador.
- Autoriza con *Policies* o *Gates* (`Gate::authorize()`, `can()`). No uses
  `$this->authorize()`: el `Controller` base de Laravel ya no lo incluye.
- Rutas anidadas (`/convocatorias/{convocatoria}/solicitudes/{solicitud}`) con
  `scopeBindings()`: sin él, Laravel no comprueba que el hijo pertenezca al
  padre. No sustituye a la *policy*.
- El grupo `api` no trae límite de peticiones: se activa con `throttleApi()`
  en `bootstrap/app.php`.
- Peticiones a una URL que llega del usuario: solo a destinos de una lista
  blanca, sin seguir redirecciones y con `timeout()`.
- Tokens, códigos y nombres impredecibles con `Str::random()` o
  `random_int()`; nunca `md5(time())`, `uniqid()`, `rand()` ni
  `array_rand()`.
- Documenta las variables de entorno nuevas en `.env.example` sin valores
  reales.
