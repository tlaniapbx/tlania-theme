<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo-horizontal-fondo-oscuro-640.png">
    <img src="docs/images/logo-horizontal-640.png" alt="Logotipo de Tlania PBX: emblema de la T con greca y el nombre TLANIA PBX" width="420">
  </picture>
</p>

<h1 align="center">Temas web de Tlania</h1>

<p align="center">
  <strong>La cara de la consola de administración de Tlania.</strong><br>
  Parte de <strong>Tlania</strong> · Basado en <strong>Issabel 5</strong> · Software libre<br>
  <strong>Versión 0.1.0 (beta)</strong>
</p>

> **Versión beta.** Tlania funciona de punta a punta y las funciones de la versión 0.1.0 ya están
> definidas, pero sigue en pruebas y corrección de errores: todavía puede cambiar y tener errores.
> Recomendamos probarla en equipos de prueba y no en una central que esté dando servicio. Los
> comentarios y reportes de errores son bienvenidos.

<p align="center">
  <img src="docs/images/greca_escalonada_piramide.png" alt="" width="820">
</p>

## ¿Qué es?

Este repositorio contiene los dos temas web de la consola de administración de Tlania, con el
diseño «México Claro»:

| Tema | Aspecto | Uso |
|---|---|---|
| `tlania` | Fondo blanco | Tema predeterminado |
| `tlania3` | El mismo diseño con contraste en negro (modo oscuro) | Opcional |

Cada tema es independiente y trae todo lo propio: plantillas (`_common/`), `themesetup.php`,
hojas de estilo, JavaScript, fuentes, logotipos, iconos, grecas y la mascota Tania. Del
framework de Tlania solo usan lo que comparten todos los temas: jQuery y jQuery UI,
`libs/js/base.js`, `libs/js/iframe.js`, el sticky note y Font Awesome.

## ¿Qué permite hacer?

- **Una consola clara y legible**, con menú lateral, barra superior, ruta de navegación y
  estados vacíos con Tania.
- **Modo oscuro** con el tema `tlania3`, con el mismo diseño y los colores de contraste en negro.
- **Funciona sin Internet:** las fuentes (Inter e IBM Plex Mono), los iconos y las imágenes van
  dentro del tema; ningún tema carga recursos de servidores externos.
- **Rutas relativas:** las plantillas usan `{$WEBPATH}themes/{$THEMENAME}/`, el CSS usa `../`,
  `themesetup.php` usa el nombre de su carpeta y el JavaScript calcula la carpeta del tema a
  partir de la ubicación de su propio archivo. No hay nombres de tema, servidores ni rutas
  absolutas fijas.

## Cómo obtenerlo

Viene incluido en Tlania. Se instala con la **imagen de instalación (ISO)** o con la
**instalación por red** sobre un Debian 13 recién instalado; las instrucciones, descargas y el
manual del usuario están en [tlania-distro](https://github.com/tlaniapbx/tlania-distro).

En un sistema Tlania ya instalado, el paquete `tlania-theme` instala los dos temas en
`/var/www/html/themes/tlania` y `/var/www/html/themes/tlania3`:

```sh
apt install tlania-theme
```

### Elegir el tema

Entre a la consola web como administrador y abra **Sistema → Preferencias → Temas**. Elija
`tlania` (claro) o `tlania3` (oscuro) y guarde; el cambio se ve al recargar la página.

## Mantenimiento

Los dos temas comparten el mismo diseño: **aplique cada corrección en ambos**. Solo difieren en:

- el atributo `data-tl-mode="dark"` y la etiqueta `theme-color` de las cuatro plantillas
  `_common/index.tpl`, `_common/login.tpl`, `_common/popup.tpl` y `_common/help.tpl`;
- el comentario de `themesetup.php`.

Los colores oscuros están en `css/tlania-dark.css`, presente en los dos temas. La prueba
`tests/themes_test.sh` comprueba que los dos temas tengan los mismos archivos y que solo esos
cinco sean distintos.

## Sobre qué funciona

Tlania usa una base moderna y con soporte a largo plazo: **Debian 13**, **Asterisk 24 LTS**,
**PHP 8.4** y **MariaDB**.

Tlania sigue [Versionado Semántico](https://semver.org/lang/es/): la versión actual es una
versión beta y **1.0.0** será la primera versión estable. Los detalles están en el README de
[tlania-distro](https://github.com/tlaniapbx/tlania-distro#versiones).

## Basado en Issabel 5

Los temas siguen el contrato de plantillas de los temas de **Issabel 5** (las plantillas de
`_common/` y `themesetup.php`). Se conservan las licencias y los avisos de autoría del software
original.

## El proyecto Tlania

Los temas web son una de las piezas del proyecto, que vive en
[github.com/tlaniapbx](https://github.com/tlaniapbx): la consola web
([tlaniaPBX](https://github.com/tlaniapbx/tlaniaPBX)), el framework
([tlania-framework](https://github.com/tlaniapbx/tlania-framework)), los módulos (reportes,
seguridad, correo, sistema y más), el motor de telefonía, las voces de Tania y la distribución
completa con su instalador y su manual ([tlania-distro](https://github.com/tlaniapbx/tlania-distro)).

**Para desarrolladores:** la guía para contribuir está en [CONTRIBUTING.md](CONTRIBUTING.md).

## Sobre este repositorio

Contiene los dos temas en `setup/var/www/html/themes/` (`tlania` y `tlania3`), las pruebas en `tests/`,
la documentación legal en `docs/legal/` y el empaquetado en `debian/`. Produce un único paquete de
Debian, `tlania-theme`, que instala los dos temas. Las pruebas de `tests/` se ejecutan con
`bash tests/<nombre>_test.sh` desde la raíz del repositorio; la integración continua
(`.github/ci/deb13.sh`) además construye el paquete en un contenedor `debian:13` y lo instala. Reporte
los problemas en los [Issues](https://github.com/tlaniapbx/tlania-theme/issues) de este repositorio.

## Licencia

La licencia de cada archivo es la que indica su propia cabecera; los archivos sin cabecera se
anotan en `REUSE.toml`. El código de Tlania de los temas es GPL-2.0-or-later (algunos archivos,
según su cabecera, GPL-2.0-only); los componentes de terceros incluidos conservan su propia
licencia (MIT, SIL Open Font License 1.1 y CC BY 4.0) y la lista completa está en
`THIRD_PARTY.md`. El arte de Tlania (logotipos, grecas, la mascota Tania) no tiene licencia
determinada (`LicenseRef-Tlania-Unresolved`).

Ver también `LICENSE`, `NOTICE`, `COPYRIGHT.md`, `docs/legal/PROVENANCE.md` y las cabeceras de
cada archivo.

Tlania se distribuye con paquetes de Debian 13; Tlania no es Debian ni está respaldada por el
proyecto Debian.

## Aviso sobre terceros

Todos los nombres de productos y empresas son marcas comerciales™ o marcas registradas® de sus
respectivos titulares; su uso no implica afiliación ni respaldo. ASTERISK y DAHDI son marcas
registradas de Digium, Inc. Font Awesome es una marca de Fonticons, Inc.

## Créditos

Tlania está basada en [Issabel 5](https://www.issabel.org/) y es software de código abierto.
Este repositorio conserva las licencias y los avisos de copyright del software original.

Los temas incluyen Bootstrap 3.4.1, jQuery Validation, LoadingOverlay y font-awesome-animation
(MIT), las fuentes Inter e IBM Plex Mono (SIL Open Font License 1.1) y pictogramas derivados de
Font Awesome Free (CC BY 4.0, Fonticons, Inc.).

Tlania es desarrollada por **Evert Daniel Romero Garrido**
([tlaniapbx@gmail.com](mailto:tlaniapbx@gmail.com)).
