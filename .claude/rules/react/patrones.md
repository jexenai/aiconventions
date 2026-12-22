---
paths:
  - "**/*.{js,jsx,ts,tsx}"
---
# React: patrones

## Carpetas

Aplica a la SPA con API REST. Con Inertia, las carpetas son las que fija
`.claude/rules/inertia/patrones.md`, si existe, y la validación la hace el
`FormRequest`.

`<vistas>` es la carpeta de las vistas: `src/` en una SPA y `resources/js/`
en Laravel. Cada entidad tiene su carpeta en plural y en `kebab-case`
(`<vistas>/features/motivos-denegacion/`):

| Carpeta | Contenido |
| ------- | --------- |
| `<vistas>/features/{entidades}/api` | Un caso de uso por operación, con el nombre `Verbo+Entidad+PosibleDetalle` en `camelCase` (`crearConvocatoria.ts`, `buscarConvocatoriasConFiltros.ts`) |
| `<vistas>/features/{entidades}/hooks` | *Hooks* de la entidad (`useCrearConvocatoria`, `useConvocatorias`) |
| `<vistas>/features/{entidades}/components` | Componentes propios de la entidad |
| `<vistas>/components`, `<vistas>/hooks` | Lo compartido por varias entidades |
| `<vistas>/lib` | Cliente HTTP y sus interceptores |

Crea estas solo cuando hagan falta:
`<vistas>/features/{entidades}/validator` (el validador de la entidad,
`convocatoriaValidator.ts`), `<vistas>/auth` (sesión y usuario),
`<vistas>/constants` (valores compartidos; los conjuntos cerrados, como uniones
de literales o objetos `as const`), `<vistas>/types` (tipos compartidos por
varias entidades) y guardas de ruta junto al *router*.

- Los *hooks* y módulos con lógica que no es de presentación van en la
  carpeta de su entidad.
- Cada caso de uso es breve y hace una sola cosa, con el vocabulario
  funcional del dominio (`comun/estilo-codigo.md`).
- El validador de una entidad se crea solo si su formulario tiene reglas de
  negocio que conviene adelantar al usuario; no copies por sistema las del
  backend, que es quien valida de verdad. Expone una función por acción
  (`validarCreacion`, `validarModificacion`, `validarBorrado`), que recibe
  los datos del formulario y devuelve los errores por campo, componiendo
  comprobaciones privadas reutilizables cuando haga falta. Se llama al
  enviar, justo antes del caso de uso de API.
- Antes de validar un formulario, comprueba cómo lo hace el sistema de
  diseño del proyecto, sea cual sea (ficha de `AGENTS.md` y su catálogo): si
  trae su propio mecanismo (esquemas, componentes de formulario con
  validación), el formato de los campos se declara con él y el validador se
  queda solo con las reglas de negocio.
- Las funciones de API y sus tipos siguen el contrato OpenAPI, si existe.

## Datos

- No silencies los avisos de `react-hooks` del linter (`exhaustive-deps`,
  `set-state-in-effect`, `static-components`...): corrige la causa.
- Con Inertia, los datos del servidor llegan como props de la página: sigue
  `.claude/rules/inertia/patrones.md`, si existe. Con una API REST, si el
  proyecto usa una librería de datos (TanStack Query, SWR), úsala en lugar de
  `fetch` dentro de `useEffect`, y las llamadas HTTP van en la carpeta `api`
  de su entidad.
- Las peticiones que no dependen entre sí se lanzan a la vez
  (`Promise.all` o consultas paralelas de la librería de datos). Un hijo no
  espera a que cargue el padre si no necesita sus datos.
- Contempla los estados de carga, error y vacío.
- Los filtros, el orden, la página y la pestaña activa de un listado van en
  los parámetros de la URL, no solo en `useState`: así se conservan al
  recargar, al volver atrás y al compartir el enlace. Nunca datos personales:
  la URL queda en el historial y en los registros del servidor.

## Componentes

- Un componente pinta la interfaz. La lógica que no es de presentación
  (cálculos, reglas, transformación de datos) va en *hooks* propios o en
  módulos de su entidad.
- Si varias props booleanas cambian lo que pinta un componente
  (`esEdicion`, `esBorrador`), crea un componente por variante
  (`FormularioEdicion`, `FormularioBorrador`) que comparta las piezas
  comunes: cada booleano duplica los casos que hay que entender y probar.
- `memo`, `useMemo` y `useCallback` solo ante un problema de rendimiento
  medido.
- Carga diferida con `lazy` e `import()` para las páginas del *router* y las
  librerías pesadas que no se usan al entrar (editor, gráficos, PDF, mapas).
  La ruta del `import()`, literal: con una variable, Vite no sabe qué
  incluir. Si la SPA se publica en Apache, lee «Despliegues y caché» de
  `.claude/skills/apache-spa/SKILL.md`, si existe.
- Antes de crear o cambiar un formulario o un componente interactivo
  (diálogo, menú, pestañas, desplegable), lee
  `.claude/skills/frontend-a11y/SKILL.md`, si existe.
