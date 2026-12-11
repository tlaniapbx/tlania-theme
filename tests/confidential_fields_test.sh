#!/bin/bash
# Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
#
# SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck disable=SC2016,SC2034,SC2317  # check() evalúa el texto de su condición más tarde, con eval (ahí se leen las variables)
# Validación beta.1 (MG-1): en la administración de la PBX las contraseñas que la PBX oculta con la clase
# .confidential (mainstyle.css: texto transparente y desenfocado hasta pasar el ratón o enfocar; por ejemplo
# «Configuración avanzada › Contraseña de Asterisk Manager» y el secreto de una extensión) se leían en claro.
# La regla de los controles del tema (html.tl-pbx input[type=text] …, color: var(--tl-text) !important) anulaba
# el color transparente de mainstyle.css, que no lleva !important.
#
# Esta prueba revisa, en los temas tlania y tlania3:
#  - el tema devuelve el ocultamiento a .confidential sin foco y sin el ratón encima (color transparente con
#    !important y la sombra desenfocada de mainstyle.css, con al menos 8 px de desenfoque: con los 5 px de
#    mainstyle.css aún se distinguían algunos caracteres), con un selector más específico que el de los controles;
#  - con foco o con el ratón encima no hay regla del tema que lo oculte: el campo usa el color de los controles;
#  - la regla de los controles conserva su color para los demás campos de texto.
#
# Uso: bash tests/confidential_fields_test.sh   (exit 1 ante cualquier FAIL)
# Requiere: bash, perl, awk, grep.
set -u
top=$(cd "$(dirname "$0")/.." && pwd)
THEMES=$top/setup/var/www/html/themes
pass=0; fail=0
ok()  { pass=$((pass + 1)); echo "PASS: $*"; }
bad() { fail=$((fail + 1)); echo "FAIL: $*"; }
check() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
finish() { echo "tests: pass=$pass fail=$fail"; [ "$fail" -eq 0 ]; exit $?; }

# Declaraciones del bloque de nivel superior cuyo selector es exactamente $2 en el archivo $1.
rule() {
    perl -0pe 's|/\*.*?\*/||gs' "$1" | awk -v want="$2" '
        { line = $0 }
        {
            n = length(line)
            for (i = 1; i <= n; i++) {
                c = substr(line, i, 1)
                if (c == "{") {
                    if (depth == 0) { sel = buf; gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", sel); gsub(/[ \t\r\n]+/, " ", sel); inblock = (sel == want); body = "" }
                    else if (inblock) body = body c
                    depth++; buf = ""; continue
                }
                if (c == "}") {
                    depth--
                    if (depth == 0) { if (inblock) print body; inblock = 0; buf = ""; continue }
                    if (inblock) body = body c
                    continue
                }
                if (depth == 0) buf = buf c; else if (inblock) body = body c
            }
            if (depth == 0) buf = buf "\n"; else if (inblock) body = body "\n"
        }'
}

# Selectores (sin comentarios) que mencionan .confidential en el archivo $1, uno por línea.
confidential_selectors() {
    perl -0777 -ne 's|/\*.*?\*/||gs; while (/([^{}]*)\{[^{}]*\}/g) { my $s = $1; $s =~ s/\s+/ /g; $s =~ s/^ | $//g; print "$s\n" if $s =~ /\.confidential/ }' "$1"
}

hidden='html.tl-pbx .confidential:not(:focus):not(:hover)'
controls='html.tl-pbx .input, html.tl-pbx .textarea, html.tl-pbx input[type=text], html.tl-pbx input[type=password], html.tl-pbx input[type=number], html.tl-pbx input[type=email], html.tl-pbx input:not([type]), html.tl-pbx textarea, html.tl-pbx select, html.tl-pbx .select select'

for t in tlania tlania3; do
    pbx=$THEMES/$t/css/tlania-pbx.css
    [ -f "$pbx" ] || { bad "$t/css/tlania-pbx.css exists"; continue; }

    body=$(rule "$pbx" "$hidden")
    check "$t: a .confidential field without focus or hover hides its text (color: transparent !important)" \
        'printf "%s" "$body" | grep -Eq "(^|[;[:space:]])color:[[:space:]]*transparent[[:space:]]*!important"'
    blur=$(printf "%s" "$body" | perl -ne 'print $1 if /text-shadow:\s*0 0 (\d+)px rgba\(0,\s*0,\s*0,\s*0?\.5\)\s*!important/')
    check "$t: the hidden .confidential field blurs its shadow enough not to be read (0 0 >=8px rgba(0,0,0,0.5) !important)" \
        '[ -n "$blur" ] && [ "$blur" -ge 8 ]'
    check "$t: no theme rule hides a .confidential field while it has focus or the pointer over it" \
        '[ "$(confidential_selectors "$pbx")" = "$hidden" ]'

    ctl=$(rule "$pbx" "$controls")
    check "$t: the other text fields keep the control colour (color: var(--tl-text) !important)" \
        'printf "%s" "$ctl" | grep -Eq "color:[[:space:]]*var\(--tl-text\)[[:space:]]*!important"'
done

finish
