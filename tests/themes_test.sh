#!/bin/bash
# Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
#
# SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck disable=SC2016,SC2034,SC2317  # check() evalúa el texto de su condición más tarde, con eval (ahí se leen las variables)
# Los temas tlania y tlania3 del árbol de fuentes (setup/var/www/html/themes):
#   - los dos tienen la misma lista de archivos;
#   - los archivos son idénticos, salvo las cuatro plantillas _common/{help,index,login,popup}.tpl y themesetup.php;
#   - las plantillas de tlania3 llevan data-tl-mode="dark" y las de tlania no;
#   - php -l acepta los dos themesetup.php;
#   - ninguna hoja de estilos, plantilla o JavaScript carga un recurso con URL absoluta (http, https o //):
#     las fuentes, imágenes y scripts son locales. Los enlaces <a href> de los créditos no cargan nada.
# Requiere: bash, diff, grep, php-cli.
set -u
top=$(cd "$(dirname "$0")/.." && pwd)
THEMES=$top/setup/var/www/html/themes
A=$THEMES/tlania
B=$THEMES/tlania3
pass=0; fail=0
ok()  { pass=$((pass + 1)); echo "PASS: $*"; }
bad() { fail=$((fail + 1)); echo "FAIL: $*"; }
check() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
finish() { echo "tests: pass=$pass fail=$fail"; [ "$fail" -eq 0 ]; exit $?; }

if [ ! -d "$A" ] || [ ! -d "$B" ]; then bad "both theme folders exist ($A, $B)"; finish; fi
filelist() { (cd "$1" && find . -type f | sort); }

# --- misma lista de archivos ---
check "same file list in tlania and tlania3" 'diff <(filelist "$A") <(filelist "$B")'
check "no symbolic link inside the themes" '[ -z "$(find "$A" "$B" -type l)" ]'

# --- idénticos salvo las plantillas que cambian el modo y themesetup.php ---
allowed=" ./_common/help.tpl ./_common/index.tpl ./_common/login.tpl ./_common/popup.tpl ./themesetup.php "
differing=""
while IFS= read -r f; do
    [ -f "$B/$f" ] || continue
    cmp -s "$A/$f" "$B/$f" || differing="$differing $f"
done < <(filelist "$A")
unexpected=""
for f in $differing; do
    case "$allowed" in *" $f "*) ;; *) unexpected="$unexpected $f" ;; esac
done
check "only _common/{help,index,login,popup}.tpl and themesetup.php differ (got:${differing:- none})" '[ -z "$unexpected" ]'

# --- modo oscuro de tlania3 ---
for tpl in help index login popup; do
    check "tlania3 _common/$tpl.tpl sets data-tl-mode=\"dark\"" 'grep -q "data-tl-mode=\"dark\"" "$B/_common/$tpl.tpl"'
    check "tlania _common/$tpl.tpl does not set data-tl-mode=\"dark\"" '! grep -q "data-tl-mode=\"dark\"" "$A/_common/$tpl.tpl"'
done
check "both themes ship css/tlania-dark.css" '[ -f "$A/css/tlania-dark.css" ] && [ -f "$B/css/tlania-dark.css" ]'

# --- themesetup.php ---
for t in "$A" "$B"; do
    check "php -l $(basename "$t")/themesetup.php" 'php -l "$t/themesetup.php"'
    check "$(basename "$t")/themesetup.php defines themeSetup()" 'grep -q "^function themeSetup(" "$t/themesetup.php"'
done

# --- sin recursos remotos ---
# CSS: url(...) o @import con http:, https: o //
css_remote() { grep -nHiE 'url\([[:space:]]*["'\'']?(https?:)?//|@import[[:space:]]+(url\()?[[:space:]]*["'\'']?(https?:)?//' "$@"; }
# plantillas: src= o href= de link, script, img, iframe, source, embed y object con http:, https: o //
tpl_remote() { grep -nHiE '<(link|script|img|iframe|frame|source|embed|object)[^>]*[[:space:]](src|href|data)=["'\''](https?:)?//' "$@"; }
# JavaScript: una URL absoluta asignada a src/href o pasada a fetch, $.get/$.post/$.ajax/$.getScript/load, url() o new URL()
js_remote() {
    grep -nHiE '(\.(src|href)[[:space:]]*=|fetch\(|\.(get|post|ajax|getScript|getJSON|load)\(|url\(|new URL\(|import\()[[:space:]]*["'\''`](https?:)?//' "$@"
}
for t in "$A" "$B"; do
    n=$(basename "$t")
    mapfile -t css < <(find "$t" -type f -name '*.css')
    mapfile -t tpls < <(find "$t" -type f -name '*.tpl')
    mapfile -t js < <(find "$t" -type f -name '*.js')
    check "$n: no stylesheet loads an absolute URL" '! css_remote "${css[@]}"'
    check "$n: no template loads an absolute URL" '! tpl_remote "${tpls[@]}"'
    check "$n: no script loads an absolute URL" '! js_remote "${js[@]}"'
    check "$n: fonts are local woff2 files" '[ "$(find "$t/fonts/tlania" -name "*.woff2" | wc -l)" -ge 1 ] && grep -q "url(../fonts/tlania/" "$t/css/tlania-fonts.css"'
done

finish
