---
name: react-testing
description: Pruebas de componentes y hooks de React con React Testing Library, Vitest o Jest y MSW - servidor de MSW, proveedores, páginas de Inertia, hooks con contexto y accesibilidad con axe. Úsala al escribir o corregir pruebas de componentes, hooks o páginas React.
paths:
  - "**/*.{test,spec}.{js,jsx,ts,tsx}"
  - "**/__tests__/**/*.{js,jsx,ts,tsx}"
  - "**/vitest.config.{js,ts,mjs,mts}"
---

# Pruebas en React

Complementa `.claude/rules/react/pruebas.md`, que fija herramientas,
carpetas (`unit`, `integration`, `e2e`) y la regla de no usar *snapshots*. Con OpenSpec, el orden de pruebas
primero lo fija `openspec/config.yaml`.

## Red simulada con MSW

```ts
// src/tests/setup/servidor.ts (en Laravel, resources/js/tests/setup/)
import { setupServer } from "msw/node";
import { http, HttpResponse } from "msw";

export const servidor = setupServer(
  http.get("/pedidos", () => HttpResponse.json({ data: [] })),
);

// src/tests/setup/setup.ts (setupFiles de Vitest)
beforeAll(() => servidor.listen({ onUnhandledRequest: "error" }));
afterEach(() => servidor.resetHandlers());
afterAll(() => servidor.close());
```

- Cada prueba cambia solo lo que necesita con `servidor.use(...)`: error
  500, lista vacía, respuesta lenta.

## Proveedores

```tsx
// src/tests/setup/render.tsx
export function renderConProveedores(ui: React.ReactElement, { ruta = "/" } = {}) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={queryClient}>
      <MemoryRouter initialEntries={[ruta]}>{ui}</MemoryRouter>
    </QueryClientProvider>,
  );
}
```

- Los mismos proveedores que en producción; no simules los *hooks* de las
  librerías. Excepción: una página de Inertia no se monta sin su contexto;
  simula `@inertiajs/react` (`usePage`, `useForm`, `Link`, `Head`) y pasa
  las props directamente, como en la prueba semilla de `setup-testing`.

## Ejemplo completo

```tsx
test("muestra un error si falla el guardado", async () => {
  servidor.use(http.post("/pedidos", () => new HttpResponse(null, { status: 500 })));
  const user = userEvent.setup();
  renderConProveedores(<FormularioPedido />);

  await user.type(screen.getByLabelText("Referencia"), "PED-1");
  await user.click(screen.getByRole("button", { name: /guardar/i }));

  expect(await screen.findByRole("alert")).toHaveTextContent(/no se ha podido guardar/i);
});
```


## *Hooks* con contexto

```tsx
const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
const wrapper = ({ children }: { children: React.ReactNode }) => (
  <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
);
const { result } = renderHook(() => usePedido("1"), { wrapper });
await waitFor(() => expect(result.current.isSuccess).toBe(true));
```

Crea el cliente fuera del `wrapper`: dentro, se recrea en cada render.

## Accesibilidad con axe

```tsx
import { axe } from "vitest-axe"; // o jest-axe

test("el formulario no tiene infracciones de accesibilidad", async () => {
  const { container } = renderConProveedores(<FormularioPedido />);
  expect(await axe(container)).toHaveNoViolations();
});
```

No mide el contraste real: JSDOM no aplica CSS.

## Comandos

Usa los de `development.md`. Una sola prueba:
`npx vitest run src/tests/integration/FormularioPedido.test.tsx`.
