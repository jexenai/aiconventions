<?php
// Operaciones JSON de los scripts de las skills. Equivale a operaciones.js:
// los scripts usan aquel si hay node y este si solo hay php. Ver allí el uso.

function fallo(string $mensaje): never
{
    fwrite(STDERR, $mensaje . PHP_EOL);
    exit(2);
}

function leer(string $fichero, mixed $porDefecto): mixed
{
    if (!file_exists($fichero)) {
        return $porDefecto;
    }
    $texto = preg_replace('/^\xEF\xBB\xBF/', '', file_get_contents($fichero));
    $valor = json_decode($texto);
    if (json_last_error() !== JSON_ERROR_NONE) {
        fallo("$fichero no es JSON válido: " . json_last_error_msg());
    }
    return $valor;
}

// Objetos como stdClass para conservar {} vacíos; sangría de dos espacios,
// como la de node.
function escribir(string $fichero, mixed $valor): void
{
    $json = json_encode($valor, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    $json = preg_replace_callback('/^( +)/m', fn ($m) => str_repeat(' ', intdiv(strlen($m[1]), 2)), $json);
    file_put_contents($fichero, $json . "\n");
}

// Forma canónica para comparar dos valores sin depender del orden de claves.
function canonico(mixed $valor): string
{
    if (is_array($valor)) {
        return '[' . implode(',', array_map('canonico', $valor)) . ']';
    }
    if ($valor instanceof stdClass) {
        $claves = array_keys(get_object_vars($valor));
        sort($claves, SORT_STRING);
        $partes = array_map(fn ($clave) => json_encode((string) $clave) . ':' . canonico($valor->$clave), $claves);
        return '{' . implode(',', $partes) . '}';
    }
    return json_encode($valor, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
}

function permisos(string $fichero): void
{
    $ajustes = leer($fichero, new stdClass());
    if (!$ajustes instanceof stdClass) {
        fallo("$fichero no contiene un objeto JSON");
    }
    if (!isset($ajustes->permissions)) {
        $ajustes->permissions = new stdClass();
    }
    if (!$ajustes->permissions instanceof stdClass) {
        fallo("permissions de $fichero no es un objeto");
    }
    $actuales = $ajustes->permissions->allow ?? [];
    if (!is_array($actuales)) {
        fallo("permissions.allow de $fichero no es una lista");
    }

    $quitar = [];
    $anadir = [];
    foreach (preg_split('/\r?\n/', stream_get_contents(STDIN)) as $linea) {
        if (strlen($linea) > 1 && $linea[0] === '-') {
            $quitar[substr($linea, 1)] = true;
        } elseif (strlen($linea) > 1 && $linea[0] === '+') {
            $anadir[] = substr($linea, 1);
        }
    }

    $resultado = array_values(array_filter($actuales, fn ($regla) => !isset($quitar[$regla])));
    $quitadas = count($actuales) - count($resultado);
    $anadidas = 0;
    foreach ($anadir as $regla) {
        if (!in_array($regla, $resultado, true)) {
            $resultado[] = $regla;
            $anadidas++;
        }
    }
    $ajustes->permissions->allow = $resultado;
    escribir($fichero, $ajustes);
    echo "permisos: $anadidas añadidas, $quitadas quitadas" . PHP_EOL;
}

function mcp(string $fichero, ?string $nombre, ?string $servidorTexto): void
{
    if ($nombre === null || $nombre === '') {
        fallo('falta el nombre del servidor');
    }
    $servidor = json_decode($servidorTexto ?? '');
    if (json_last_error() !== JSON_ERROR_NONE) {
        fallo('la configuración del servidor no es JSON válido: ' . json_last_error_msg());
    }
    if (!$servidor instanceof stdClass) {
        fallo('la configuración del servidor debe ser un objeto JSON');
    }

    $configuracion = leer($fichero, (object) ['mcpServers' => new stdClass()]);
    if (!$configuracion instanceof stdClass) {
        fallo("$fichero no contiene un objeto JSON");
    }
    if (!isset($configuracion->mcpServers)) {
        $configuracion->mcpServers = new stdClass();
    }
    if (!$configuracion->mcpServers instanceof stdClass) {
        fallo("mcpServers de $fichero no es un objeto");
    }

    if (!property_exists($configuracion->mcpServers, $nombre)) {
        $configuracion->mcpServers->$nombre = $servidor;
        escribir($fichero, $configuracion);
        echo "añadido: $nombre" . PHP_EOL;
    } elseif (canonico($configuracion->mcpServers->$nombre) === canonico($servidor)) {
        echo "sin cambios: $nombre" . PHP_EOL;
    } else {
        $opciones = JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE;
        echo "conflicto: $nombre (se conserva el existente)" . PHP_EOL;
        echo '  existente: ' . json_encode($configuracion->mcpServers->$nombre, $opciones) . PHP_EOL;
        echo '  declarado: ' . json_encode($servidor, $opciones) . PHP_EOL;
    }
}

[, $operacion, $fichero] = $argv + [null, null, null];
if ($fichero === null) {
    fallo('uso: operaciones.php permisos|mcp <fichero> [...]');
}
match ($operacion) {
    'permisos' => permisos($fichero),
    'mcp' => mcp($fichero, $argv[3] ?? null, $argv[4] ?? null),
    default => fallo("operación desconocida: $operacion"),
};
