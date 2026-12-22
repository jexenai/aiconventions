# Pendiente: Laravel con Inertia

Anexo de [liberar-version](SKILL.md).

Sin implementar hasta probarlo en un proyecto real. El procedimiento está
probado con React y Vite consumiendo una API REST. Con Inertia cambia:

1. **Datos de las capturas.** No hay API que simular: los datos llegan en la
   respuesta de Laravel. Habrá que arrancar Laravel contra una SQLite propia
   de las capturas (`database/manual.sqlite`, con `--env=manual`) rellenada
   por un seeder de datos ficticios (`ManualSeeder`), y servirlo con
   `php artisan serve`. `migrate:fresh` solo puede ejecutarse contra esa
   base. El seeder es código del proyecto: pedir permiso antes de crearlo.
2. **Perfiles.** Con el modo SSO local de la plantilla (`SSO_MODE=local`),
   cada perfil se fija con `page.setExtraHTTPHeaders` y las cabeceras
   `users` y `profiles`. Ese modo solo se activa en el servidor de capturas.
3. **Salida.** Apache publica `public/`: el manual va en `public/manual/`,
   que hay que añadir a `.gitignore`. El `.htaccess` de Laravel sirve los
   ficheros existentes, así que `/manual/` no necesita configuración. Las
   rutas que choquen se comprueban con `php artisan route:list --path=manual`.
4. **Logo y favicon.** No apuntar `vite.publicDir` a `public/`: copiaría
   `index.php`, `.htaccess`, `build/` y el propio manual. Usar la subcarpeta
   de imágenes o copiar solo el logo.
5. **Requisitos extra.** PHP y dependencias de Composer instaladas, y que no
   exista `public/hot`: con él, Laravel sirve los assets desde el servidor de
   desarrollo de Vite y las capturas vuelven a fallar por tiempo. Si el kit
   trae SSR, las capturas funcionan sin su servidor.
