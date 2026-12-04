---
paths:
  - "**/tests/**/*.php"
  - "**/src/test/**/*.java"
  - "**/*.{test,spec}.{js,jsx,ts,tsx}"
  - "**/__tests__/**/*.{js,jsx,ts,tsx}"
  - "**/phpunit.xml"
  - "**/phpunit.xml.dist"
---
# Pautas comunes de pruebas

Los comandos están en [development.md](../../../.ai/project/development.md).
Con OpenSpec, el orden de pruebas primero lo fija `openspec/config.yaml`.

- Tres carpetas de pruebas, con la ruta concreta de cada lenguaje en su
  `pruebas.md`: `unit` para la lógica aislada, `integration` para endpoints
  y acceso a datos, y `e2e` solo para los flujos críticos.
- Prueba los límites, los errores y los permisos, no solo el caso correcto.
- Corrige la implementación y cambia la prueba solo si es ella la que está
  mal. Nunca desactives una prueba para dar algo por bueno.

> Aclaración: el umbral de cobertura lo fija el CI del proyecto. Si no hay
> ninguno, un 80 % es orientativo.
