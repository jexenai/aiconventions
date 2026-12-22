---
paths:
  - "**/*.php"
---
# PHP: seguridad

Al crear o cambiar la autenticación, las contraseñas, Sanctum, las
*policies*, CSRF, CORS, el límite de peticiones, la subida de ficheros o la
configuración de producción, lee antes
`.claude/skills/laravel-security/SKILL.md`, si existe.

- `$fillable` en cada modelo y nunca `$guarded = []` junto con
  `$request->all()`. Crea y actualiza con `$request->validated()`.
- En `DB::raw()`, `whereRaw()` y `selectRaw()`, los valores van como
  *bindings*, nunca interpolados.
- Autoriza con *Policies* o *Gates* (`Gate::authorize()`, `can()`). No uses
  `$this->authorize()`: el `Controller` base de Laravel ya no lo incluye.
- El grupo `api` no trae límite de peticiones: se activa con `throttleApi()`
  en `bootstrap/app.php`.
- Documenta las variables de entorno nuevas en `.env.example` sin valores
  reales.
