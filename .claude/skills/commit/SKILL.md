---
name: commit
description: Crea un commit Git siguiendo las convenciones y límites del proyecto. Úsalo siempre que el mensaje del usuario contenga la palabra «commit» o una variante («commits», «commitea», «commitear») y pueda querer crear uno, aunque no lo pida de forma explícita, como en «arregla el test y commit», y también cuando pida con otras palabras guardar los cambios en Git («guarda los cambios en git», «versiona esto»); la skill valora la intención antes de actuar. No lo uses porque una tarea haya terminado, ni si solo se habla de commits (historial, revisar uno existente, editar esta skill).
---

# Crear un commit

La petición de commit no autoriza a hacer push, publicar, desplegar ni incluir
cambios ajenos al alcance indicado.

## Intención

El mensaje del usuario debe mencionar «commit» o una variante, o pedir con
otras palabras que los cambios se guarden en Git. Sin eso, no crees un commit
ni lo deduzcas de que la tarea haya terminado. Que aparezca la palabra
tampoco basta: decide por el sentido del mensaje. Si otro
procedimiento del proyecto remite a esta skill, su autorización sustituye a
esta comprobación.

| Intención | Ejemplos | Qué hacer |
| --------- | -------- | --------- |
| Quiere un commit | «commit», «esto ya está para commit», «arregla el test y commit», «guarda los cambios en git» | Sigue el procedimiento sin pedir confirmación. Si el mensaje incluye otra tarea, termínala antes |
| Dudosa | «¿hacemos commit?», «quizá tocaría un commit», «guarda los cambios» sin nombrar Git | Pregunta en una frase si lo creas y no toques el staging hasta que responda |
| No quiere un commit | «¿qué hizo el último commit?», «no hagas commit todavía», «edita la skill commit» | No crees el commit; atiende lo que pide |

La autorización vale para ese commit, no para los siguientes.

## Preparación

1. Revisa `git status`, el resumen de cambios y el historial reciente para
   conocer el estado real y las convenciones del repositorio.
2. Examina el diff necesario para entender los cambios de texto. Evita cargar
   contenido binario completo cuando el resumen y los nombres sean suficientes.
3. Comprueba si aparecen secretos, credenciales, datos personales, archivos de
   entorno o artefactos que no deban versionarse. Detén su inclusión e informa
   al usuario si existe algún riesgo.
4. Distingue los cambios de la tarea de modificaciones previas o ajenas. Si el
   alcance del commit no puede determinarse con seguridad, acláralo antes de
   preparar el área de staging.

## Preparación del commit

1. Añade explícitamente las rutas que pertenecen al commit. No uses `git add .`
   ni `git add -A` sin haber verificado antes todo su alcance.
2. Revisa `git status` y `git diff --cached` después del staging. Confirma que
   no falte ningún archivo necesario y que no se haya incluido nada accidental.
3. Ejecuta `git diff --cached --check` para detectar errores de whitespace.
4. Respeta las comprobaciones obligatorias del proyecto y los hooks de Git. No
   los desactives para conseguir que el commit termine correctamente.
5. No ejecutes pruebas si la última comprobación de este mismo árbol (la
   conversación lo muestra) fue correcta y no hay cambios posteriores en los
   ficheros que van al commit. Ejecútalas solo si no hay comprobación previa,
   falló, o el árbol cambió después. Un hook de Git que ejecute pruebas sigue
   su curso.

## Mensaje

Sigue Conventional Commits salvo que el repositorio documente otra convención:

```text
<tipo>[(ámbito opcional)]: <resumen>

<descripción breve opcional>
```

- Selecciona el tipo por el propósito principal del cambio: `feat`, `fix`,
  `docs`, `chore`, `refactor`, `style`, `test`, `build`, `ci`, `perf` o `revert`.
- Usa un ámbito solo cuando ayude a localizar claramente el área afectada.
- Redacta un resumen concreto, sin punto final y en el idioma establecido por
  el proyecto.
- Añade cuerpo cuando sea útil explicar qué cambió, efectos relevantes,
  migraciones o relación con una especificación o tarea.
- No añadas trailers de autoría, modelos o herramientas salvo que el usuario o
  las normas del repositorio lo exijan expresamente.

Cuando el mensaje tenga cuerpo o caracteres que puedan sufrir por el shell,
escríbelo en UTF-8 y usa `git commit -F <archivo>`.

## Verificación

Después del commit:

1. Comprueba `git status` para identificar lo que haya quedado pendiente.
2. Revisa el mensaje creado con `git log -1 --pretty=%B`.
3. Informa del commit resultante y de cualquier cambio que se haya dejado fuera
   deliberadamente.

## Límites

- No crees commits vacíos.
- No hagas `git push` como parte de este procedimiento.
- No uses `--amend`, `--no-verify` ni desactives la firma sin petición explícita.
- Si un hook falla, comprueba primero si el commit llegó a crearse antes de
  corregir y reintentar. No reescribas historial por iniciativa propia.
