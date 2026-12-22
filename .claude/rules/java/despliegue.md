---
paths:
  - "**/pom.xml"
  - "**/build.gradle*"
  - "**/weblogic.xml"
  - "**/jboss-deployment-structure.xml"
  - "**/*Application.java"
  - "**/application*.{yml,yaml,properties}"
---
# Java: despliegue como WAR en WebLogic o JBoss

- La clase principal extiende `SpringBootServletInitializer` y el servidor
  embebido va con `scope` `provided`.
- Antes de añadir una dependencia que el servidor ya incluye (JPA, JAX-RS,
  validación, logging), revisa `weblogic.xml` o
  `jboss-deployment-structure.xml` para evitar conflictos de versiones.
- La base de datos se conecta con un *datasource* JNDI del servidor: la
  aplicación solo referencia su nombre.
- Las propiedades `server.*` configuran el servidor embebido: en el WAR
  desplegado casi ninguna actúa, y sin avisar. La cookie y la caducidad de la
  sesión se configuran como indica «Cookie de sesión en un WAR» de
  `.claude/skills/springboot-security/SKILL.md`, si existe.
- Al fijar o subir la versión de Spring Boot o de una dependencia, lee antes
  «Dependencias» de esa misma skill: Spring Boot 3 ya no recibe parches
  gratuitos.
- Los parches del servidor los aplica quien lo administra. Si la tarea es
  preparar un despliegue, pregunta si están al día: WebLogic, con la
  actualización trimestral de Oracle de octubre de 2026 o posterior (corrige
  accesos sin autenticar por HTTP, T3 e IIOP: CVE-2026-91323 y
  CVE-2026-83399); JBoss EAP, con la última de su rama.

> Aclaración: Spring Boot 4 (Spring Framework 7) exige Jakarta EE 11 y
> Servlet 6.1. WebLogic 15.1.1 implementa Jakarta EE 9.1 y JBoss EAP 8,
> Jakarta EE 10. Antes de dar por bueno un despliegue de Spring Boot 4 en
> uno de ellos, comprueba en la documentación del servidor que admite esas
> versiones; si no, dilo en lugar de forzar la configuración.
