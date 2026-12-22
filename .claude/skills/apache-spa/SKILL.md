---
name: apache-spa
description: Cabeceras de seguridad y caché de una SPA de React publicada en Apache 2.4 - Content-Security-Policy, protección frente a marcos, source maps, despliegues con carga diferida y convivencia con el proxy inverso de la API. Úsala al preparar la publicación de la SPA, al añadir carga diferida o un origen externo.
disable-model-invocation: true
---

# SPA de React en Apache

El HTML de la SPA lo sirve Apache, así que las cabeceras que configura el
backend solo protegen las respuestas de la API: las de la SPA van aquí. No
aplica si las vistas las sirve Laravel o van dentro del WAR; en ese caso las
pone la aplicación.

## Configuración

```apache
<Directory "/var/www/app">
  Require all granted
  FallbackResource /index.html

  Header always set Content-Security-Policy "default-src 'self'; img-src 'self' data:; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'"
  Header always set X-Content-Type-Options "nosniff"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  Header always set Permissions-Policy "camera=(), microphone=(), geolocation=()"

  <FilesMatch "\.map$">
    Require all denied
  </FilesMatch>

  <Files "index.html">
    Header always set Cache-Control "no-cache"
  </Files>
</Directory>

<Directory "/var/www/app/assets">
  FallbackResource disabled
  Header set Cache-Control "public, max-age=31536000, immutable"
</Directory>
```

- Dentro de `<Directory>`, no en el `VirtualHost`: si Apache hace también de
  proxy inverso de la API, a nivel de servidor las añadiría a sus
  respuestas, que ya llevan las del backend.
- Sin `<IfModule mod_headers.c>`: si falta el módulo, es mejor que Apache no
  arranque a que publique la SPA sin cabeceras.
- Necesita `mod_headers` y, para `FallbackResource`, `mod_dir`. Si solo se
  puede entregar un `.htaccess`, va en `public/` (Vite lo copia a `dist/`),
  con las mismas directivas sin `<Directory>`, y el servidor debe permitirlo
  (`AllowOverride`). Las de `assets`, en `public/assets/.htaccess`.
- `Strict-Transport-Security` se pone donde termina el HTTPS (balanceador o
  Apache). Es decisión de sistemas: no la añadas por tu cuenta.

## Despliegues y caché

Cada build cambia el nombre de los ficheros de `assets/`. Quien tenga la
aplicación abierta durante un despliegue pedirá, al entrar en una página con
carga diferida, un fragmento que ya no existe.

- Sin `FallbackResource disabled` en `assets`, Apache responde `index.html`
  con un 200 y el navegador falla al leer HTML como JavaScript. Con él,
  responde 404.
- `index.html`, con `no-cache`: si se queda en caché, apunta a ficheros
  borrados. Los de `assets` llevan un *hash* en el nombre y se pueden guardar
  un año; van con `Header set`, sin `always`, para no aplicarlo a los 404.
- Si la SPA usa carga diferida, escucha `vite:preloadError` en el fichero de
  entrada y recarga la página una sola vez (marca en `sessionStorage`, que se
  borra cuando la carga va bien): sin ese límite, un fragmento que falte de
  verdad la recargaría sin fin.
- Si `build.assetsDir` no es `assets`, ajusta la ruta.

## Content-Security-Policy

- Añade solo el origen que haga falta y en su directiva: la API o el SSO en
  otro dominio, en `connect-src`; fuentes, en `font-src`; un formulario que
  envía al SSO, en `form-action`.
- Nunca `'unsafe-inline'` ni `'unsafe-eval'` en `script-src`, ni `*` o
  `https:` como origen: anulan la protección frente a XSS. El build de Vite
  no los necesita.
- `style-src 'self' 'unsafe-inline'` solo si la librería de interfaz inyecta
  etiquetas `<style>` y se ha comprobado que falla sin ello.
- Si otra aplicación debe incrustar la SPA, su origen concreto en
  `frame-ancestors`.
- En una aplicación ya publicada, empieza con
  `Content-Security-Policy-Report-Only`, recorre las pantallas con la consola
  abierta y pásala a `Content-Security-Policy` cuando no haya avisos.

## Comprobación

- El servidor de desarrollo de Vite no usa esta configuración: comprueba el
  build publicado en Apache.
- `curl -I` a `/`, a una ruta interna de la SPA y a la API: las dos primeras
  con estas cabeceras; la API, con una sola `Content-Security-Policy`.
- `curl -I` a `/assets/no-existe.js`: 404, no un 200 con HTML.
- Sin avisos de CSP en la consola en los flujos principales, incluido el
  acceso por SSO.
