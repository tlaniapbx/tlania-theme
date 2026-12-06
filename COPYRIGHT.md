<!--
SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Copyright - tlania-theme

Este documento no constituye asesoría legal ni una certificación de cumplimiento legal. Los datos
provienen de las cabeceras de los archivos, de `NOTICE`, de `THIRD_PARTY.md` y de `REUSE.toml`;
los valores desconocidos se escriben `NOASSERTION`.

Tlania PBX es un proyecto independiente de código abierto basado en Issabel 5. Los avisos de
copyright originales se conservan sin cambios en cada archivo (el origen de este repositorio está
descrito en `docs/legal/PROVENANCE.md`). El titular del crédito de Tlania es Evert Daniel Romero
Garrido <tlaniapbx@gmail.com>; se registra solo para modificaciones propias verificadas o para
archivos originales, nunca para código de origen externo (*upstream*).

`T` es `setup/var/www/html/themes/{tlania,tlania3}` (los dos temas tienen los mismos archivos).

## Titulares por componente

| Componente | Titulares | Original o modificado | Licencia |
|---|---|---|---|
| T/css/tlania-*.css, T/js/tlania-shell.js, T/_common/help.tpl | 2026 Evert Daniel Romero Garrido | Original de Tlania | GPL-2.0-or-later (cabecera) |
| T/js/tlania-theme.js, T/js/tlania-charts.js | 2026 Evert Daniel Romero Garrido | Original de Tlania | GPL-2.0-only (cabecera) |
| T/themesetup.php | 2021 Issabel Foundation; 2026 Evert Daniel Romero Garrido | Contrato heredado de Issabel 5, reescrito por Tlania | GPL-2.0-only (cabecera) |
| T/_common/popup.tpl | 1997-2006 PaloSanto Solutions S.A.; 2026 Evert Daniel Romero Garrido | Heredado de Issabel, modificado por Tlania | GPL-2.0-only (cabecera) |
| T/_common/{_list,_shortcut,listcsv}.tpl | Issabel Foundation and contributors | Heredados sin cambios (idénticos a los temas de tlania-framework) | GPL-2.0-or-later (`REUSE.toml`) |
| T/_common/{_menu,index,login}.tpl, T/js/iframe-show-loader.js | Issabel Foundation and contributors; 2026 Evert Daniel Romero Garrido | Heredados, adaptados por Tlania | GPL-2.0-or-later (`REUSE.toml`) |
| Bootstrap, jQuery Validation, LoadingOverlay, font-awesome-animation | Ver `THIRD_PARTY.md` | De terceros (bootstrap.js con el parche de Issabel) | MIT |
| T/fonts/tlania/*.woff2 | The Inter Project Authors; IBM Corp. | De terceros, sin modificar | OFL-1.1 |
| T/images/tlania/iconos/ | Fonticons, Inc.; 2026 Evert Daniel Romero Garrido | Derivados de Font Awesome Free | CC-BY-4.0 |
| T/images/tlania/{logo,grecas,tania}/, favicon y apple-touch-icon | Evert Daniel Romero Garrido | Arte original de Tlania | Sin determinar (`LicenseRef-Tlania-Unresolved`) |
| otros archivos (debian/, CI, documentación sin cabecera) | NOASSERTION | Empaquetado de Tlania | Sin cabecera: licencia no determinada |

## Original y trabajo de Tlania

- **Original:** los temas siguen el contrato de plantillas de los temas de Issabel 5 (los
  archivos de `_common/` y `themesetup.php`); las plantillas heredadas conservan sus avisos.
- **Modificaciones de Tlania:** el diseño «México Claro» (hojas de estilo, JavaScript propio,
  plantillas adaptadas, iconos, grecas y la mascota Tania), el modo oscuro de `tlania3`, las
  pruebas, el empaquetado de Debian, la CI y la documentación, de Evert Daniel Romero Garrido.
- Los avisos de copyright, los autores, los titulares y los avisos de licencia originales se conservan sin cambios; no se quitó ni se reemplazó ninguno.
- El crédito de Tlania se añade solo para modificaciones verificadas o archivos originales, nunca para código heredado.
- El texto de la cabecera de cada archivo determina su licencia; las etiquetas de `LICENSE`, `NOTICE`, `README.md` y `debian/copyright` no la sustituyen.
- Los componentes de terceros conservan sus propios titulares y licencias (ver `THIRD_PARTY.md`).

## Archivos sin licencia determinada

Los archivos sin cabecera de licencia ni evidencia de terceros se asignan en `REUSE.toml` a
`LicenseRef-Tlania-Unresolved`: la licencia no está determinada y ese marcador no concede ninguna
licencia. El registro de casos pendientes está en `reports/license-audit/unresolved-licenses.csv`,
en el repositorio [tlania-distro](https://github.com/tlaniapbx/tlania-distro).

El logotipo, las grecas, la mascota Tania y el arte de `docs/images/` no tienen licencia
documentada: el titular declarado es Evert Daniel Romero Garrido y la licencia no está
determinada, igual que el arte de los temas `tania*` de tlania-framework.

La distribución Tlania deriva de Issabel (Issabel Foundation and contributors), que a su vez deriva
de Elastix (PaloSanto Solutions S.A.); issabelPBX deriva de FreePBX 2.x. El linaje se conserva en
`NOTICE`. El nombre y el logotipo de Tlania, como marca, no están licenciados por la concesión de
derechos de autor.
