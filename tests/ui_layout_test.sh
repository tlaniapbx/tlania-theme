#!/bin/bash
# Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
#
# SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck disable=SC2016,SC2034  # check() evalúa el texto de su condición más tarde, con eval (ahí se leen las variables)
# Reglas de acomodo de los temas tlania y tlania3. Cada regla se busca en el bloque de nivel superior (fuera de @media)
# de su selector exacto, en los dos temas:
#   - La tarjeta de la tabla estándar (form.tlania-standard-formgrid) desplaza en horizontal
#     una tabla más ancha que ella en lugar de recortarla.
#   - El botón «Subir» de Respaldar/Restaurar (etiqueta de jquery-filestyle) centra su texto; la hoja del
#     complemento se carga después del tema con la misma especificidad y su display: inline-block ganaba.
#   - El applet del Panel de control (.appletwindow) crece con su contenido; el módulo dashboard le fija
#     300 px de alto y saca el contenido del flujo (position: absolute), y el tema lo recorta (overflow: hidden),
#     así que el botón «Obtener reporte de directorios» de Discos Duros quedaba fuera de la tarjeta.
#   - En la administración de la PBX la opción marcada de un grupo de opciones (.radiotoggle de
#     gui_radio, .radioset; por ejemplo «Detectar Fax» No / Sí / Legado) se distingue de las demás. El tema pinta
#     todas las etiquetas con !important y solo marcaba .ui-state-active, que no existe porque /admin/ no carga
#     jQuery UI; así anulaba el input:checked + label de mainstyle.css.
#   - La salida de texto de Información sobre Asterisk (Registros, Peers, Canales…; div.box
#     is-family-monospace con white-space: pre) se desplaza en horizontal dentro de su tarjeta. La regla general
#     de las tarjetas (.box, overflow: hidden) la recortaba y no se veía la columna del estado del registro.
#   - Interruptor encendido/apagado de los módulos (onoff_switch.css: .onoff-switch-input, una casilla transparente que
#     cubre los 70x26 px del interruptor): la regla de 16x16 px de las casillas lo excluye; antes solo respondía su esquina izquierda.
#   - Encabezado de tabla sobre la primera fila: dentro de un contenedor con desplazamiento (la tarjeta de la tabla estándar,
#     las tarjetas neo/ember que recortan) el encabezado fijo (sticky) usa top: 0; el alto del encabezado de la página lo bajaba.
#   - Tabla estándar más ancha que su tarjeta: _common/_list.tpl mide todos los encabezados antes de fijar sus anchos (%).
#   - Con el estilo de Bootstrap de DataTables (Reporte CDR) la clase paginate_button va en el <li> y el botón es
#     su <a> flotante; el <li> no se dibuja (sin borde, fondo ni ancho mínimo), si no cada botón deja un círculo vacío.
#   - Pantallas angostas y otros ajustes: Calendario, Panel de control, administración de la PBX en celular y
#     tableta, colores de tlania3 en la PBX, idioma del documento, aviso de filtro fijo, CDR dentro de su contenedor y el
#     botón de los campos de fecha. Las reglas de pantallas angostas se buscan dentro de su @media (mrule).
#   - El Panel del Operador (control_panel) toma la tarjeta, la tipografía y el botón primario del
#     tema; quedaban el borde negro de los encabezados de área (faq.css, style.css), el botón «Guardar» clásico y los contadores
#     con contorno negro.
#   - En un marco angosto (≤ 800 px) los grupos de opciones de la PBX (.radiotoggle, por ejemplo «Nunca») reparten el
#     ancho entre sus opciones; mainstyle.css daba a cada opción el 50 % y un grupo de tres medía 150 % de su celda.
#   - En celular el filtro propio de Reporte CDR y Grabaciones (#filters > form > table) apila sus etiquetas y campos
#     dentro de la tarjeta; medía 940 px y desplazaba la página 550 px en horizontal.
#   - El calendario emergente de los campos de fecha (#ui-datepicker-div, fuera de .neo-module-content) dibujaba la
#     flecha nativa de sus selectores de mes y año además del relleno de 22 px del campo; quedaban «Di» y «202» a la vista.
#   - La fila seleccionada de DataTables Select (Grabaciones) toma el tinte, el texto y los enlaces del tema; la hoja
#     de Select pintaba los enlaces en #a2d4ed (1.4:1 sobre el tinte del tema) y el rayado del tema tapaba su fondo #08c.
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
                    if (depth == 0) { sel = buf; gsub(/^[ \t\r\n]+|[ \t\r\n]+$/, "", sel); inblock = (sel == want); body = "" }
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

# Declaraciones de la regla cuyo selector es exactamente $3 dentro de los bloques @media ($2) del archivo $1.
mrule() {
    MQ="$2" perl -0777 -ne 's|/\*.*?\*/||gs; my $q = $ENV{MQ}; while (/\@media\s*\(\Q$q\E\)\s*(\{((?:[^{}]++|(?1))*)\})/g) { print "$2\n" }' "$1" |
        rule /dev/stdin "$3"
}

for t in tlania tlania3; do
    css=$THEMES/$t/css
    [ -d "$css" ] || { bad "$t/css exists"; continue; }

    # Calendario en celular y tableta
    m767="max-width: 767px"
    check "$t: the phone layout no longer stacks every cell under a tabForm (the date picker and FullCalendar grids kept as tables)" \
        '[ -z "$(mrule "$css/tlania-legacy.css" "$m767" ".neo-module-content table.tabForm td")" ]'
    stackcell=$(mrule "$css/tlania-legacy.css" "$m767" '.neo-module-content table.tabForm td:not(.ui-datepicker-calendar td, .fc td)')
    check "$t: the phone layout still stacks the form cells of a tabForm (display: block)" \
        'printf "%s" "$stackcell" | grep -Eq "display:[[:space:]]*block" && printf "%s" "$stackcell" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important"'
    fullw=$(mrule "$css/tlania-legacy.css" "$m767" '.neo-module-content table.tabForm input[type=text], .neo-module-content table.tabForm select:not(.ui-datepicker select)')
    check "$t: the phone layout widens the tabForm fields but not the month and year selects of the date picker" \
        'printf "%s" "$fullw" | grep -Eq "width:[[:space:]]*100%[[:space:]]*!important"'
    calstack=$(mrule "$css/tlania-modules.css" "max-width: 1199px" '#formCalendar > table.tabForm > tbody > tr > td')
    check "$t: below 1200 px the calendar puts the month grid under the date picker (display: block, width: auto)" \
        'printf "%s" "$calstack" | grep -Eq "display:[[:space:]]*block" && printf "%s" "$calstack" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important"'
    fch=$(mrule "$css/tlania-modules.css" "max-width: 1199px" '#calendar_main .fc-header td')
    check "$t: below 1200 px the FullCalendar buttons and title stack instead of widening the page" \
        'printf "%s" "$fch" | grep -Eq "display:[[:space:]]*block" && printf "%s" "$fch" | grep -Eq "white-space:[[:space:]]*normal"'
    check "$t: the tabForm keeps its desktop card (width: 100% !important, separate borders)" \
        'printf "%s" "$(rule "$css/tlania-legacy.css" ".neo-module-content table.tabForm")" | grep -q "width: 100% !important; margin: 0 0 20px"'
    ysel=$(rule "$css/tlania-legacy.css" '.ui-datepicker .ui-datepicker-title select')
    check "$t: the month and year selects of the date picker leave room for the year (narrow padding)" \
        'printf "%s" "$ysel" | grep -Eq "padding:[[:space:]]*0 22px 0 8px[[:space:]]*!important" && printf "%s" "$ysel" | grep -Eq "background-position:[[:space:]]*right 6px center[[:space:]]*!important"'
    check "$t: the month and year selects of the popup date picker (outside .neo-module-content) draw the theme arrow instead of the native one (appearance: none, SVG arrow, theme border)" \
        'printf "%s" "$ysel" | grep -Eq "(^|[;[:space:]])appearance:[[:space:]]*none" && printf "%s" "$ysel" | grep -Eq "\-webkit-appearance:[[:space:]]*none" && printf "%s" "$ysel" | grep -Eq "background-image:[[:space:]]*url\(\"data:image/svg\+xml[^)]*\)[[:space:]]*!important" && printf "%s" "$ysel" | grep -Eq "border:[[:space:]]*1px solid var\(--tl-outline\)"'

    # Panel de control en celular
    m1000="max-width: 1000px"
    acard=$(mrule "$css/tlania-legacy.css" "$m1000" '.appletwindow, .appletwindow_wait')
    check "$t: below 1000 px the applet card takes the column width instead of the module's 474 px" \
        'printf "%s" "$acard" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important" && printf "%s" "$acard" | grep -Eq "float:[[:space:]]*none[[:space:]]*!important"'
    gauges=$(mrule "$css/tlania-legacy.css" "$m1000" '.appletwindow_fullcontent div:has(> #cpugauge)')
    check "$t: below 1000 px the CPU, RAM and Swap gauges wrap inside the card (flex-wrap, height: auto)" \
        'printf "%s" "$gauges" | grep -Eq "flex-wrap:[[:space:]]*wrap" && printf "%s" "$gauges" | grep -Eq "height:[[:space:]]*auto[[:space:]]*!important"'
    afull=$(mrule "$css/tlania-legacy.css" "$m1000" '.appletwindow .appletwindow_fullcontent')
    check "$t: below 1000 px a wide applet content scrolls inside its card" \
        'printf "%s" "$afull" | grep -Eq "overflow-x:[[:space:]]*auto[[:space:]]*!important"'

    tline=$(mrule "$css/tlania-legacy.css" "$m767" '.appletwindow div.neo-applet-titem, .appletwindow div.neo-applet-tdesc')
    check "$t: on a phone each applet value goes under its label and may wrap (position: static, white-space: normal)" \
        'printf "%s" "$tline" | grep -Eq "position:[[:space:]]*static" && printf "%s" "$tline" | grep -Eq "white-space:[[:space:]]*normal"'

    # Aviso «Filtro aplicado» y Reporte CDR
    pinned=$(rule "$css/tlania-legacy.css" 'form.tlania-standard-formgrid > .neo-table-header-row, form.tlania-standard-formgrid > #neo-table-header-filterrow, form.tlania-standard-formgrid > .neo-table-filter-controls, form.tlania-standard-formgrid > .neo-table-footer-row')
    check "$t: the filter bar, the applied filter notice and the pager stay in view while a wide table scrolls (sticky, left: 0)" \
        'printf "%s" "$pinned" | grep -Eq "position:[[:space:]]*sticky" && printf "%s" "$pinned" | grep -Eq "left:[[:space:]]*0" && printf "%s" "$pinned" | grep -Eq "z-index:[[:space:]]*3"'
    check "$t: the Spreadsheet export item shows the label the framework translates (EXPORT_SPREADSHEET, English by default)" \
        'grep -qF "{\$EXPORT_SPREADSHEET|default:" "$THEMES/$t/_common/_list.tpl" && ! grep -q "&nbsp;&nbsp;Spreadsheet$" "$THEMES/$t/_common/_list.tpl"'
    bar=$(rule "$css/tlania-legacy.css" 'form.tlania-standard-formgrid > .neo-table-header-row')
    check "$t: the button bar sits above the applied filter notice, so the open export menu is not covered (z-index: 4)" \
        'printf "%s" "$bar" | grep -Eq "z-index:[[:space:]]*4"'
    dtw=$(rule "$css/tlania-modules.css" '.neo-module-content .dataTables_wrapper')
    check "$t: the DataTables wrapper has no side padding (DataTables Responsive measures its outer width)" \
        'printf "%s" "$dtw" | grep -Eq "padding-left:[[:space:]]*0" && printf "%s" "$dtw" | grep -Eq "padding-right:[[:space:]]*0"'
    check "$t: tlania-theme.js recalculates the responsive DataTables tables once the theme fonts are loaded" \
        'grep -q "document.fonts.ready.then(function () {" "$THEMES/$t/js/tlania-theme.js" && grep -q "jq.fn.dataTable.tables({ visible: true, api: true }).columns.adjust().responsive.recalc();" "$THEMES/$t/js/tlania-theme.js"'
    trig=$(rule "$css/tlania-legacy.css" 'img.ui-datepicker-trigger')
    check "$t: the date field button draws the theme calendar icon over the old calendar.gif (image hidden by padding)" \
        'printf "%s" "$trig" | grep -Eq "box-sizing:[[:space:]]*border-box" && printf "%s" "$trig" | grep -Eq "padding:[[:space:]]*0 0 0 36px" && printf "%s" "$trig" | grep -q "url(\"data:image/svg+xml"'

    # Filtro propio de Reporte CDR y Grabaciones (#filters > form > table) en celular
    fsel='.neo-module-content #filters > form > table, .neo-module-content #filters > form > table > tbody, .neo-module-content #filters > form > table > tbody > tr, .neo-module-content #filters > form > table > tbody > tr > td'
    fstack=$(mrule "$css/tlania-legacy.css" "$m767" "$fsel")
    check "$t: on a phone the report filter table stacks its rows and cells (display: block, width: auto over the % widths)" \
        'printf "%s" "$fstack" | grep -Eq "display:[[:space:]]*block" && printf "%s" "$fstack" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important"'
    fcell=$(mrule "$css/tlania-legacy.css" "$m767" '.neo-module-content #filters > form > table > tbody > tr > td')
    check "$t: on a phone each filter label goes on its own line, left aligned, and its cell may wrap (over nowrap)" \
        'printf "%s" "$fcell" | grep -Eq "text-align:[[:space:]]*left" && printf "%s" "$fcell" | grep -Eq "white-space:[[:space:]]*normal"'
    ffield=$(mrule "$css/tlania-legacy.css" "$m767" '.neo-module-content #filters > form > table > tbody > tr > td > input, .neo-module-content #filters > form > table > tbody > tr > td > select')
    check "$t: on a phone no filter field is wider than the card (max-width: 100%)" \
        'printf "%s" "$ffield" | grep -Eq "max-width:[[:space:]]*100%"'
    fform=$(mrule "$css/tlania-legacy.css" "$m767" '.neo-module-content #filters > form')
    check "$t: on a phone anything still wider than the card scrolls inside the filter, not the page (overflow-x: auto)" \
        'printf "%s" "$fform" | grep -Eq "overflow-x:[[:space:]]*auto"'

    # Administración de la PBX
    pbx=$css/tlania-pbx.css
    m768="max-width: 768px"
    rnav=$(mrule "$pbx" "$m768" 'html.tl-pbx .rnav')
    check "$t: in a narrow frame the right-hand list sits in the page flow (position: static, full width)" \
        'printf "%s" "$rnav" | grep -Eq "position:[[:space:]]*static[[:space:]]*!important" && printf "%s" "$rnav" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important"'
    check "$t: in a narrow frame the list toggle button is hidden" \
        'printf "%s" "$(mrule "$pbx" "$m768" "html.tl-pbx #collapsemenuicon")" | grep -Eq "display:[[:space:]]*none[[:space:]]*!important"'
    prow=$(mrule "$pbx" "$m768" 'html.tl-pbx #page_body table.table.is-borderless.is-narrow > tbody, html.tl-pbx #page_body table.table.is-borderless.is-narrow > tbody > tr, html.tl-pbx #page_body table.table.is-borderless.is-narrow > tbody > tr > td')
    check "$t: in a narrow frame each label goes above its field (form rows stacked)" \
        'printf "%s" "$prow" | grep -Eq "display:[[:space:]]*block" && printf "%s" "$prow" | grep -Eq "width:[[:space:]]*auto"'
    check "$t: below 1024 px the PBX header drops the 800 px minimum width" \
        'printf "%s" "$(mrule "$pbx" "max-width: 1023px" "html.tl-pbx #header")" | grep -Eq "min-width:[[:space:]]*0"'
    check "$t: in a narrow frame the PBX logo is hidden inside the console (the console header already shows it)" \
        'printf "%s" "$(mrule "$pbx" "$m768" "html.tl-pbx.tl-pbx--framed .navbar-brand > .navbar-item:first-child")" | grep -Eq "display:[[:space:]]*none"'
    check "$t: tlania-theme.js marks the PBX frame (tl-pbx--framed)" \
        'grep -q "root.classList.add('"'"'tl-pbx'"'"', '"'"'tl-pbx--framed'"'"');" "$THEMES/$t/js/tlania-theme.js"'
    h5=$(rule "$pbx" 'html.tl-pbx[data-tl-mode="dark"] h5, html.tl-pbx[data-tl-mode="dark"] .h5')
    check "$t: in tlania3 the section bars of the PBX forms use the theme colors (subtle background, theme text)" \
        'printf "%s" "$h5" | grep -q "background-color: var(--tl-subtle)" && printf "%s" "$h5" | grep -q "color: var(--tl-text)"'
    note=$(rule "$pbx" 'html.tl-pbx[data-tl-mode="dark"] .notification:not([class*="is-"])')
    check "$t: in tlania3 the plain Bulma notice of the PBX forms uses the theme colors" \
        'printf "%s" "$note" | grep -q "background-color: var(--tl-subtle)" && printf "%s" "$note" | grep -q "color: var(--tl-text)"'
    h2=$(rule "$pbx" 'html.tl-pbx[data-tl-mode="dark"] div.content > h2, html.tl-pbx[data-tl-mode="dark"] div.content > div > h2, html.tl-pbx[data-tl-mode="dark"] .table > tbody > tr > td > h2')
    check "$t: in tlania3 the page title of the PBX forms uses the theme text color over the module gray" \
        'printf "%s" "$h2" | grep -q "color: var(--tl-text)"'

    # Idioma del documento
    for tpl in index login popup help; do
        check "$t: _common/$tpl.tpl takes <html lang> from the interface language (es-MX by default)" \
            'grep -q "<html lang=\"{if empty(\$LANG) || \$LANG == '"'"'es'"'"'}es-MX{else}{\$LANG|replace:'"'"'_'"'"':'"'"'-'"'"'|escape}{/if}\"" "$THEMES/$t/_common/$tpl.tpl"'
    done
    for tpl in index login; do
        check "$t: the footer of _common/$tpl.tpl says «based on» outside Spanish" \
            'grep -q "TLANIA PBX · {if empty(\$LANG) || \$LANG == '"'"'es'"'"'}basado en Issabel{else}based on Issabel{/if} {\$TLANIA_LICENSED}" "$THEMES/$t/_common/$tpl.tpl"'
    done

    # Panel del Operador con el aspecto del tema
    mods=$css/tlania-modules.css
    call=$(rule "$mods" '.neo-module-content .containerAll')
    check "$t: the operator panel box uses the theme card border and corners" \
        'printf "%s" "$call" | grep -q "border: 1px solid var(--tl-outline) !important" && printf "%s" "$call" | grep -q "border-radius: var(--tl-radius-lg)"'
    check "$t: the operator panel areas use the theme font (the module sets Arial)" \
        'printf "%s" "$(rule "$mods" ".neo-module-content li.pbxpanel")" | grep -q "font-family: var(--tl-font)"'
    pdt=$(rule "$mods" '.neo-module-content li.pbxpanel > dt')
    check "$t: the area title bar drops the black border of faq.css and keeps the theme bottom line" \
        'printf "%s" "$pdt" | grep -Eq "border:[[:space:]]*0[[:space:]]*!important" && printf "%s" "$pdt" | grep -q "border-bottom: 1px solid var(--tl-outline) !important"'
    pbtn=$(rule "$mods" '.neo-module-content li.pbxpanel > dt button')
    check "$t: the «Guardar» button of an area name is the theme primary button" \
        'printf "%s" "$pbtn" | grep -q "background: var(--tl-primary)" && printf "%s" "$pbtn" | grep -q "color: #fff" && printf "%s" "$pbtn" | grep -q "border-radius: var(--tl-radius)"'
    check "$t: the online and offline counters drop the black outline of their inline style" \
        'printf "%s" "$(rule "$mods" ".neo-module-content .Count-Registered, .neo-module-content .Count-NotRegistered")" | grep -Eq "text-shadow:[[:space:]]*none[[:space:]]*!important"'

    # Grupos de opciones («Nunca») en un marco angosto
    rtl=$(mrule "$css/tlania-pbx.css" "max-width: 800px" 'html.tl-pbx .radiotoggle input + label')
    check "$t: in a narrow frame the options of a radio group share the row instead of taking 50 % each" \
        'printf "%s" "$rtl" | grep -Eq "flex:[[:space:]]*1 1 0" && printf "%s" "$rtl" | grep -Eq "min-width:[[:space:]]*0"'

    # Tarjeta de la tabla estándar
    grid=$(rule "$css/tlania-legacy.css" 'form.tlania-standard-formgrid')
    check "$t: the standard table card scrolls horizontally (overflow-x: auto)" \
        'printf "%s" "$grid" | grep -Eq "overflow-x:[[:space:]]*auto"'
    check "$t: the standard table card no longer clips its table (no overflow: hidden)" \
        '! printf "%s" "$grid" | grep -Eq "overflow:[[:space:]]*hidden"'
    check "$t: the standard table card keeps its border and rounded corners" \
        'printf "%s" "$grid" | grep -q "border-radius: var(--tl-radius-lg)" && printf "%s" "$grid" | grep -q "border: 1px solid var(--tl-outline)"'

    # Botón «Subir» de Respaldar/Restaurar
    label=$(rule "$css/tlania-modules.css" 'div.jfilestyle label')
    check "$t: the file button label keeps display: inline-flex over the plugin stylesheet" \
        'printf "%s" "$label" | grep -Eq "display:[[:space:]]*inline-flex[[:space:]]*!important"'
    check "$t: the file button label centers its text vertically over the plugin stylesheet" \
        'printf "%s" "$label" | grep -Eq "align-items:[[:space:]]*center[[:space:]]*!important"'
    check "$t: the file button label keeps the 36 px height of the toolbar buttons" \
        'printf "%s" "$label" | grep -Eq "height:[[:space:]]*36px"'

    # Paginación de Bootstrap en DataTables
    pli=$(rule "$css/tlania-modules.css" '.dataTables_wrapper .dataTables_paginate li.paginate_button')
    check "$t: the Bootstrap pagination <li> draws no border" \
        'printf "%s" "$pli" | grep -Eq "border:[[:space:]]*0[[:space:]]*!important"'
    check "$t: the Bootstrap pagination <li> has no background and no minimum width" \
        'printf "%s" "$pli" | grep -Eq "background:[[:space:]]*transparent[[:space:]]*!important" && printf "%s" "$pli" | grep -Eq "min-width:[[:space:]]*0"'
    check "$t: the Bootstrap pagination <li> has no padding of its own" \
        'printf "%s" "$pli" | grep -Eq "padding:[[:space:]]*0[[:space:]]*!important"'

    # Fila seleccionada de DataTables Select (Grabaciones)
    dsel=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td')
    check "$t: a selected DataTables row is painted with the theme tint and the theme text colour" \
        'printf "%s" "$dsel" | grep -Eq "background:[[:space:]]*var\(--tl-primary-soft\)[[:space:]]*!important" && printf "%s" "$dsel" | grep -Eq "color:[[:space:]]*var\(--tl-text\)[[:space:]]*!important"'
    dselbar=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td:first-child')
    check "$t: a selected DataTables row keeps a link-green bar on its first cell (visible while hovered)" \
        'printf "%s" "$dselbar" | grep -Eq "box-shadow:[[:space:]]*inset 4px 0 0 var\(--tl-link\)"'
    dsellink=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td a:not(.btn)')
    check "$t: links in a selected DataTables row use the theme link colour (not the Select #a2d4ed)" \
        'printf "%s" "$dsellink" | grep -Eq "color:[[:space:]]*var\(--tl-link\)"'
    dselok=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td [style*="color:green"]')
    dselerr=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td [style*="color:red"]')
    dselgray=$(rule "$css/tlania-modules.css" 'table.dataTable > tbody > tr.selected > td font[color]')
    check "$t: inline green, red and gray text of a selected row use the success, danger and muted tokens" \
        'printf "%s" "$dselok" | grep -Eq "color:[[:space:]]*var\(--tl-success\)[[:space:]]*!important" && printf "%s" "$dselerr" | grep -Eq "color:[[:space:]]*var\(--tl-danger\)[[:space:]]*!important" && printf "%s" "$dselgray" | grep -Eq "color:[[:space:]]*var\(--tl-text-muted\)"'
    check "$t: unselected rows keep the stripe and hover of the theme (tlania-legacy.css unchanged)" \
        'printf "%s" "$(rule "$css/tlania-legacy.css" "table.tlania-standard-table > tbody > tr:nth-child(even) > td, .neo-module-content table.table-striped > tbody > tr:nth-of-type(odd) > td")" | grep -q "background: var(--tl-stripe)" && printf "%s" "$(rule "$css/tlania-legacy.css" "table.tlania-standard-table > tbody > tr:hover > td, .neo-module-content table.table-hover > tbody > tr:hover > td")" | grep -q "background: var(--tl-primary-soft) !important"'

    # Applet del Panel de control
    applet=$(rule "$css/tlania-legacy.css" '.appletwindow')
    check "$t: the dashboard applet grows with its content over the module's fixed 300 px (height: auto !important)" \
        'printf "%s" "$applet" | grep -Eq "height:[[:space:]]*auto[[:space:]]*!important"'
    check "$t: the dashboard applet keeps 300 px as its minimum height" \
        'printf "%s" "$applet" | grep -Eq "min-height:[[:space:]]*300px"'
    content=$(rule "$css/tlania-legacy.css" '.appletwindow > .appletwindow_content')
    check "$t: the applet content is back in the flow (position: relative !important, top: auto !important)" \
        'printf "%s" "$content" | grep -Eq "position:[[:space:]]*relative[[:space:]]*!important" && printf "%s" "$content" | grep -Eq "top:[[:space:]]*auto[[:space:]]*!important"'
    check "$t: the applet content takes the card width instead of the module's 462 px" \
        'printf "%s" "$content" | grep -Eq "width:[[:space:]]*auto[[:space:]]*!important"'

    # Opción marcada de un grupo de opciones
    pbx=$css/tlania-pbx.css
    checked=$(rule "$pbx" 'html.tl-pbx .radiotoggle input:checked + label, html.tl-pbx .radioset input:checked + label')
    check "$t: the checked option of a radio group gets the primary background over the label rule" \
        'printf "%s" "$checked" | grep -Eq "background:[[:space:]]*var\(--tl-primary\)[[:space:]]*!important"'
    check "$t: the checked option of a radio group gets white text and the primary border" \
        'printf "%s" "$checked" | grep -Eq "color:[[:space:]]*#fff[[:space:]]*!important" && printf "%s" "$checked" | grep -Eq "border-color:[[:space:]]*var\(--tl-primary\)[[:space:]]*!important"'
    unchecked=$(rule "$pbx" 'html.tl-pbx .radioset label, html.tl-pbx .radiotoggle label, html.tl-pbx .ui-button')
    check "$t: the other options of a radio group keep the surface background" \
        'printf "%s" "$unchecked" | grep -Eq "background:[[:space:]]*var\(--tl-surface\)[[:space:]]*!important"'

    # Salida de texto de Información sobre Asterisk
    mono=$(rule "$pbx" 'html.tl-pbx .box.is-family-monospace')
    check "$t: the Asterisk info text output scrolls horizontally (overflow-x: auto)" \
        'printf "%s" "$mono" | grep -Eq "overflow-x:[[:space:]]*auto"'
    # Interruptor encendido/apagado
    box=$(rule "$css/tlania-legacy.css" '.neo-module-content input[type=checkbox]:not(.onoff-switch-input), .neo-module-content input[type=radio]')
    check "$t: the 16x16 rule of checkboxes excludes the on/off switch input" \
        'printf "%s" "$box" | grep -Eq "width:[[:space:]]*16px" && printf "%s" "$box" | grep -Eq "height:[[:space:]]*16px"'
    old=$(rule "$css/tlania-legacy.css" '.neo-module-content input[type=checkbox], .neo-module-content input[type=radio]')
    check "$t: no 16x16 rule applies to every checkbox (it shrank the on/off switch input)" '[ -z "$old" ]'

    # Encabezado de tabla sobre la primera fila
    sticky=$(rule "$css/tlania-legacy.css" 'table.tlania-standard-table > thead > tr > th, tr.neo-table-title-row > td, tr.table_title_row > td')
    check "$t: the standard table and legacy title row headers stick with top: 0 inside their scroll container" \
        'printf "%s" "$sticky" | grep -Eq "(^|[;[:space:]])top:[[:space:]]*0;"'

    # Tabla estándar más ancha que su tarjeta
    list=$THEMES/$t/_common/_list.tpl
    check "$t: _list.tpl measures every header before it sets the column widths" \
        'grep -q "var pcs = ths.map(function () { return 100.0 \* this.getBoundingClientRect().width / wt; }).get();" "$list" && ! grep -q "\$(this).width(pc + \"%\");" "$list"'
    # Tabla más ancha que la tarjeta; colResizable (clase JColResizer) la fijaba al ancho de la tarjeta
    fixed=$(rule "$css/tlania-legacy.css" 'table.tlania-standard-table.JColResizer')
    check "$t: the standard table keeps the automatic layout over colResizable (no column narrower than its header)" \
        'printf "%s" "$fixed" | grep -Eq "table-layout:[[:space:]]*auto[[:space:]]*!important"'

    # Encabezado repetido al pie de la tabla
    check "$t: _list.tpl has no <tfoot> repeating the header row" '! grep -qi "<tfoot" "$list"'
    check "$t: _list.tpl keeps the bottom pager" 'grep -q "class=\"neo-table-footer-row\"" "$list" && grep -q "id=\"pagedown\"" "$list"'

    # Menú «Descargar»
    check "$t: both export buttons announce the menu (aria-haspopup, aria-expanded, aria-controls)" \
        '[ "$(grep -cE "id=\"(export_button|neo-table-button-download-right)\"[^>]*aria-haspopup=\"menu\" aria-expanded=\"false\" aria-controls=\"subMenuExport\"" "$list")" -eq 2 ]'
    check "$t: _list.tpl toggles the export menu on click" \
        'grep -q "\$exportButtons.on(\"click\", function (e) {" "$list" && grep -q "\$exportMenu.hasClass(\"neo-display-none\") ? openExport() : closeExport(false);" "$list"'
    check "$t: the export menu closes on an outside click and on Escape" \
        'grep -q "if (!\$(e.target).closest(\"#subMenuExport, #export_button, #neo-table-button-download-right\").length) closeExport(false);" "$list" && grep -q "if (e.key === \"Escape\"" "$list"'
    check "$t: a list without export keeps the arrow keys and Escape (keydown ignores a missing menu)" \
        'grep -q "if (!\$exportMenu.length || \$exportMenu.hasClass(\"neo-display-none\")) return;" "$list"'
    check "$t: the date picker opens above the sticky table header (z-index with !important)" \
        'grep -qE "^\.ui-datepicker \{[^}]*z-index: 30 !important" "$css/tlania-legacy.css"'
    menu=$(rule "$css/tlania-legacy.css" '#subMenuExport')
    check "$t: the export menu is a fixed dropdown (not clipped by the scrolling card) drawn with the theme tokens" \
        'printf "%s" "$menu" | grep -Eq "position:[[:space:]]*fixed" && printf "%s" "$menu" | grep -q "background: var(--tl-surface)" && printf "%s" "$menu" | grep -q "border: 1px solid var(--tl-outline)" && ! printf "%s" "$menu" | grep -Eq "#[0-9a-fA-F]{3,6}"'

    # Nombres del menú lateral cortados
    label=$(rule "$css/tlania-layout.css" '.tl-nav__label')
    check "$t: sidebar labels wrap instead of being cut with an ellipsis" \
        'printf "%s" "$label" | grep -Eq "white-space:[[:space:]]*normal" && ! printf "%s" "$label" | grep -Eq "text-overflow:[[:space:]]*ellipsis|overflow:[[:space:]]*hidden"'
    check "$t: the sidebar width is unchanged (--tl-nav-w: 248px)" 'grep -Eq "\-\-tl-nav-w:[[:space:]]*248px" "$css/tlania-tokens.css"'

    # Aviso «Sin permisos» (paloSantoNavigation::emptyMenuNotice de tlania-framework: tarjeta de inicio de sesión sin héroe)
    stage=$(rule "$css/tlania-login.css" '.tl-login__stage:not(:has(.tl-login__hero))')
    check "$t: a login stage without the hero (no-permissions notice) has one centred column" \
        'printf "%s" "$stage" | grep -Eq "grid-template-columns:[[:space:]]*1fr;"'
    link=$(rule "$css/tlania-login.css" 'a.tl-login__submit')
    check "$t: the logout link of the notice looks like the primary button (centred text, no underline)" \
        'printf "%s" "$link" | grep -Eq "display:[[:space:]]*flex" && printf "%s" "$link" | grep -Eq "align-items:[[:space:]]*center" && printf "%s" "$link" | grep -Eq "justify-content:[[:space:]]*center" && printf "%s" "$link" | grep -Eq "text-decoration:[[:space:]]*none"'
    check "$t: the primary login button keeps its look (button.tl-login__submit unchanged)" \
        'printf "%s" "$(rule "$css/tlania-login.css" ".tl-login__submit")" | grep -q "background: var(--tl-primary)"'
done

finish
