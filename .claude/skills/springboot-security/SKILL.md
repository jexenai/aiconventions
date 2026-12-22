---
name: springboot-security
description: Configuración de Spring Security en Spring Boot 3 y 4 - cadena de filtros, autenticación con sesión o JWT, autorización por método y por propiedad del recurso, CSRF, CORS, cabeceras, cookie de sesión en un WAR, límite de peticiones y versiones con parches de seguridad. Úsala al añadir o cambiar autenticación, autorización, configuración de seguridad o la versión de Spring Boot.
disable-model-invocation: true
---

# Seguridad en Spring Boot

Complementa `.claude/rules/comun/seguridad.md` y
`.claude/rules/java/seguridad.md`. Aquí va cómo se configura.

## Cadena de filtros

Dos modelos, según quién llama:

- **La SPA propia (o páginas del servidor):** sesión de servidor en una
  cookie `HttpOnly` y CSRF activo. Es el modelo por defecto: el navegador
  nunca guarda un token (`.claude/rules/react/seguridad.md`, si existe).
- **Clientes máquina a máquina:** JWT Bearer, sin sesión ni CSRF, en una
  cadena aparte y solo si existen.

```java
@Configuration
@EnableMethodSecurity
class SeguridadConfig {

  // Solo si hay clientes máquina a máquina: peticiones con Authorization: Bearer.
  @Bean
  @Order(1)
  SecurityFilterChain clientes(HttpSecurity http) throws Exception {
    return http
        .securityMatcher(new RequestHeaderRequestMatcher(HttpHeaders.AUTHORIZATION))
        .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
        .oauth2ResourceServer(rs -> rs.jwt(Customizer.withDefaults()))
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .csrf(csrf -> csrf.disable())               // sin cookies: no hay CSRF posible
        .build();
  }

  // La SPA propia: sesión con cookie HttpOnly y CSRF.
  @Bean
  @Order(2)
  SecurityFilterChain navegador(HttpSecurity http) throws Exception {
    var pideHtml = new MediaTypeRequestMatcher(MediaType.TEXT_HTML);
    pideHtml.setIgnoredMediaTypes(Set.of(MediaType.ALL));

    return http
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/actuator/health").permitAll()
            .anyRequest().authenticated())          // deniega por defecto
        .formLogin(Customizer.withDefaults())       // o oauth2Login con el proveedor corporativo
        // 401 a las llamadas de la SPA; la redirección al acceso, solo al navegar.
        .exceptionHandling(e -> e.defaultAuthenticationEntryPointFor(
            new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED),
            new NegatedRequestMatcher(pideHtml)))
        // Spring Boot 4; en el 3, ver "CSRF en Spring Boot 3". El repositorio, después de spa().
        .csrf(csrf -> csrf.spa().csrfTokenRepository(repositorioCsrf()))
        .headers(h -> h
            .contentSecurityPolicy(csp -> csp.policyDirectives("default-src 'self'"))
            .frameOptions(HeadersConfigurer.FrameOptionsConfig::deny))
        .build();
  }

  private static CookieCsrfTokenRepository repositorioCsrf() {
    var repositorio = CookieCsrfTokenRepository.withHttpOnlyFalse();
    repositorio.setCookiePath("/");   // por defecto, el contexto del WAR: la SPA no la vería
    return repositorio;
  }
}
```

- Solo el DSL con lambdas: en Spring Security 7 (Spring Boot 4) desaparecen
  `and()` y los métodos encadenados antiguos.
- Sin ese `exceptionHandling`, una sesión caducada responde 302 a `/login` y
  la SPA recibe el HTML del acceso en lugar de un 401.
- `csrf.spa()` deja el token en la cookie `XSRF-TOKEN`, legible por
  JavaScript, y lo espera en la cabecera `X-XSRF-TOKEN`: axios lo hace solo;
  con `fetch`, ver `.claude/rules/react/seguridad.md`, si existe.
- La ruta de esa cookie cubre la de la SPA, que la lee, y la de la API, que la
  recibe: `/`. Por defecto es el contexto de la aplicación (`/miapp`), y una
  SPA publicada en `/` no puede leerla: cada `POST`, `PUT`, `PATCH` y `DELETE`
  acaba en 403. Si varias aplicaciones comparten dominio, dale un nombre
  propio (`setCookieName`) y configúralo también en el cliente HTTP.
- Sirve la SPA y la API bajo el mismo dominio (por ejemplo, con el proxy
  inverso de Apache) para que la cookie de sesión sea de primera parte y no
  haga falta CORS con credenciales.
- Nunca desactives CSRF en una cadena que use cookies. En la de clientes
  máquina a máquina sí, porque no hay sesión.
- Para validar JWT, `oauth2ResourceServer` con el emisor configurado
  (`spring.security.oauth2.resourceserver.jwt.issuer-uri`). No escribas un
  filtro propio que interprete el token.
- Configura también `spring.security.oauth2.resourceserver.jwt.audiences`.
  Con solo el emisor no se comprueba la audiencia, y vale cualquier token del
  SSO, aunque se emitiera para otra aplicación.

### Cookie de sesión en un WAR

`server.servlet.session.*` (cookie y `timeout`) solo actúa con el servidor
embebido. En un WAR desplegado en WebLogic o JBoss se ignora, y la cookie sale
sin `Secure`. Configúrala en el contexto del servlet, que vale para los dos
casos:

```java
@Bean
ServletContextInitializer cookieDeSesion() {
  return contexto -> {
    var cookie = contexto.getSessionCookieConfig();
    cookie.setSecure(true);
    cookie.setHttpOnly(true);
    cookie.setAttribute("SameSite", "Lax");   // Servlet 6.0: JBoss EAP 8
  };
}
```

- **WebLogic 15.1.1** es Servlet 5.0: quita la línea de `setAttribute`, que
  fallaría al arrancar. Su `weblogic.xml` tampoco tiene opción para
  `SameSite`; si hace falta, se añade en el proxy de Apache.
- En WebLogic, declara además `<cookie-secure>true</cookie-secure>` en el
  `session-descriptor` de `weblogic.xml`: por defecto es `false`.
- La caducidad por inactividad, con `contexto.setSessionTimeout(minutos)`. El
  valor lo decide el equipo.
- Con Spring Session la cookie la escribe Spring, que sí lee esas propiedades.
- Compruébalo en el servidor real, no en local: la cabecera `Set-Cookie` del
  acceso debe llevar `Secure` y `HttpOnly`.

### CSRF en Spring Boot 3

`csrf.spa()` es de Spring Security 7 (Spring Boot 4). En Spring Boot 3 se
sustituye por su equivalente:

```java
.csrf(csrf -> csrf
    .csrfTokenRepository(repositorioCsrf())
    .csrfTokenRequestHandler(new CsrfSpaHandler()))
```

```java
// Al pasar a Spring Boot 4, sustitúyela por csrf.spa().
final class CsrfSpaHandler implements CsrfTokenRequestHandler {

  private final CsrfTokenRequestHandler plano = new CsrfTokenRequestAttributeHandler();
  private final CsrfTokenRequestHandler xor = new XorCsrfTokenRequestAttributeHandler();

  @Override
  public void handle(HttpServletRequest peticion, HttpServletResponse respuesta,
      Supplier<CsrfToken> token) {
    xor.handle(peticion, respuesta, token);
    token.get();   // fuerza a escribir la cookie en cada respuesta
  }

  // La SPA envía en la cabecera el valor de la cookie, sin codificar.
  @Override
  public String resolveCsrfTokenValue(HttpServletRequest peticion, CsrfToken token) {
    boolean enCabecera = StringUtils.hasText(peticion.getHeader(token.getHeaderName()));
    return (enCabecera ? plano : xor).resolveCsrfTokenValue(peticion, token);
  }
}
```

## Autorización

```java
// BuscarUsuariosConFiltros
@PreAuthorize("hasRole('ADMIN')")
public Page<Usuario> ejecutar(FiltroUsuarios filtro, Pageable pagina) { ... }

// CancelarPedido: 403, porque el usuario ya ve el pedido en el listado
@PreAuthorize("@autorizacion.esPropietario(#pedidoId, authentication)")
public Pedido ejecutar(Long pedidoId) { ... }
```

La autorización no es una regla de negocio: no va en el validador.

- Comprueba la propiedad del recurso, no solo el rol: un usuario
  autenticado no puede leer ni cambiar pedidos ajenos cambiando el
  identificador de la URL.
- Si basta con el usuario y los parámetros, `@PreAuthorize` en el
  `ejecutar` del caso de uso, como en el ejemplo.
- Si necesita la entidad cargada, el caso de uso la comprueba justo después
  de cargarla.
- Cuándo responder 403 o 404 lo fija la skill `api-design`. `@PreAuthorize`
  y `AccessDeniedException` dan 403. Para el 404, comprueba la propiedad
  tras cargar la entidad y lanza la misma excepción que si no existiera
  (`PedidoNoEncontradoException`).
- Prueba cada regla con el caso de uso real, incluido el caso denegado
  ("Permisos del caso de uso" de la skill `springboot-tdd`).

## CORS

Solo si la SPA no puede servirse bajo el mismo dominio que la API. Con
sesión, el origen cruzado necesita credenciales y la cabecera del token
CSRF:

```java
// app.cors.origenes en application.yml, distinto por entorno.
@ConfigurationProperties("app.cors")
record CorsPropiedades(List<String> origenes) {}

@Bean
CorsConfigurationSource corsConfigurationSource(CorsPropiedades cors) {
  var config = new CorsConfiguration();
  config.setAllowedOrigins(cors.origenes());
  config.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE"));
  config.setAllowedHeaders(List.of("Content-Type", "X-XSRF-TOKEN"));
  config.setAllowCredentials(true);
  var source = new UrlBasedCorsConfigurationSource();
  source.registerCorsConfiguration("/**", config);
  return source;
}
```

Actívalo con `.cors(Customizer.withDefaults())` en la cadena del navegador,
no con `@CrossOrigin` repartido por los controladores. Nunca origen `*` con
credenciales. La cookie de sesión entre sitios distintos necesita además
`SameSite=None` y `Secure`.

La SPA tampoco puede leer la cookie `XSRF-TOKEN` que emite otro dominio: sin
ella no envía la cabecera y cada `POST`, `PUT`, `PATCH` y `DELETE` acaba en
403.

- Si comparten dominio padre (`app.ejemplo.es` y `api.ejemplo.es`), emite la
  cookie para ese dominio en `repositorioCsrf()`, con un nombre propio si hay
  más aplicaciones en él:

  ```java
  repositorio.setCookieCustomizer(cookie -> cookie.domain("ejemplo.es"));
  ```

- Si no lo comparten, sirve la API con el proxy inverso bajo el dominio de la
  SPA.
- Entre orígenes distintos, axios no envía la cabecera por sí solo: necesita
  `withCredentials: true` y `withXSRFToken: true`.

## Límite de peticiones

- Mejor en el balanceador o la pasarela, si existen.
- En la aplicación, Bucket4j con una caché con expiración (Caffeine) por
  usuario o IP. Un `Map` sin límite crece sin control.
- Detrás de un proxy, la IP real viene en `X-Forwarded-For` solo si el proxy
  es de confianza; si no, se falsifica. En un WAR usa
  `server.forward-headers-strategy=framework`: `native` depende del servidor
  embebido. El proxy debe borrar las cabeceras `Forwarded` y `X-Forwarded-*`
  que envíe el cliente.
- Responde 429 con `Retry-After`.

## Dependencias

Datos revisados el 23/12/2026. Antes de fijar una versión, consulta las fechas
en `https://api.spring.io/projects/spring-boot/generations` y los avisos en
`https://spring.io/security`: no los supongas.

| Rama | Parches gratuitos hasta | Mínima |
| ---- | ----------------------- | ------ |
| 3.5 | Terminó el 30/06/2026 | 3.5.16, con fallos conocidos sin corregir; con soporte comercial, 3.5.19 |
| 3.4 y anteriores | Terminó | Sube a la 3.5 |

### Proyectos en Spring Boot 3

La 3.5.16 es la última gratuita. Las correcciones posteriores de Spring Boot 3
y Spring Framework 6.2 son solo del soporte comercial: dilo al usuario cuando
la tarea toque las versiones. Se sigue en la 3.5 porque es la que admite el
servidor disponible: no propongas pasar a Spring Boot 4 salvo que lo pida.
Mientras tanto:

- Sube por separado lo que sí tiene parche gratuito. En Maven, con el padre
  `spring-boot-starter-parent`:

  ```xml
  <properties>
    <!-- Spring Boot 3.5.16 trae la 2.21.4, con avisos altos de denegación de servicio -->
    <jackson-bom.version>2.21.10</jackson-bom.version>
  </properties>
  ```

- No uses lo que quedó sin corregir: `EndpointRequest` y `PathRequest`,
  `initDirectFieldAccess()`, la versión por contenido de los recursos
  estáticos (`spring.web.resources.chain.strategy.content`),
  `AbstractPdfStamperView`, `XsltView`, los errores de formulario escapados en
  plantillas (`EscapedErrors`) ni fragmentos de vista por SSE.
- Los avisos de Tomcat embebido solo afectan al arranque local si va como
  `provided`: en el servidor cuentan los de WebLogic o JBoss.

### Análisis en CI

- OWASP Dependency-Check (`dependency-check-maven` o su plugin de Gradle),
  12.1 o superior, con umbral de fallo (`failBuildOnCVSS`). Necesita una clave
  de la NVD, en una variable protegida de CI: sin ella, la descarga de datos es
  muy lenta.
- Un informe limpio no basta con Spring Boot 3: algunas bases de avisos no
  recogen los fallos que solo tienen parche comercial. Contrasta la versión con
  la tabla.
- Un aviso se descarta (`suppressionFile`) solo con el motivo escrito y fecha
  de revisión, nunca para que pase la compilación.
