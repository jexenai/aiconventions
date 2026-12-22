# Configurar las herramientas de pruebas

Anexo de la fase 3 de [setup-testing](SKILL.md). Aplica solo las entradas de
lo que el usuario ha elegido.

- **Vitest:** bloque `test` en `vite.config.*` con `environment: "jsdom"`,
  `globals: true`, `setupFiles` e `include` limitado a `<vistas>/tests/unit` y
  `<vistas>/tests/integration`, donde `<vistas>` es `src/` en una SPA y
  `resources/js/` en Laravel (`react/pruebas.md`). Si el plugin de
  Laravel interfiere, `vitest.config.*` propio con el plugin de React y el
  mismo alias `@`. El fichero de `setupFiles`, en
  `<vistas>/tests/setup/setup.*`, registra los *matchers* de `jest-dom` y
  de `vitest-axe`:

  ```ts
  import "@testing-library/jest-dom/vitest";
  import * as axeMatchers from "vitest-axe/matchers";

  expect.extend(axeMatchers);
  ```

  Sin `globals: true` fallan `test`, `expect` y `vi` sin importar, y
  Testing Library no limpia el DOM entre pruebas.

  Con TypeScript, añade `"vitest/globals"` a `types` en `tsconfig.json` y,
  como `vitest-axe` 0.1 declara sus tipos para versiones antiguas de Vitest,
  `<vistas>/tests/setup/vitest-axe.d.ts`:

  ```ts
  import "vitest";
  import type { AxeMatchers } from "vitest-axe/matchers";

  declare module "vitest" {
    interface Matchers<T = any> extends AxeMatchers {}
  }
  ```

- **ESLint:** si no hay configuración, `eslint.config.js` con las reglas
  recomendadas de `react-hooks` y `jsx-a11y` sobre la carpeta de las
  vistas; si la hay, añade solo esos dos plugins. No ejecutes `--fix`
  sobre el código existente. Si el proyecto ya usa ESLint 10 y `jsx-a11y`
  no la admite, no bajes la versión ni fuerces la instalación
  (`--force`, `--legacy-peer-deps`): añade solo `react-hooks` e indícalo en
  "Pendientes".
- **Larastan:** `phpstan.neon` con la extensión de Larastan, `paths: [app]`
  y el nivel más alto que el código actual supere sin errores. Si no
  supera ni el nivel 1, genera una *baseline* e indícalo.
- **Spotless:** `googleJavaFormat` con el estilo que ya use el código
  (`GOOGLE`, dos espacios; `AOSP`, cuatro) y `ratchetFrom` con la rama
  principal (`origin/main`), para que solo revise los ficheros cambiados. En
  CI necesita el historial completo (`GIT_DEPTH: 0`). No ejecutes `apply`
  sobre el código existente.
- **Checkstyle:** no lo instales; con Spotless y Error Prone sobra. Si
  `docs/stack.yaml` propone `checkstyle:check` y el `pom.xml` no configura el
  plugin, no registres ese comando: aplicaría las reglas de Sun, que chocan
  con las del proyecto en casi todas las clases.
- **Error Prone:** plugin del compilador, según su
  [guía de instalación](https://errorprone.info/docs/installation). Con Maven
  necesita `.mvn/jvm.config` con los `--add-exports` y `--add-opens` de la
  guía, que se versiona. `annotationProcessorPaths` sustituye a la detección
  automática, así que declara también, en este orden, Lombok,
  `lombok-mapstruct-binding` y MapStruct antes de `error_prone_core`. Añade
  `-XepDisableWarningsInGeneratedCode`. Si el código existente no compila por
  sus errores, no lo corrijas: baja esas comprobaciones a aviso
  (`-Xep:<Nombre>:WARN`) e indícalas en el informe.
- **ArchUnit:** dependencia de prueba `com.tngtech.archunit:archunit`. La
  semilla es `unit/ArquitecturaTest`, con el paquete raíz del proyecto y solo
  las reglas de "Arquitectura con ArchUnit" de la skill `springboot-tdd` cuyos
  paquetes existan. Si el código actual incumple alguna, no lo corrijas:
  congélala como explica esa sección e indica en el informe cuántas
  infracciones quedan registradas.
- **Base de datos de pruebas:** en `phpunit.xml`, la conexión elegida en
  T4 sin credenciales; las credenciales, en variables de entorno o en un
  `.env.testing` fuera de Git que completa el usuario. En Spring Boot,
  Testcontainers o un perfil `test`.
- **Carpetas de pruebas:** `phpunit.xml` con los `testsuites` `Unit` y
  `Feature` apuntando a `tests/Unit` y `tests/Feature`, las que crea
  Laravel; si ya existen, no las renombres. En Java,
  Surefire (unitarias) limitado a `**/unit/**` y Failsafe (integración y
  e2e) a `**/integration/**` y `**/e2e/**`, dentro de `src/test/java/`.
- **Playwright:** el navegador con `npx playwright install chromium` (en
  Linux sin escritorio, con `--with-deps`), la configuración de la skill
  `e2e-testing`, si existe, y `playwright/.auth/`, `test-results/` y
  `playwright-report/` en `.gitignore`.
