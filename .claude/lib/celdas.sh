#!/usr/bin/env bash
# Lectura de celdas de las tablas Markdown, común al hook de test-runner y al
# script de regenerar-test-runner que genera su bloque. Tienen que leerlas
# igual: si no, el hook bloquearía comandos que el generador dio por buenos.
# Se incluye con «.».
#
# Las funciones dejan el resultado en $R en lugar de imprimirlo: en Windows
# cada subproceso cuesta décimas de segundo y el hook se ejecuta en cada
# comando.

# Quita espacios de los extremos y junta los repetidos.
normalizar() {
  local IFS=$' \t\r\n'
  set -f
  # shellcheck disable=SC2086
  set -- $1
  set +f
  IFS=' '
  R="$*"
}

# Como normalizar y, además, quita las comillas inversas de una celda.
sin_formato() {
  normalizar "$1"
  R=${R#\`}
  R=${R%\`}
}
