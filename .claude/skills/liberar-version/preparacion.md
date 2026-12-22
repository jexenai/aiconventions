# Preparación del manual (solo la primera vez)

Anexo de [liberar-version](SKILL.md), paso 2.

## Requisitos

Comprueba todos antes de crear nada y presenta el resultado en una tabla
(requisito, estado, qué falta). No instales nada sin confirmación: reúne lo
que falte y pídela una sola vez, junto con la lista de ficheros de abajo.

| # | Requisito | Cómo se comprueba | Si falta |
| - | --------- | ----------------- | -------- |
| 1 | Node.js con la versión de la ficha (o de `engines` en `package.json`) | `node -v` | Detente: lo instala el usuario |
| 2 | Dependencias instaladas | `npm ls --depth=0` sin errores de dependencias ausentes | `npm install` |
| 3 | `@playwright/test` en `devDependencies` | `npx playwright --version` | Sigue antes `setup-testing` |
| 4 | Navegador Chromium de esa versión de Playwright, el completo (`channel: 'chromium'`) y no solo el modo sin interfaz: solo con él los elementos nativos, como el selector de ficheros, salen en español | `npx playwright install --dry-run chromium` da la carpeta de instalación; comprueba que existe | `npx playwright install chromium` (en Linux sin escritorio, con `--with-deps`) |
| 5 | Simulación de la API en los e2e | Hay un soporte de e2e que intercepta las llamadas (`page.route`, MSW…) | Pregunta: sin él, las capturas necesitan el backend arrancado y pueden salir datos reales |
| 6 | Puertos 5174 (manual) y 5175 (capturas) libres | Que no haya nada escuchando en ellos (`netstat -ano` en Windows, `lsof -i` en Linux y macOS) | Pregunta qué puertos usar y ajústalos en los scripts y en `capturas.config.ts` |
| 7 | VitePress y `medium-zoom` | `npm ls vitepress medium-zoom` | Se instalan en la preparación |

El backend no es un requisito si se cumple el 5.

## Instalación y ficheros

Enumera al usuario lo que vas a crear e instalar y espera su confirmación:

- `vitepress` y `medium-zoom` como dependencias de desarrollo (última versión
  estable de cada una). `medium-zoom` permite ampliar las capturas al
  pulsarlas, a su tamaño original.
- La copia de [plantillas/](plantillas/) en `docs/manual/`, con la misma
  estructura, incluido el tema de `.vitepress/theme/`.
- Scripts en `package.json`:
  - `"manual:dev": "vitepress dev docs/manual --port 5174"`
  - `"manual:build": "vitepress build docs/manual"`
  - `"manual:preview": "vitepress preview docs/manual --port 5174"`
  - `"manual:capturas": "playwright test -c docs/manual/capturas/playwright.config.ts"`
  - Al final del script de build de la aplicación, `&& npm run manual:build`
    (por ejemplo `"build": "tsc -b && vite build && npm run manual:build"`).
    El manual se compila después, porque el build de la aplicación vacía su
    carpeta de salida.
- En `.gitignore`: `docs/manual/.vitepress/cache`.

**El manual se publica con la aplicación, en `/manual/`.** Busca en la
configuración del build y del despliegue (`vite.config.*`, la ficha, el
fichero de stack) qué carpeta genera el build y se publica, y apunta a ella
`outDir` en `.vitepress/config.mts` (`<carpeta>/manual`). Comprueba después
que no choca con nada:

- Ninguna ruta de la aplicación empieza por `/manual`. Si alguna lo hace,
  pregunta qué ruta usar y cámbiala en `RUTA`.
- Las comprobaciones del build de la aplicación (scripts que revisan la
  carpeta de salida) siguen pasando con el manual dentro.
- Servida la carpeta de salida (en Vite, `vite preview`), la aplicación
  responde en `/` y en sus rutas, y el manual en `/manual/`, con sus
  imágenes y sin errores en las respuestas.

**En desarrollo, el manual va por el mismo puerto que la aplicación.** Si
las vistas se construyen con Vite, añade a `vite.config.ts` este plugin, que
monta VitePress como middleware del servidor de desarrollo y lo atiende en
`/manual/` (la aplicación sigue en `/`). Así `npm run dev` sirve ambos, con
recarga en caliente del manual:

```ts
import { fileURLToPath } from 'node:url'
import { defineConfig, type Plugin } from 'vite'

// En desarrollo, sirve el manual (VitePress) en /manual/ por el mismo puerto
// que la aplicación. En producción lo publica el build en <salida>/manual/.
function manualEnDesarrollo(): Plugin {
  return {
    name: 'manual-en-desarrollo',
    apply: 'serve',
    async configureServer(servidor) {
      const { createServer } = await import('vitepress')
      const manual = await createServer(
        fileURLToPath(new URL('./docs/manual', import.meta.url)),
        // Sin servidor propio: comparte el de la aplicación. Su HMR usa otro puerto.
        { middlewareMode: true, hmr: { port: 24679 } },
      )
      servidor.middlewares.use((req, res, next) => {
        if (req.url?.startsWith('/manual')) manual.middlewares(req, res, next)
        else next()
      })
      servidor.httpServer?.once('close', () => void manual.close())
    },
  }
}
```

Añade `manualEnDesarrollo()` a `plugins`. Si `24679` está ocupado, elige otro
puerto para el HMR del manual. Comprueba con `npm run dev` que `/` y
`/manual/` responden por el mismo puerto. Sin Vite, `npm run manual:dev`
(puerto 5174) sigue siendo la vía.

Si el build no es de Node (por ejemplo, Maven o Gradle sirviendo
estáticos), pregunta cómo encadenar `npm run manual:build` antes de
tocarlo.

Después completa `docs/manual/capturas/capturas.config.ts` con evidencia
del proyecto, no por suposición:

| Dato | Dónde buscarlo |
| ---- | -------------- |
| `servidor` | Configuración de Playwright y scripts de arranque. Usa un puerto propio y `reuseExistingServer: false`. **Compila y sirve el resultado** (en Vite, `vite build --outDir node_modules/.manual/dist` y `vite preview`) en lugar de usar el servidor de desarrollo: este compila al vuelo y, con las capturas en paralelo, algunas páginas se quedan a medias o agotan el tiempo. Compilar a una carpeta propia evita pisar el `dist` del usuario |
| `servidor.entorno` | Variables que cambian el aspecto según el entorno (indicadores, colores, avisos). Fíjalas para que la app se vea como en producción. **Comprueba que la aplicación sigue siendo utilizable con ellas**: un interruptor de identidad o de desarrollo que, apagado, deja solo un aviso de "inicio de sesión no disponible" produce capturas inútiles; en ese caso déjalo activo y oculta solo su elemento visual (`ocultar`) |
| `prepararPagina` | API simulada con datos ficticios **de todas las pantallas** (`capturas/datos.ts`). El soporte de los e2e suele devolver listas vacías: sirve de punto de partida (rutas, formato de respuesta), no de datos. Inventa datos coherentes entre sí (las entidades que se referencian unas a otras, como un registro y su responsable) y con casos que el manual explica: un estado de aviso, una lista con varios elementos, un historial con altas y cambios |
| `perfiles` | Perfiles o roles de la aplicación y cómo fijan la sesión los e2e |
| `ocultar` | Elementos que solo existen en desarrollo (paneles de identidad, depuración) |

Si el proyecto necesita más ficheros para las capturas (datos, utilidades),
créalos en `docs/manual/capturas/`.

Con `npm run manual:capturas` y una captura de prueba, comprueba que la
configuración funciona antes de seguir.

## Estilo de la aplicación

El manual se ve como la aplicación. Busca su estilo en el propio proyecto,
nunca lo supongas ni lo copies de otro:

| Qué | Dónde buscarlo | Dónde va en el manual |
| --- | -------------- | --------------------- |
| Colores (principal, acento, fondo, menú lateral, texto, texto secundario, bordes) en claro y en oscuro | Las variables CSS globales de la aplicación (`index.css`, `app.css`, tema de Tailwind) o, si la ficha declara un servidor MCP de sistema de diseño, sus tokens | Variables `--vp-c-*` de `.vitepress/theme/custom.css`, con un comentario que diga el token de origen |
| Tipografías de cuerpo y de títulos | Las fuentes que carga la aplicación (`@fontsource`, `@font-face`, Google Fonts) y a qué elementos las aplica | `@import` y `--vp-font-family-base` / `--manual-fuente-titulos` |
| Radio de esquinas | El token de radio (`--radius` o equivalente) | `--manual-radio` |
| Logo, nombre y favicon | Cabecera o menú de la aplicación y su carpeta pública | `logo`, `siteTitle`, `vite.publicDir` y `head` de `config.mts`. Apunta a la carpeta pública de la aplicación en lugar de copiar los ficheros |

Si la aplicación no tiene tema oscuro, deja el del manual con los colores
por defecto de VitePress y dilo en el resumen.

Compila el manual, sírvelo y captura una página con Playwright en claro, en
oscuro y a 390 px de ancho. Compara con las capturas de la aplicación y
corrige hasta que:

- Colores y tipografías coincidan con los de la aplicación.
- El título de la cabecera no se monte sobre el buscador (con un logo ancho,
  usa un `siteTitle` corto, como el que muestra la aplicación).
- Los textos sobre fondos de color se lean bien en los dos temas. Si un
  token de acento resulta demasiado intenso como fondo, usa el de las
  tarjetas o el del menú.
