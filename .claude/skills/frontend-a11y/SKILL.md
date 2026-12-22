---
name: frontend-a11y
description: Accesibilidad en componentes React - sistema de diseño primero, formularios con errores asociados, foco al enviar y al cambiar de ruta, componentes compuestos y comprobación. Úsala al crear o cambiar formularios o componentes interactivos (diálogos, menús, pestañas, desplegables).
disable-model-invocation: true
---
# Accesibilidad en React

Recoge las decisiones del proyecto. Las pautas generales (HTML semántico,
ARIA solo sin equivalente nativo, teclado, contraste WCAG AA) se aplican
igualmente aunque no se repitan aquí.

## Sistema de diseño primero

Si el proyecto tiene un sistema de diseño (ficha de `AGENTS.md`), sus
componentes ya resuelven foco, teclado y ARIA de diálogos, menús, pestañas y
desplegables: úsalos antes de construir uno propio. Si no lo cubre, mejor
una librería probada que una implementación propia.

## Formularios

```tsx
<label htmlFor={id}>
  Email <span aria-hidden="true">*</span>
</label>
<input
  id={id}
  type="email"
  required
  autoComplete="email"
  aria-invalid={Boolean(error)}
  aria-describedby={error ? `${id}-error` : undefined}
/>
{error && <p id={`${id}-error`} role="alert">{error}</p>}
```

- Identificadores con `useId()`, no escritos a mano: se repiten si el
  componente aparece dos veces.
- Al enviar con errores, lleva el foco al primer campo inválido.
- El botón de envío está activo hasta que empieza la petición: desactivado
  «hasta que todo sea válido», no explica qué falta. Mientras dura, impide un
  segundo envío e indica el progreso.
- Si se puede perder trabajo, avisa al salir con cambios sin guardar, tanto
  al cerrar la pestaña (`beforeunload`) como al navegar dentro de la
  aplicación.

## Acciones destructivas

Borrar, anular o cualquier acción sin vuelta atrás pide confirmación con el
diálogo del sistema de diseño. El diálogo dice qué se va a borrar y su botón
nombra la acción («Borrar convocatoria», no «Aceptar»).

## Navegación en la SPA

Al cambiar de ruta, mueve el foco al título de la nueva página y actualiza
`document.title`: el navegador no lo hace sin recarga.

El *layout* empieza con un enlace «Saltar al contenido», visible al recibir
el foco, que lleva al `<main>`.

## Animaciones

Con `prefers-reduced-motion: reduce`, quita o reduce las animaciones propias.
Las del sistema de diseño, compruébalas antes de añadir nada.

## Comprobación

- `eslint-plugin-jsx-a11y` en el lint, si el proyecto lo admite.
- axe en las pruebas de componentes (ver la skill `react-testing`).
- Recorrido manual con teclado de los flujos nuevos.
