<!--
SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
SPDX-License-Identifier: GPL-3.0-or-later
-->
# Procedencia - tlania-theme

Este documento no constituye asesoría legal. Registra de dónde proviene `tlania-theme` para poder
rastrear la cadena de licencias. Los valores desconocidos se escriben `NOASSERTION`; ninguno se
supone.

| Dato | Valor | Evidencia |
|---|---|---|
| Repositorio de Tlania | https://github.com/tlaniapbx/tlania-theme | Repositorio nuevo de Tlania |
| Proyecto original (upstream) | https://github.com/IssabelFoundation/framework (temas de `framework/html/themes`) | Contrato de plantillas de los temas de Issabel 5; cabeceras de `_common/popup.tpl` y `themesetup.php` |
| Referencia dentro de Tlania | tlania-framework, temas `tania`, `tania2` y `tania3` (`framework/html/themes/`) | `_common/{_list,_shortcut,listcsv}.tpl` y los componentes de terceros son idénticos a los de `tania3` |
| Rama del upstream | NOASSERTION | Los temas se tomaron de la copia de trabajo de Tlania, no de un remoto del upstream |
| Commit del punto de bifurcación | NOASSERTION | Repositorio nuevo, sin historial del upstream |
| Primer commit local | El commit inicial de este repositorio | `git log` |
| Licencia original (por evidencia) | Las plantillas heredadas de Issabel son GPL-2.0-only (cabecera de Elastix en `popup.tpl`) o, sin cabecera propia, GPL-2.0-or-later por la concesión del README del upstream (como las anota tlania-framework). | Cabeceras de los archivos; `REUSE.toml` de tlania-framework |

## Cambios de Tlania

Los temas `tlania` y `tlania3` son un diseño nuevo («México Claro») sobre el contrato de plantillas
de Issabel 5: hojas de estilo y JavaScript propios, plantillas adaptadas, iconos derivados de Font
Awesome Free, grecas y la mascota Tania, el modo oscuro de `tlania3`, pruebas, empaquetado de
Debian, CI y documentación, de Evert Daniel Romero Garrido.

## Notas

La cadena de origen es Elastix (PaloSanto Solutions S.A.), luego Issabel y luego Tlania PBX. Las
licencias sin determinar se registran en `reports/license-audit/unresolved-licenses.csv` del
repositorio [tlania-distro](https://github.com/tlaniapbx/tlania-distro); los archivos asignados a
`LicenseRef-Tlania-Unresolved` en `REUSE.toml` forman parte de ese registro. Evidencia y puntos
abiertos: `COPYRIGHT.md`, `REUSE.toml`, `NOTICE` y `THIRD_PARTY.md`.
