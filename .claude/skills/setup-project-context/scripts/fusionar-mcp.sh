#!/usr/bin/env bash
# Fusiona un servidor MCP declarado por el stack en .mcp.json.
#
#   bash .claude/skills/setup-project-context/scripts/fusionar-mcp.sh \
#     --nombre dsjex --servidor '{"type":"http","url":"https://…/mcp/"}'
#
# --servidor es la clave «server» de la entrada de context.mcp, en JSON.
# Crea .mcp.json si falta y conserva los servidores que ya hubiera. Si ya
# existe uno con ese nombre y es distinto, no lo sustituye: informa del
# conflicto. No aprueba ni arranca el servidor.
set -eo pipefail
# shellcheck source=../../../lib/comun.sh
. "$(dirname "$0")/../../../lib/comun.sh"

fichero=".mcp.json"
nombre=""
servidor=""
while [ $# -gt 0 ]; do
  case "$1" in
    --nombre) nombre=${2:?falta el valor de --nombre}; shift 2 ;;
    --servidor) servidor=${2:?falta el valor de --servidor}; shift 2 ;;
    --fichero) fichero=${2:?falta el valor de --fichero}; shift 2 ;;
    *) fallar "opción desconocida: $1" ;;
  esac
done
[ -n "$nombre" ] || fallar "falta --nombre"
[ -n "$servidor" ] || fallar "falta --servidor"

estado=0
operacion_json mcp "$fichero" "$nombre" "$servidor" || estado=$?
if [ "$estado" -eq 127 ]; then
  echo "pendiente: no hay node ni php para editar $fichero."
  echo "  Añade a mano bajo \"mcpServers\" la clave \"$nombre\" con: $servidor"
  exit 3
fi
exit "$estado"
