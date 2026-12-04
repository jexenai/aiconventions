#!/usr/bin/env bash
# Escribe el bloque de comandos de test-runner y sincroniza sus permisos.
#
#   bash .claude/skills/regenerar-test-runner/scripts/generar-test-runner.sh \
#     --filas filas.md [--simular]
#   bash …/generar-test-runner.sh --vaciar     # deja el bloque «Sin generar.»
#
# Qué comando va en cada fila lo decide quien aplica
# la skill regenerar-test-runner; este script no interpreta la tabla "Comandos".
# Recibe las filas ya resueltas (en --filas o por la entrada estándar), una
# por línea con el formato de la tabla del bloque:
#
#   | Alcance | Parte | Comando | Directorio | Incluye | Condición |
#
# Comprueba su forma, las ordena por alcance, sustituye el contenido entre
# las marcas comandos-test-runner de .claude/agents/test-runner.md y, en
# permissions.allow de .claude/settings.json, quita las reglas de las filas
# anteriores y añade Bash(…) y PowerShell(…) de cada fila ejecutable. Sin
# filas válidas no hace nada: para dejar el bloque «Sin generar.» y quitar
# sus permisos hay que pedirlo con --vaciar.
#
# Salida: 0 hecho; 1 filas no válidas (no cambia nada); 2 error de uso;
# 3 bloque escrito pero permisos pendientes de editar a mano (sin node ni
# php).
set -eo pipefail
# shellcheck source=../../../lib/comun.sh
. "$(dirname "$0")/../../../lib/comun.sh"

agente=".claude/agents/test-runner.md"
ajustes=".claude/settings.json"
filas=""
simular=""
vaciar=""
while [ $# -gt 0 ]; do
  case "$1" in
    --filas) filas=${2:?falta el valor de --filas}; shift 2 ;;
    --agente) agente=${2:?falta el valor de --agente}; shift 2 ;;
    --ajustes) ajustes=${2:?falta el valor de --ajustes}; shift 2 ;;
    --simular) simular=1; shift ;;
    --vaciar) vaciar=1; shift ;;
    *) fallar "opción desconocida: $1" ;;
  esac
done

if [ ! -f "$agente" ]; then
  echo "omitido: no existe $agente"
  exit 0
fi
inicios=$(grep -c 'comandos-test-runner:inicio' "$agente" || true)
fines=$(grep -c 'comandos-test-runner:fin' "$agente" || true)
[ "$inicios" -eq 1 ] && [ "$fines" -eq 1 ] ||
  fallar "$agente debe tener una marca comandos-test-runner:inicio y una :fin"

if [ -n "$vaciar" ]; then
  [ -z "$filas" ] || fallar "--vaciar no admite --filas"
  entrada=""
elif [ -n "$filas" ]; then
  [ -f "$filas" ] || fallar "no existe $filas"
  entrada=$(cat "$filas")
elif [ ! -t 0 ]; then
  entrada=$(cat)
else
  fallar "indica las filas con --filas o por la entrada estándar, o usa --vaciar"
fi

orden_alcances="formato analisis compilar unit integration e2e prueba"
errores=()
f_alcance=() f_parte=() f_comando=() f_directorio=() f_incluye=() f_condicion=()

# Filas que ya escriben ficheros o corrigen: test-runner solo comprueba.
escribe_ficheros() {
  case " $1 " in
    *' --fix'* | *':fix'* | *' --write'* | *'spotless:apply'* | *'spotlessApply'* | \
    *' run format '*) return 0 ;;
  esac
  case "$1" in
    # En el kit de Laravel, «composer lint» corrige; «lint:check» comprueba.
    'composer lint' | 'composer lint '* | *' composer lint') return 0 ;;
    *pint*) case "$1" in *--test*) ;; *) return 0 ;; esac ;;
  esac
  return 1
}

# Celdas de una línea de tabla; deja en $c1…$c6 y devuelve 1 si no tiene seis.
leer_fila() {
  local linea=$1 barras resto
  barras=${linea//[^|]/}
  [ "${#barras}" -eq 7 ] || return 1
  IFS='|' read -r _ c1 c2 c3 c4 c5 c6 resto <<EOF
$linea
EOF
  normalizar "$resto"
  [ -z "$R" ]
}

numero=0
while IFS= read -r linea; do
  linea=${linea%$'\r'}
  numero=$((numero + 1))
  normalizar "$linea"
  [ -n "$R" ] || continue
  case "$R" in
    '|'*'|') ;;
    *) errores+=("línea $numero: no es una fila de tabla («| … |»)"); continue ;;
  esac
  if ! leer_fila "$R"; then
    errores+=("línea $numero: necesita seis columnas (Alcance, Parte, Comando, Directorio, Incluye, Condición) y ningún «|» dentro de una celda")
    continue
  fi
  normalizar "$c1"; alcance=$R
  # Cabecera y separador de la tabla.
  case "$alcance" in Alcance | -* | :-*) continue ;; esac
  normalizar "$c2"; parte=$R
  sin_formato "$c3"; comando=$R
  sin_formato "$c4"; directorio=$R
  normalizar "$c5"; incluye=$R
  normalizar "$c6"; condicion=$R
  for vacio in comando directorio incluye condicion; do
    case "${!vacio}" in '' | '-') printf -v "$vacio" '%s' '—' ;; esac
  done

  case " $orden_alcances " in
    *" $alcance "*) ;;
    *) errores+=("línea $numero: alcance «$alcance» no válido ($orden_alcances)") ;;
  esac
  [ -n "$parte" ] || errores+=("línea $numero: falta la parte")
  case "$condicion" in
    '—' | 'no aplica' | 'no ejecutar: '?* | 'requiere: '?*) ;;
    *) errores+=("línea $numero: condición «$condicion» no válida (—, no aplica, no ejecutar: <motivo> o requiere: <requisito>)") ;;
  esac
  if [ "$comando" = '—' ]; then
    [ "$condicion" = 'no aplica' ] ||
      errores+=("línea $numero: una fila sin comando solo puede llevar «no aplica»")
  else
    case "$comando" in
      'cd '*) errores+=("línea $numero: sin «cd» en el comando; la carpeta va en Directorio") ;;
    esac
    if escribe_ficheros "$comando"; then
      errores+=("línea $numero: «$comando» escribe o corrige ficheros; usa su variante de comprobación")
    fi
    if [ "$alcance" = prueba ]; then
      case "$comando" in
        *'{prueba}'*) ;;
        *) errores+=("línea $numero: la fila prueba necesita el marcador {prueba}") ;;
      esac
    fi
    case "$comando" in
      *'"{prueba}"'* | *"'{prueba}'"*) errores+=("línea $numero: {prueba} no va entre comillas") ;;
    esac
  fi
  for anterior in "${!f_alcance[@]}"; do
    if [ "${f_alcance[$anterior]}" = "$alcance" ] && [ "${f_parte[$anterior]}" = "$parte" ]; then
      errores+=("línea $numero: fila repetida para $alcance de $parte")
    fi
  done

  f_alcance+=("$alcance") f_parte+=("$parte") f_comando+=("$comando")
  f_directorio+=("$directorio") f_incluye+=("$incluye") f_condicion+=("$condicion")
done <<EOF
$entrada
EOF

if [ -z "$vaciar" ] && [ "${#f_alcance[@]}" -eq 0 ] && [ "${#errores[@]}" -eq 0 ]; then
  errores+=("no hay ninguna fila; para dejar el bloque «Sin generar.» usa --vaciar")
fi
if [ "${#errores[@]}" -gt 0 ]; then
  echo "Filas no válidas; no se ha cambiado nada:" >&2
  printf '  - %s\n' "${errores[@]}" >&2
  exit 1
fi

# Reglas de permiso de una fila ejecutable, una por línea.
reglas_de() {
  local alcance=$1 comando=$2 condicion=$3 base
  [ "$comando" != '—' ] || return 0
  case "$condicion" in 'no aplica'* | 'no ejecutar'*) return 0 ;; esac
  case "$comando" in
    *'{prueba}'*) base="${comando%%\{prueba\}*}*" ;;
    *) base=$comando ;;
  esac
  printf 'Bash(%s)\nPowerShell(%s)\n' "$base" "$base"
}

# Bloque nuevo, en el orden de los alcances y, dentro de cada uno, de la
# entrada.
bloque=""
reglas_nuevas=""
for alcance in $orden_alcances; do
  for i in "${!f_alcance[@]}"; do
    [ "${f_alcance[$i]}" = "$alcance" ] || continue
    bloque+="| $alcance | ${f_parte[$i]} | ${f_comando[$i]} | ${f_directorio[$i]} | ${f_incluye[$i]} | ${f_condicion[$i]} |"$'\n'
    reglas_nuevas+=$(reglas_de "$alcance" "${f_comando[$i]}" "${f_condicion[$i]}")$'\n'
  done
done
if [ -n "$bloque" ]; then
  bloque="| Alcance | Parte | Comando | Directorio | Incluye | Condición |"$'\n'"| ------- | ----- | ------- | ---------- | ------- | --------- |"$'\n'"$bloque"
else
  bloque="Sin generar."$'\n'
fi

# Reglas del bloque anterior, para quitar las que ya no estén.
reglas_anteriores=""
dentro=""
while IFS= read -r linea; do
  linea=${linea%$'\r'}
  case "$linea" in
    *'comandos-test-runner:inicio'*) dentro=1; continue ;;
    *'comandos-test-runner:fin'*) break ;;
  esac
  [ -n "$dentro" ] || continue
  normalizar "$linea"
  case "$R" in '|'*'|') ;; *) continue ;; esac
  leer_fila "$R" || continue
  normalizar "$c1"; alcance=$R
  case "$alcance" in Alcance | -* | :-* | '') continue ;; esac
  sin_formato "$c3"; comando=$R
  normalizar "$c6"; condicion=$R
  case "$comando" in '' | '-') comando='—' ;; esac
  reglas_anteriores+=$(reglas_de "$alcance" "$comando" "$condicion")$'\n'
done < "$agente"

cambios=""
while IFS= read -r regla; do
  [ -n "$regla" ] || continue
  case $'\n'"$reglas_nuevas" in
    *$'\n'"$regla"$'\n'*) ;;
    *) cambios+="-$regla"$'\n' ;;
  esac
done <<EOF
$reglas_anteriores
EOF
while IFS= read -r regla; do
  [ -n "$regla" ] && cambios+="+$regla"$'\n'
done <<EOF
$reglas_nuevas
EOF

if [ -n "$simular" ]; then
  echo "Simulación: no se ha cambiado nada."
  echo "Bloque:"
  printf '%s' "$bloque"
  echo "Permisos (- quitar, + añadir):"
  printf '%s' "$cambios"
  exit 0
fi

# Sustituye solo lo que hay entre las marcas.
temporal=$(mktemp "${agente}.XXXXXX")
bloque_fichero=$(mktemp "${agente}.bloque.XXXXXX")
trap 'rm -f "$temporal" "$bloque_fichero"' EXIT
printf '%s' "$bloque" > "$bloque_fichero"
awk -v bloque="$bloque_fichero" '
  /comandos-test-runner:inicio/ {
    print
    while ((getline linea < bloque) > 0) print linea
    saltar = 1
    next
  }
  /comandos-test-runner:fin/ { saltar = 0 }
  !saltar { print }
' "$agente" > "$temporal"
cat "$temporal" > "$agente"

echo "bloque: ${#f_alcance[@]} filas en $agente"

estado=0
printf '%s' "$cambios" | operacion_json permisos "$ajustes" || estado=$?
if [ "$estado" -eq 127 ]; then
  echo "pendiente: no hay node ni php para editar $ajustes. Edita a mano permissions.allow:"
  printf '%s' "$cambios" | sed -e 's/^-/  quitar: /' -e 's/^+/  añadir: /'
  exit 3
fi
exit "$estado"
