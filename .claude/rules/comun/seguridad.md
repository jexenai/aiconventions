---
paths:
  - "**/*.{java,php,sql}"
---
# Pautas comunes de seguridad en el backend

- Comprueba la autorización sobre el recurso concreto, incluido que
  pertenece al usuario, no solo que está autenticado.
- Para ordenaciones o columnas dinámicas, usa una lista blanca de valores
  permitidos: no se pueden enlazar como parámetro.
- Limita la frecuencia de los endpoints sensibles o costosos, como el inicio
  de sesión o los envíos de correo.
- Al cliente, mensajes de error genéricos; el detalle va al log del servidor,
  sin secretos ni datos personales.
