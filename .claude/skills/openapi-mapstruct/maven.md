# Configuración de Maven para OpenAPI y MapStruct

Anexo de [openapi-mapstruct](SKILL.md).

Si el proyecto aún no genera los DTO, añade el plugin y los procesadores de
anotaciones. Fija las versiones en `<properties>` y comprueba en
`development.md` si el proyecto ya declara otras.

```xml
<dependency>
  <groupId>org.mapstruct</groupId>
  <artifactId>mapstruct</artifactId>
  <version>${mapstruct.version}</version>
</dependency>

<!-- Anotaciones de validación de los DTO -->
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-validation</artifactId>
</dependency>

<!-- maven-compiler-plugin: Lombok antes que MapStruct -->
<annotationProcessorPaths>
  <path>
    <groupId>org.projectlombok</groupId>
    <artifactId>lombok</artifactId>
    <version>${lombok.version}</version>
  </path>
  <path>
    <groupId>org.mapstruct</groupId>
    <artifactId>mapstruct-processor</artifactId>
    <version>${mapstruct.version}</version>
  </path>
</annotationProcessorPaths>

<plugin>
  <groupId>org.openapitools</groupId>
  <artifactId>openapi-generator-maven-plugin</artifactId>
  <version>${openapi-generator.version}</version>
  <executions>
    <execution>
      <goals><goal>generate</goal></goals>
      <configuration>
        <inputSpec>${project.basedir}/src/main/resources/openapi.yml</inputSpec>
        <generatorName>spring</generatorName>
        <apiPackage>com.ejemplo.app.api</apiPackage>
        <modelPackage>com.ejemplo.app.dto</modelPackage>
        <supportingFilesToGenerate>ApiUtil.java</supportingFilesToGenerate>
        <configOptions>
          <delegatePattern>true</delegatePattern>
          <useBeanValidation>true</useBeanValidation>
          <openApiNullable>false</openApiNullable>
          <documentationProvider>none</documentationProvider>
          <!-- Con Spring Boot 4: <useSpringBoot4>true</useSpringBoot4> -->
        </configOptions>
      </configuration>
    </execution>
  </executions>
</plugin>
```

- `inputSpec` es la ruta del contrato que registra `development.md`.
- **Procesadores:** con MapStruct antes que Lombok, el mapper no ve los
  *getters* ni el *builder* y la compilación falla con
  `Unmapped target properties`.
- `supportingFilesToGenerate` limita los ficheros auxiliares al que usan los
  delegados. Sin él se genera otra clase `@SpringBootApplication` y el
  empaquetado falla con `Unable to find a single main class`.
- `openApiNullable=false`: por defecto, un campo que admite nulos se genera
  como `JsonNullable<String>`, que exige otra dependencia y que MapStruct no
  sabe convertir. A cambio, no se distingue un campo ausente de uno nulo; si una
  operación `PATCH` lo necesita, consúltalo antes de cambiarlo.
- `documentationProvider=none` evita las anotaciones de Swagger. Si el
  proyecto publica la documentación con springdoc, quita la opción y añade su
  dependencia.
