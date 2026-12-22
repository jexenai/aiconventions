---
paths:
  - "**/*.php"
---
# PHP: seguridad

Al crear o cambiar la autenticación, las contraseñas, Sanctum, las
*policies*, la sesión, CSRF, CORS, el límite de peticiones, la subida o
descarga de ficheros o la configuración de producción, lee antes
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
- Autoriza con *Policies* o *Gates* (`Gate::authorize()`, `can()`). No uses
  `$this->authorize()`: el `Controller` base de Laravel ya no lo incluye.
- El grupo `api` no trae límite de peticiones: se activa con `throttleApi()`
  en `bootstrap/app.php`.
- Documenta las variables de entorno nuevas en `.env.example` sin valores
  reales.
