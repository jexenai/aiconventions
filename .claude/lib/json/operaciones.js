// Operaciones JSON de los scripts de las skills. Equivale a operaciones.php:
// los scripts usan este fichero si hay node y aquel si solo hay php.
//
//   node operaciones.js permisos <settings.json>
//     Lee de la entrada estándar una regla por línea: «-Regla» la quita de
//     permissions.allow y «+Regla» la añade al final si no está. No toca
//     las demás reglas ni el resto del fichero.
//
//   node operaciones.js mcp <.mcp.json> <nombre> <servidor en JSON>
//     Añade el servidor bajo mcpServers. Si ya hay uno con ese nombre y es
//     igual, no cambia nada; si es distinto, lo conserva e informa del
//     conflicto.
"use strict";

const fs = require("fs");

function fallo(mensaje) {
  console.error(mensaje);
  process.exit(2);
}

function leer(fichero, porDefecto) {
  if (!fs.existsSync(fichero)) return porDefecto;
  const texto = fs.readFileSync(fichero, "utf8").replace(/^﻿/, "");
  try {
    return JSON.parse(texto);
  } catch (error) {
    fallo(`${fichero} no es JSON válido: ${error.message}`);
  }
}

function escribir(fichero, objeto) {
  fs.writeFileSync(fichero, JSON.stringify(objeto, null, 2) + "\n");
}

function esObjeto(valor) {
  return valor !== null && typeof valor === "object" && !Array.isArray(valor);
}

// Forma canónica para comparar dos objetos sin depender del orden de claves.
function canonico(valor) {
  if (Array.isArray(valor)) return "[" + valor.map(canonico).join(",") + "]";
  if (esObjeto(valor)) {
    return "{" + Object.keys(valor).sort()
      .map((clave) => JSON.stringify(clave) + ":" + canonico(valor[clave]))
      .join(",") + "}";
  }
  return JSON.stringify(valor);
}

function permisos(fichero) {
  const ajustes = leer(fichero, {});
  if (!esObjeto(ajustes)) fallo(`${fichero} no contiene un objeto JSON`);
  if (ajustes.permissions === undefined) ajustes.permissions = {};
  if (!esObjeto(ajustes.permissions)) fallo(`permissions de ${fichero} no es un objeto`);
  const actuales = ajustes.permissions.allow === undefined ? [] : ajustes.permissions.allow;
  if (!Array.isArray(actuales)) fallo(`permissions.allow de ${fichero} no es una lista`);

  const quitar = new Set();
  const anadir = [];
  for (const linea of fs.readFileSync(0, "utf8").split(/\r?\n/)) {
    if (linea.startsWith("-") && linea.length > 1) quitar.add(linea.slice(1));
    else if (linea.startsWith("+") && linea.length > 1) anadir.push(linea.slice(1));
  }

  const resultado = actuales.filter((regla) => !quitar.has(regla));
  const quitadas = actuales.length - resultado.length;
  let anadidas = 0;
  for (const regla of anadir) {
    if (!resultado.includes(regla)) {
      resultado.push(regla);
      anadidas += 1;
    }
  }
  ajustes.permissions.allow = resultado;
  escribir(fichero, ajustes);
  console.log(`permisos: ${anadidas} añadidas, ${quitadas} quitadas`);
}

function mcp(fichero, nombre, servidorTexto) {
  if (!nombre) fallo("falta el nombre del servidor");
  let servidor;
  try {
    servidor = JSON.parse(servidorTexto);
  } catch (error) {
    fallo(`la configuración del servidor no es JSON válido: ${error.message}`);
  }
  if (!esObjeto(servidor)) fallo("la configuración del servidor debe ser un objeto JSON");

  const configuracion = leer(fichero, { mcpServers: {} });
  if (!esObjeto(configuracion)) fallo(`${fichero} no contiene un objeto JSON`);
  if (configuracion.mcpServers === undefined) configuracion.mcpServers = {};
  if (!esObjeto(configuracion.mcpServers)) fallo(`mcpServers de ${fichero} no es un objeto`);

  const actual = configuracion.mcpServers[nombre];
  if (actual === undefined) {
    configuracion.mcpServers[nombre] = servidor;
    escribir(fichero, configuracion);
    console.log(`añadido: ${nombre}`);
  } else if (canonico(actual) === canonico(servidor)) {
    console.log(`sin cambios: ${nombre}`);
  } else {
    console.log(`conflicto: ${nombre} (se conserva el existente)`);
    console.log(`  existente: ${JSON.stringify(actual)}`);
    console.log(`  declarado: ${JSON.stringify(servidor)}`);
  }
}

const [operacion, fichero, ...argumentos] = process.argv.slice(2);
if (!fichero) fallo("uso: operaciones.js permisos|mcp <fichero> [...]");
if (operacion === "permisos") permisos(fichero);
else if (operacion === "mcp") mcp(fichero, argumentos[0], argumentos[1]);
else fallo(`operación desconocida: ${operacion}`);
