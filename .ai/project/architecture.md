# Arquitectura del proyecto

Consulta este documento para entender qué hace el sistema, dónde está cada
parte y qué restricciones generales deben respetarse.

El propósito, las tecnologías y la ruta del código están en la ficha de
[AGENTS.md](../../AGENTS.md). Este documento añade los datos que se amplían
cuando una tarea los necesita.

## Ampliar cuando haga falta

Estas tablas las inicia `setup-project-context`, que se ejecuta una sola vez, y
se completan durante el desarrollo, cuando una tarea averigua el dato. Un campo `[POR DEFINIR]` que no afecte a la tarea
actual puede quedarse pendiente. No describas como existente una capacidad
propuesta o una arquitectura todavía no creada.

### Alcance y componentes

No implementes capacidades marcadas fuera de alcance aunque parezcan una
extensión natural.

| Dato | Valor |
| ---- | ----- |
| Usuarios principales | [POR DEFINIR] |
| Capacidades incluidas | [POR DEFINIR] |
| Capacidades fuera de alcance | [POR DEFINIR] |
| Componentes principales | [POR DEFINIR] |
| Persistencia y propiedad de los datos | [POR DEFINIR] |
| Sistemas externos | [POR DEFINIR] |
| Entornos de ejecución y despliegue | [POR DEFINIR] |

### Mapa del repositorio

Registra solo rutas útiles para navegar, no el árbol completo. Indica qué
archivos no deben editarse a mano y cómo se regeneran.

| Área | Ruta real | Responsabilidad |
| ---- | --------- | --------------- |
| Contratos o interfaces públicas | [POR DEFINIR] | [POR DEFINIR] |
| Persistencia y migraciones | [POR DEFINIR] | [POR DEFINIR] |
| Pruebas | [POR DEFINIR] | [POR DEFINIR] |
| Configuración y dependencias | [POR DEFINIR] | [POR DEFINIR] |
| Integración continua y despliegue | [POR DEFINIR] | [POR DEFINIR] |
| Archivos generados o estado de herramientas | [POR DEFINIR] | [POR DEFINIR] |

### Vocabulario e invariantes

Usa el vocabulario acordado y no deduzcas reglas de negocio solo a partir de
nombres técnicos.

| Término | Significado acordado |
| ------- | -------------------- |
| [POR DEFINIR] | [POR DEFINIR] |

| Regla transversal o invariante | Alcance o referencia |
| ------------------------------ | -------------------- |
| [POR DEFINIR] | [POR DEFINIR] |

### Decisiones de arquitectura

| Decisión estable | Motivo y consecuencias | Referencia |
| ---------------- | ---------------------- | ---------- |
| [POR DEFINIR] | [POR DEFINIR] | [POR DEFINIR] |

### Seguridad del sistema

| Dato | Valor |
| ---- | ----- |
| Autenticación | [POR DEFINIR] |
| Autorización y separación de usuarios | [POR DEFINIR] |
| Datos sensibles | [POR DEFINIR] |
| Gestión de secretos | [POR DEFINIR] |
| Operaciones que requieren autorización | [POR DEFINIR] |

| Área que requiere revisión reforzada | Riesgo | Comprobación adicional |
| ------------------------------------ | ------ | ---------------------- |
| [POR DEFINIR] | [POR DEFINIR] | [POR DEFINIR] |
