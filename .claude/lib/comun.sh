#!/usr/bin/env bash
# Funciones comunes de los scripts de las skills (setup y regenerar-test-runner).
# Se incluye con «.».

fallar() {
  echo "Error: $*" >&2
  exit 2
}

# normalizar y sin_formato: las mismas que usa el hook de test-runner para
# leer el bloque que genera generar-test-runner.sh.
# shellcheck source=celdas.sh
. "$(dirname "${BASH_SOURCE[0]}")/celdas.sh"

# Ejecuta una operación JSON (permisos o mcp) con node o, si no hay, con php.
# Devuelve 127 si no hay ninguno de los dos: quien llama indica entonces la
# edición que hay que hacer a mano.
operacion_json() {
  local carpeta
  carpeta="$(dirname "${BASH_SOURCE[0]}")/json"
  if command -v node >/dev/null 2>&1; then
    node "$carpeta/operaciones.js" "$@"
  elif command -v php >/dev/null 2>&1; then
    php "$carpeta/operaciones.php" "$@"
  else
    return 127
  fi
}
