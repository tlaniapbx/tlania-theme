#!/bin/bash
# Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
#
# SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
# shellcheck disable=SC2016,SC2034,SC2317  # check() evalúa el texto de su condición más tarde, con eval (ahí se leen las variables)
# .deb construido de tlania-theme: campos de control, contenido, modos y scripts de mantenedor
# leídos con dpkg-deb desde el propio paquete, comparados con el árbol de fuentes
# (setup/var/www/html/themes).
# Paquetes: $TLANIA_DEB_DIR (exportado por .github/ci/deb13.sh). Falla, nunca omite, cuando no está definido.
# Requiere: dpkg-dev, shellcheck.
set -u
top=$(cd "$(dirname "$0")/.." && pwd)
pass=0; fail=0
ok()  { pass=$((pass + 1)); echo "PASS: $*"; }
bad() { fail=$((fail + 1)); echo "FAIL: $*"; }
check() { if eval "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1"; fi; }
finish() { echo "tests: pass=$pass fail=$fail"; [ "$fail" -eq 0 ]; exit $?; }

SRC=$top/setup/var/www/html/themes
DEST=/var/www/html/themes
THEMES="tlania tlania3"

# --- árbol de fuentes y debian/ ---
check "changelog distribution trixie" '[ "$(dpkg-parsechangelog -l "$top/debian/changelog" -S Distribution)" = trixie ]'
check "source format 3.0 (native)" '[ "$(cat "$top/debian/source/format")" = "3.0 (native)" ]'
check "install maps both themes to var/www/html/themes" \
    'grep -qx "setup/var/www/html/themes/tlania var/www/html/themes" "$top/debian/tlania-theme.install" && grep -qx "setup/var/www/html/themes/tlania3 var/www/html/themes" "$top/debian/tlania-theme.install"'

# --- el paquete construido ---
P=tlania-theme
[ -n "${TLANIA_DEB_DIR:-}" ] || { bad "TLANIA_DEB_DIR names the directory of the built packages"; finish; }
ver=$(dpkg-parsechangelog -l "$top/debian/changelog" -S Version 2>/dev/null)
deb=$TLANIA_DEB_DIR/${P}_${ver}_all.deb
if [ -z "$ver" ] || [ ! -f "$deb" ]; then bad "built package ${P}_${ver}_all.deb in $TLANIA_DEB_DIR"; finish; fi
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
dpkg-deb -c "$deb" | awk '{ print $1, $2, $6 }' | sed 's| \./| /|; s|/$||' > "$T/list"
dpkg-deb -e "$deb" "$T/ctl"
has()   { awk '{ print $3 }' "$T/list" | grep -qx "$1"; }
field() { dpkg-deb -f "$deb" "$1"; }
dep=$(field Depends)
deps() { tr ',' '\n' <<<"$dep" | sed 's/^ *//; s/ .*//'; }

# campos de control
check "Package: tlania-theme" '[ "$(field Package)" = tlania-theme ]'
check "Architecture: all" '[ "$(field Architecture)" = all ]'
check "Section: web" '[ "$(field Section)" = web ]'
check "Depends names tlania-framework" 'deps | grep -qx tlania-framework'
check "Maintainer is the project identity" '[ "$(field Maintainer)" = "Evert Daniel Romero Garrido <tlaniapbx@gmail.com>" ]'
check "R3: no Provides/Replaces/Breaks/Conflicts" '[ -z "$(for f in Provides Replaces Breaks Conflicts; do field $f; done)" ]'
check "R3: no relation names issabel or elastix" '! { field Depends; field Recommends; field Suggests; } | grep -qiE "issabel|elastix"'

# contenido: los dos temas completos, en /var/www/html/themes
for t in $THEMES; do
    check "$DEST/$t/themesetup.php shipped" 'has "$DEST/$t/themesetup.php"'
    check "$DEST/$t/_common/index.tpl shipped" 'has "$DEST/$t/_common/index.tpl"'
    check "$t: every source file is in the package and nothing else" \
        'diff <(cd "$SRC" && find "$t" -type f | sort | sed "s|^|$DEST/|") <(awk "\$1 ~ /^-/ { print \$3 }" "$T/list" | grep "^$DEST/$t/" | sort)'
done
check "files only under $DEST, /usr/share/doc/$P and the lintian overrides" \
    '! awk "\$1 ~ /^-/ { print \$3 }" "$T/list" | grep -vE "^($DEST/(tlania|tlania3)/|/usr/share/doc/$P/|/usr/share/lintian/overrides/$P\$)" | grep -q .'
check "no other theme shipped" '! awk "{ print \$3 }" "$T/list" | grep -E "^$DEST/[^/]+$" | grep -vxE "$DEST/(tlania|tlania3)" | grep -q .'
check "theme directories are 0755" '! awk -v d="$DEST/" "\$1 ~ /^d/ && index(\$3, d) == 1 && \$1 != \"drwxr-xr-x\"" "$T/list" | grep -q .'
check "theme files are 0644" '! awk -v d="$DEST/" "\$1 ~ /^-/ && index(\$3, d) == 1 && \$1 != \"-rw-r--r--\"" "$T/list" | grep -q .'
check "no symbolic link in the package" '! awk "\$1 ~ /^l/" "$T/list" | grep -q .'
check "every file root:root in the archive" '! awk "\$2 != \"root/root\"" "$T/list" | grep -q .'
check "no world-writable file" '! awk "\$1 ~ /^-.......w/" "$T/list" | grep -q .'
check "nothing under /usr/local, /etc or /tftpboot" '! awk "{print \$3}" "$T/list" | grep -qE "^/(usr/local|etc|tftpboot)(/|$)"'

# scripts de mantenedor: el paquete solo instala archivos; si alguno existe, debe ser limpio
for s in preinst postinst prerm postrm; do
    [ -f "$T/ctl/$s" ] || continue
    check "$s: shellcheck -s sh clean" 'shellcheck -s sh "$T/ctl/$s"'
    check "$s: set -e" 'grep -qx "set -e" "$T/ctl/$s"'
done
check "no conffiles (the themes are not configuration)" '[ ! -s "$T/ctl/conffiles" ]'
finish
