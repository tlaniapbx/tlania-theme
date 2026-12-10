{*
  Tlania PBX
  Open Source IP Telephony and Unified Communications
  https://github.com/tlaniapbx
  Based on Issabel 5

  Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>

  This program is free software; you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation; either version 2 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
  SPDX-License-Identifier: GPL-2.0-or-later
*}

<html lang="{if empty($LANG) || $LANG == 'es'}es-MX{else}{$LANG|replace:'_':'-'|escape}{/if}" data-tl-mode="dark">
  <head>
    <meta charset="utf-8">
    <title>TLANIA - {$titulo}</title>
    <link rel="icon" href="../themes/{$THEMENAME}/images/tlania/favicon.ico">
    <link rel="stylesheet" href="../themes/{$THEMENAME}/css/tlania-fonts.css" />
    <link rel="stylesheet" href="../themes/{$THEMENAME}/css/tlania-tokens.css" />
    <link rel="stylesheet" href="../themes/{$THEMENAME}/css/tlania-help.css" />
    <link rel="stylesheet" href="../themes/{$THEMENAME}/css/tlania-dark.css" />
    <script>{literal}
    /* Los marcos help/*.php son páginas del framework sin CSS del tema: se les inyecta la apariencia de ayuda de tlania (mismo origen). */
    (function () {
      var base = '../themes/' + {/literal}'{$THEMENAME|escape:"javascript"}'{literal} + '/css/';
      var mode = document.documentElement.getAttribute('data-tl-mode') || 'light';
      document.documentElement.setAttribute('data-tlania-theme', mode);
      function skin(frame) {
        try {
          var doc = frame.contentDocument; if (!doc || !doc.documentElement) { return; }
          doc.documentElement.setAttribute('data-tl-mode', mode);
          if (doc.getElementById('tlania-help-css')) { return; }
          ['tlania-fonts.css', 'tlania-tokens.css', 'tlania-dark.css', 'tlania-help.css'].forEach(function (f, i) {
            var l = doc.createElement('link'); l.rel = 'stylesheet'; l.href = new URL(base + f, window.location.href).href;
            if (i === 3) { l.id = 'tlania-help-css'; }
            (doc.head || doc.documentElement).appendChild(l);
          });
        } catch (e) { /* otro origen: se ignora */ }
      }
      window.addEventListener('DOMContentLoaded', function () {
        Array.prototype.forEach.call(document.querySelectorAll('frame'), function (fr) {
          fr.addEventListener('load', function () { skin(fr); }); skin(fr);
        });
      });
    })();
    {/literal}</script>
  </head>
  <frameset cols="24%,76%" border="0" framespacing="0">
    <frame src="frameLeft.php?id_nodo={$id_nodo}" name="navegacion" noresize>
    <frame src="frameRight.php?id_nodo={$id_nodo}&name_nodo={$name_nodo}" name="contenido" class="mainHelp" noresize>
  </frameset>
</html>
