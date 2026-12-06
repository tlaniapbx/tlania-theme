# Componentes de terceros

Código escrito por otros e incluido (vendorizado) en este repositorio. Cada componente conserva su
propia licencia; la autoridad es el archivo de licencia o la cabecera que se nombra aquí. Las
versiones y las licencias se leen de los propios archivos; «not stated» significa que el archivo
incluido no la declara. Los dos temas llevan copias idénticas de cada componente; `T` es
`setup/var/www/html/themes/{tlania,tlania3}`.

| Componente | Versión | Licencia | Path |
|---|---|---|---|
| Bootstrap (Twitter, Inc.; The Bootstrap Authors) | 3.4.1 | MIT (`T/js/licenses/LICENSE-bootstrap.txt`) | `T/css/bootstrap.css`, `T/js/bootstrap.js`, `T/js/bootstrap.min.js`, `T/fonts/glyphicons-halflings-regular.*` |
| jQuery Validation Plugin (Jörn Zaefferer) | 1.22.1 | MIT (`T/js/licenses/LICENSE-jquery-validation.txt`) | `T/js/jquery.validate.min.js` |
| LoadingOverlay (Gaspare Sganga) | 2.1.7 | MIT (cabecera del archivo) | `T/js/loadingoverlay.js` |
| font-awesome-animation (l-lin) | 0.0.10 | MIT (cabecera del archivo) | `T/css/font-awesome-animation.min.css` |
| Inter (The Inter Project Authors) | not stated | OFL-1.1 (`T/fonts/tlania/LICENSE.md`) | `T/fonts/tlania/inter-*.woff2` |
| IBM Plex Mono (IBM Corp.) | not stated | OFL-1.1 (`T/fonts/tlania/LICENSE.md`) | `T/fonts/tlania/ibm-plex-mono-*.woff2` |
| Pictogramas de Font Awesome Free (Fonticons, Inc.) | not stated | CC-BY-4.0 (`T/images/tlania/iconos/ATTRIBUTION.md`) | `T/images/tlania/iconos/{compact,full}/*.svg` |

Cambios respecto del original:

- `bootstrap.js` lleva el parche de Issabel que retira las API obsoletas de jQuery (comentarios
  `// Issabel:`); es el mismo archivo que usan los temas de tlania-framework. `bootstrap.min.js`,
  `bootstrap.css` y las fuentes glyphicons no tienen cambios.
- Las fuentes son los subconjuntos WOFF2 `latin` y `latin-ext`, guardados localmente para que el
  tema funcione sin conexión.
- Los pictogramas toman las siluetas de Font Awesome Free y se recolorean, se redimensionan y se
  colocan dentro de emblemas geométricos diseñados para Tlania; cada SVG conserva un comentario de
  atribución.

El texto completo de cada licencia está en `LICENSES/` (`MIT.txt`, `OFL-1.1.txt`,
`CC-BY-4.0.txt`).

## Verificación cruzada

Cada archivo `LICENSE*` y `ATTRIBUTION*` del repositorio, salvo el `LICENSE` de la raíz y
`LICENSES/`, corresponde a una entrada de arriba: `T/js/licenses/LICENSE-bootstrap.txt`
(Bootstrap), `T/js/licenses/LICENSE-jquery-validation.txt` (jQuery Validation),
`T/fonts/tlania/LICENSE.md` (Inter, IBM Plex Mono) e `T/images/tlania/iconos/ATTRIBUTION.md`
(pictogramas).
