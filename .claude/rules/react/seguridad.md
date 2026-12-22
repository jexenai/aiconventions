---
paths:
  - "**/*.{js,jsx,ts,tsx}"
---
# React: seguridad

Al preparar la publicación de la SPA en Apache, o al añadir un origen externo
(API, SSO, fuentes, analítica, mapas), lee antes
`.claude/skills/apache-spa/SKILL.md`, si existe. Las versiones mínimas de los
paquetes y el servidor de desarrollo, en `react/dependencias.md`.

- Todo lo que va en el *bundle* es público y la autorización real la hace el
  backend. Nada de secretos en variables `VITE_`: Vite las incluye en el
  *bundle* (en Laravel con vistas React, son las del `.env` con ese
  prefijo).
- `dangerouslySetInnerHTML` solo con contenido saneado con DOMPurify: al
  pintar, sobre una cadena (sin `IN_PLACE`), con su configuración por defecto
  o una más estricta, y sin modificar el resultado después.
- Una URL que viene de datos (`href`, `src`, `window.open`) se usa solo si su
  protocolo es `https:` (o `http:`, `mailto:` si hacen falta), comprobado con
  `new URL()`: React 18 no bloquea `javascript:`.
- Un destino interno que viene de datos (la página a la que se vuelve tras el
  acceso, un parámetro `volver`) pasa por una función común de
  `<vistas>/lib` antes de llegar a `<Link>`, `useNavigate`, `redirect` o
  `location`. Que empiece por `/` no basta: `//otro.sitio`, `/\otro.sitio` y
  `/.//otro.sitio` también lo cumplen. Navega con lo que devuelve la función,
  no con el texto original:

  ```ts
  export function destinoInterno(destino: string, porDefecto = "/"): string {
    try {
      const url = new URL(destino, location.origin);
      const esInterno =
        url.origin === location.origin && !url.pathname.startsWith("//");
      return esInterno ? url.pathname + url.search + url.hash : porDefecto;
    } catch {
      return porDefecto;
    }
  }
  ```

- Al cerrar sesión, vacía la caché de datos (`queryClient.clear()` con
  TanStack Query) y el estado global: si no, el siguiente usuario del mismo
  navegador ve los datos del anterior.
- Con sesión en cookie, axios envía solo el token CSRF. Con `fetch` o un
  cliente que lo use (`openapi-fetch`), el cliente HTTP de `<vistas>/lib` lee
  la cookie `XSRF-TOKEN` y la envía en `X-XSRF-TOKEN` en `POST`, `PUT`,
  `PATCH` y `DELETE`; no en cada llamada suelta.
- En servidores (preproducción y producción), sesión en cookies `httpOnly`
  gestionadas por el backend. Si la SPA envía un token `Bearer` del SSO,
  guárdalo solo en memoria, nunca en `localStorage` ni `sessionStorage`.
- En `localStorage` y `sessionStorage`, solo preferencias de interfaz (tema,
  columnas visibles) y marcas técnicas, nunca datos personales ni
  respuestas de la API: siguen ahí para el siguiente usuario del navegador.
  Clave con versión (`preferencias:v1`) y lectura que tolere que falten, no
  se puedan leer o tengan otro formato.
- En local se admite más: con el modo de desarrollo de Vite
  (`import.meta.env.DEV`) o el modo local del SSO, el token o la identidad
  de prueba pueden guardarse en `sessionStorage` o `localStorage` para no
  repetir el acceso en cada recarga. Ese código va condicionado al modo de
  desarrollo, para que no llegue al *bundle* de producción.
- Los avisos de Sonar sobre componentes genéricos de una librería de UI
  copiada al proyecto (p. ej. shadcn/ui en `components/ui`:
  `javascript:S6850` en un encabezado sin contenido, `javascript:S6853` en una
  etiqueta sin control) son falsos positivos si el contenido o el control
  llegan por `children`, `htmlFor` o anidados desde cada uso. Se marcan en
  Sonar con ese motivo (`comun/estilo-codigo.md`).

> Aclaración: en Laravel con vistas React y sesión de Laravel (Inertia o
> Sanctum en modo SPA), el cliente HTTP envía solo el token CSRF desde la
> cookie `XSRF-TOKEN`: lo hacen axios y el cliente propio de Inertia (desde
> su versión 3, que ya no incluye axios). No lo desactives ni lo sustituyas
> por uno propio.
