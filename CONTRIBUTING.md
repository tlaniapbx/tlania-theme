# Cómo contribuir a tlania-theme

Este repositorio sigue las reglas comunes de Tlania: [CONTRIBUTING.md de tlania-distro](https://github.com/tlaniapbx/tlania-distro/blob/main/CONTRIBUTING.md).
En resumen: una rama por cambio desde `main`, Conventional Commits, la prueba primero y la CI
en verde antes de fusionar el pull request. Los identificadores del código van en inglés; los
comentarios y la documentación, en español; los mensajes de commit, en inglés. Las
vulnerabilidades se reportan en privado, como indica [SECURITY.md](SECURITY.md).

## Los dos temas

Los temas `tlania` y `tlania3` (`setup/var/www/html/themes/`) comparten el mismo diseño:
aplique cada corrección en los dos. Solo difieren en `data-tl-mode="dark"` y `theme-color` de
`_common/{help,index,login,popup}.tpl` y en el comentario de `themesetup.php`;
`tests/themes_test.sh` lo comprueba. Ningún tema carga recursos con URL absoluta: las fuentes,
los iconos y las imágenes van dentro del tema.

## Construir y probar

La CI (`.github/workflows/deb13.yml`) ejecuta `.github/ci/deb13.sh` en un contenedor `debian:13`:
construye el paquete con `dpkg-buildpackage`, lo revisa con lintian, lo instala y ejecuta las
pruebas de `tests/` como usuario sin privilegios. Para ejecutarla en su equipo:

1. Clone este repositorio y, en el mismo directorio padre, los repositorios hermanos que clona
   la CI (`.github/workflows/deb13.yml`): `tlania-config_helpers`, `tlania-framework`, `tlania-system`, `tlania-email_admin`, `tlaniaPBX`, `tlania-pbx`, `tlania-reports`, `tlania-agenda`.
2. Desde ese directorio padre:

   ```sh
   docker run --rm --privileged -v "$PWD:/w" -w /w/tlania-theme debian:13 bash .github/ci/deb13.sh
   ```

3. El resultado queda en `ci-out/`: el `.deb`, el paquete fuente, el informe de lintian y la
   salida de las pruebas que fallaron.

Las pruebas que no necesitan el paquete se ejecutan directamente desde la raíz del repositorio:
`bash tests/themes_test.sh`, `bash tests/no_issabel_test.sh` y
`bash tests/no_external_endpoints_test.sh`.

## Más documentación

- Cómo está hecha Tlania, el mapa de repositorios y cómo se construye toda la distribución:
  [guía para desarrolladores](https://github.com/tlaniapbx/tlania-distro/blob/main/docs/desarrollo.md).
- Reglas para `debian/` (dependencias, plantillas, scripts del mantenedor, lintian, piuparts):
  [guía de empaquetado](https://github.com/tlaniapbx/tlania-distro/blob/main/docs/debian/packaging-guide.md).
