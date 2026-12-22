#!/usr/bin/env bash
# Retira de la plantilla lo de los stacks que el proyecto no usa.
#
#   bash .claude/skills/setup-project-context/scripts/retirar-stacks.sh \
#     --java no --php si --react si --oracle si --inertia si \
#     --diseno si --openspec pendiente [--primera-adopcion] [--simular]
#
# Cada opción vale si, no o pendiente, según las respuestas del guion
# (retirar-stacks.md dice de qué pregunta sale cada una). Solo una respuesta
# «Confirmada» da si o no; el resto es pendiente. Todas son obligatorias.
#
# Un componente se retira solo si su condición es «no», hay commit de
# referencia y ninguno de sus artefactos tiene cambios locales ni está
# fuera de Git. Si no, se conserva y se marca Pendiente. Con
# --primera-adopcion (el setup nunca se ha ejecutado), lo que está fuera de
# Git es la copia de la plantilla sin modificar y se retira aunque no haya
# commit; lo versionado se sigue comprobando. Escribe en la
# salida la tabla de la sección "Stacks" del informe y las referencias a
# lo retirado que quedan sin la salvedad «si existe».
set -eo pipefail
# shellcheck source=../../../lib/comun.sh
. "$(dirname "$0")/../../../lib/comun.sh"

r_java="" r_php="" r_react="" r_oracle="" r_inertia="" r_diseno="" r_openspec=""
simular="" primera=""
while [ $# -gt 0 ]; do
  case "$1" in
    --java | --php | --react | --oracle | --inertia | --diseno | --openspec)
      valor=${2:-}
      case "$valor" in si | no | pendiente) ;; *) fallar "$1 debe valer si, no o pendiente" ;; esac
      printf -v "r_${1#--}" '%s' "$valor"
      shift 2 ;;
    --simular) simular=1; shift ;;
    --primera-adopcion) primera=1; shift ;;
    *) fallar "opción desconocida: $1" ;;
  esac
done
for clave in java php react oracle inertia diseno openspec; do
  variable="r_$clave"
  [ -n "${!variable}" ] || fallar "falta --$clave"
done

# Lógica de tres valores: si, no o pendiente.
y() {
  local resultado=si valor
  for valor in "$@"; do
    case "$valor" in
      no) echo no; return ;;
      pendiente) resultado=pendiente ;;
    esac
  done
  echo "$resultado"
}
o() {
  local resultado=no valor
  for valor in "$@"; do
    case "$valor" in
      si) echo si; return ;;
      pendiente) resultado=pendiente ;;
    esac
  done
  echo "$resultado"
}
negar() {
  case "$1" in si) echo no ;; no) echo si ;; *) echo pendiente ;; esac
}

java=$r_java php=$r_php react=$r_react
backend=$(o "$java" "$php")
# OpenSpec solo se retira con «No se usa»; pendiente se conserva.
openspec=$([ "$r_openspec" = no ] && echo no || echo si)

# Componente | condición para conservarlo | artefactos (rutas, y secciones
# «seccion:<fichero>:<marca>» o líneas «linea:<fichero>:<texto>»).
componentes=(
  "Spring Boot|$java|.claude/rules/java .claude/agents/java-reviewer.md .claude/skills/springboot-security .claude/skills/springboot-tdd .claude/skills/jpa-patterns .claude/skills/openapi-mapstruct"
  "Laravel|$php|.claude/rules/php .claude/agents/php-reviewer.md .claude/skills/laravel-security .claude/skills/laravel-tdd .claude/skills/laravel-patterns seccion:.ai/project/development.md:laravel"
  "Oracle|$r_oracle|.claude/rules/java/oracle.md .claude/rules/php/oracle.md"
  "React|$react|.claude/rules/react .claude/agents/react-reviewer.md .claude/skills/react-testing .claude/skills/frontend-a11y .claude/skills/e2e-testing"
  "SPA en Apache|$(y "$react" "$(negar "$php")")|.claude/skills/apache-spa"
  "Backend|$backend|.claude/rules/comun/seguridad.md .claude/rules/comun/organizacion-backend.md .claude/skills/api-design seccion:.ai/project/development.md:backend"
  "Contrato con SPA|$(y "$(o "$react" "$backend")" "$(negar "$r_inertia")")|.claude/skills/contract-first"
  "Inertia|$(y "$php" "$react" "$r_inertia")|.claude/rules/inertia"
  "Manual de usuario|$react|.claude/skills/liberar-version linea:.claude/skills/README.md:](liberar-version/SKILL.md)"
  "Sistema de diseño|$r_diseno|seccion:.ai/project/development.md:diseno"
  "OpenSpec|$openspec|.claude/skills/leer-requisitos seccion:.ai/project/development.md:openspec"
)

hay_base=""
git rev-parse --verify -q HEAD >/dev/null 2>&1 && hay_base=1

# Quita las líneas entre <!-- stack:<marca>:inicio --> y :fin, ambas
# incluidas. Devuelve 1 si no encuentra las dos marcas.
quitar_seccion() {
  local fichero=$1 marca=$2 temporal
  [ -f "$fichero" ] || return 1
  grep -q "<!-- stack:$marca:inicio -->" "$fichero" && grep -q "<!-- stack:$marca:fin -->" "$fichero" || return 1
  temporal=$(mktemp "$fichero.XXXXXX")
  awk -v inicio="<!-- stack:$marca:inicio -->" -v fin="<!-- stack:$marca:fin -->" '
    index($0, inicio) { saltar = 1; next }
    index($0, fin) { saltar = 0; next }
    !saltar { print }
  ' "$fichero" > "$temporal"
  cat "$temporal" > "$fichero"
  rm -f "$temporal"
}

quitar_linea() {
  local fichero=$1 texto=$2 temporal
  [ -f "$fichero" ] || return 1
  grep -qF -- "$texto" "$fichero" || return 1
  temporal=$(mktemp "$fichero.XXXXXX")
  grep -vF -- "$texto" "$fichero" > "$temporal" || true
  cat "$temporal" > "$fichero"
  rm -f "$temporal"
}

echo "| Componente | Estado | Motivo |"
echo "| ---------- | ------ | ------ |"
retirados=()
for entrada in "${componentes[@]}"; do
  IFS='|' read -r nombre condicion artefactos <<<"$entrada"

  if [ "$condicion" = si ]; then
    echo "| $nombre | Conservado | Lo usa el proyecto |"
    continue
  fi
  if [ "$condicion" = pendiente ]; then
    echo "| $nombre | Pendiente | Depende de una respuesta sin confirmar |"
    continue
  fi

  # Rutas que existen, para comprobarlas antes de borrar nada.
  rutas=()
  for artefacto in $artefactos; do
    case "$artefacto" in seccion:* | linea:*) continue ;; esac
    [ -e "$artefacto" ] && rutas+=("$artefacto")
  done

  # En la primera adopción, lo que no está en Git es la copia de la
  # plantilla, sin modificar: se puede retirar sin referencia. Lo versionado
  # se comprueba siempre.
  if [ -z "$hay_base" ] && [ -z "$primera" ]; then
    echo "| $nombre | Pendiente | Sin commit de referencia: no se puede comprobar que no tenga cambios locales |"
    continue
  fi
  bloqueo=""
  for ruta in ${rutas[@]+"${rutas[@]}"}; do
    [ -n "$hay_base" ] || continue
    if [ -z "$(git ls-files -- "$ruta")" ]; then
      [ -n "$primera" ] && continue
      bloqueo="\`$ruta\` no está versionado: no hay referencia para comprobar cambios locales"
      break
    fi
    if [ -n "$(git status --porcelain --untracked-files=all -- "$ruta")" ]; then
      bloqueo="\`$ruta\` tiene cambios locales"
      break
    fi
  done
  if [ -n "$bloqueo" ]; then
    echo "| $nombre | Pendiente | $bloqueo |"
    continue
  fi

  avisos=()
  if [ -z "$simular" ]; then
    for ruta in ${rutas[@]+"${rutas[@]}"}; do
      rm -rf -- "$ruta"
    done
    for artefacto in $artefactos; do
      case "$artefacto" in
        seccion:*)
          resto=${artefacto#seccion:}
          quitar_seccion "${resto%:*}" "${resto##*:}" ||
            avisos+=("sin las marcas stack:${resto##*:} en ${resto%:*}") ;;
        linea:*)
          resto=${artefacto#linea:}
          quitar_linea "${resto%%:*}" "${resto#*:}" ||
            avisos+=("línea no encontrada en ${resto%%:*}") ;;
      esac
    done
  fi
  motivo="No lo usa el proyecto"
  [ -n "$simular" ] && motivo="$motivo (simulación: no se ha borrado)"
  # Un componente que solo tiene secciones avisa arriba si no las encuentra.
  [ "${#rutas[@]}" -gt 0 ] || [ "${artefactos#seccion:}" != "$artefactos" ] || motivo="$motivo; no quedaba ningún artefacto"
  [ "${#avisos[@]}" -eq 0 ] || motivo="$motivo; revisar: ${avisos[*]}"
  echo "| $nombre | Retirado | $motivo |"
  for artefacto in $artefactos; do
    case "$artefacto" in seccion:* | linea:*) continue ;; esac
    retirados+=("$artefacto")
  done
done

# Referencias a lo retirado que no llevan la salvedad «si existe».
[ "${#retirados[@]}" -gt 0 ] || exit 0
patrones=()
for ruta in "${retirados[@]}"; do
  nombre=${ruta##*/}
  case "$ruta" in
    .claude/rules/*/*.md) patrones+=("${ruta#.claude/}") ;;
    .claude/rules/*) patrones+=("${ruta#.claude/}/") ;;
    *) patrones+=("${nombre%.md}") ;;
  esac
done
lugares=()
[ -d .claude ] && lugares+=(.claude)
[ -f .ai/project/development.md ] && lugares+=(.ai/project/development.md)
[ "${#lugares[@]}" -gt 0 ] || exit 0
referencias=$(grep -rnF ${patrones[@]/#/-e } -- "${lugares[@]}" 2>/dev/null |
  grep -v 'si existe' | grep -v '^.claude/skills/setup-project-context/' || true)
if [ -n "$referencias" ]; then
  echo
  echo "Referencias a lo retirado sin la salvedad «si existe» (revisa si siguen teniendo sentido):"
  printf '%s\n' "$referencias" | sed 's/^/  /'
fi
