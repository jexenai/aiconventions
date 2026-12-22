---
paths:
  - "**/package.json"
  - "**/.npmrc"
  - "**/vite.config.{js,ts,mjs,mts}"
---
# React: dependencias y servidor de desarrollo

## Versiones mínimas

Revisadas el 23/12/2026. La tabla no se actualiza sola: antes de fijar una
versión, contrástala con `npm audit`. Al añadir uno de estos paquetes, usa
esta versión o una posterior de la misma rama; si el proyecto tiene una
anterior, avisa y propón subirla.

| Paquete | Mínima | Motivo |
| ------- | ------ | ------ |
| `vite` | 8.3.7, 8.2.6, 8.1.7, 7.3.8 o 6.4.6, según la rama. Vite 4 y 5 no tienen corrección: sube de rama | Ejecución de código en el equipo si el servidor de desarrollo está expuesto a la red; se está explotando (CVE-2026-140097) |
| `react-router`, `react-router-dom` | 7.18.5 | Redirección a otro sitio desde `<Link>` y `useNavigate` (CVE-2026-53669) y bloqueo del navegador con una ruta manipulada (CVE-2026-139998). La rama 6 no tiene corrección y la 8 exige React 19 |
| `axios` | 1.21.0 | Casi cincuenta avisos en 2026, casi todos de uso en Node o que necesitan otro fallo previo |
| `dompurify` | 3.5.0 | HTML malicioso que supera el saneado (CVE-2026-47423, CVE-2026-144292) |
| `vitest` | 4.1.11 o 5.0.0 | Lectura de ficheros del equipo a través de su servidor (CVE-2026-47429, CVE-2026-84373) |

> Aclaración: los fallos de React Server Components (CVE-2025-55182) no
> afectan a una SPA con Vite, que no usa los paquetes `react-server-dom-*`.

## Servidor de desarrollo

- Sin `--host` ni `server.host`, tampoco en los *scripts* de `package.json`:
  exponen a la red el código y los ficheros del equipo. Lo mismo con
  `vitest --ui` y su `api.host`.
- Si hace falta dentro de un contenedor, publica el puerto solo en el propio
  equipo (`127.0.0.1:5173:5173`).
- `vite` y `vite preview` nunca sirven la aplicación en un servidor: se
  publica el resultado de `npm run build`.

## Instalación de paquetes

En 2026 se han publicado versiones maliciosas de paquetes legítimos (axios
1.14.1 y 0.30.4, varias de `@tanstack/react-router`). Si un proyecto llegó a
instalar una, actualizarla no basta: trata el equipo como comprometido, avisa
y propón rotar sus credenciales.

- `package-lock.json` versionado, `npm ci` en CI y
  `npm audit --audit-level=high` con fallo que detenga el despliegue.
- `.npmrc` en la carpeta del `package.json`:

  ```ini
  # Días de espera antes de aceptar una versión recién publicada
  min-release-age=7
  # Sin scripts de instalación de las dependencias
  ignore-scripts=true
  ```

- `min-release-age` necesita npm 11.10 o superior. Node.js 22 trae npm 10,
  que no la aplica, pero admite npm 11 (`npm install -g npm@11`): comprueba
  `npm -v` en los equipos y en la imagen de CI.
- La espera también retiene los parches de seguridad. Para aplicar uno:
  `npm install <paquete>@<versión> --min-release-age=0`.
- `ignore-scripts` tampoco ejecuta los `pre` y `post` de los *scripts*
  propios (`prebuild`). Si el proyecto los usa, llámalos de forma explícita.
  npm 12 ya bloquea por defecto los de las dependencias.
- Antes de añadir un paquete, comprueba que existe, que es el que buscas
  (hay imitaciones de `@vitejs/`) y que sigue mantenido. Pregunta al usuario
  si no estaba previsto.
