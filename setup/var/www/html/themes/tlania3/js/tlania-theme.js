/*
 * SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
 * SPDX-License-Identifier: GPL-2.0-only
 *
 * Tema tlania: comportamiento propio del tema (no lo comparten otros temas).
 * - Ctrl+K o «/» enfocan la búsqueda de módulos (#search_module_tlania).
 * - En móvil el menú lateral es un cajón con fondo; Escape o el fondo lo cierran.
 * - Recuerda si el menú lateral está contraído (localStorage).
 * - Una tabla estándar sin filas muestra el estado vacío con Tania.
 * - Las tablas de DataTables con Responsive se recalculan cuando terminan de cargar las fuentes del tema.
 */
// Carpeta del tema (…/themes/<nombre>/), calculada a partir de la URL de este mismo script; así el tema
// funciona con cualquier nombre de carpeta o ruta de instalación.
var THEME_ROOT = new URL('../', document.currentScript.src).href;

(function () {
  'use strict';
  var KEY = 'tlania-nav-collapsed';
  var container = document.querySelector('.page-container');
  if (!container) { return; }
  var mobile = window.matchMedia('(max-width: 767px)');

  try { if (localStorage.getItem(KEY) === '1' && !mobile.matches) { container.classList.add('sidebar-collapsed'); } } catch (e) {}

  document.addEventListener('click', function (e) {
    if (e.target.closest('.sidebar-collapse-icon')) {
      // tlania-shell.js ya alternó la clase en su propio manejador; aquí solo se guarda el resultado para
      // recordar el estado del menú en la siguiente visita.
      setTimeout(function () {
        try { localStorage.setItem(KEY, container.classList.contains('sidebar-collapsed') ? '1' : '0'); } catch (err) {}
      }, 0);
    }
    if (e.target.closest('.sidebar-mobile-menu a')) { container.classList.toggle('tl-nav-open'); }
    if (e.target.closest('.tl-scrim')) { container.classList.remove('tl-nav-open'); }
  });

  var search = document.getElementById('search_module_tlania');
  document.addEventListener('keydown', function (e) {
    var tag = (e.target.tagName || '').toLowerCase();
    var typing = tag === 'input' || tag === 'textarea' || tag === 'select' || e.target.isContentEditable;
    if (search && ((e.key === 'k' || e.key === 'K') && (e.ctrlKey || e.metaKey) || (e.key === '/' && !typing))) {
      e.preventDefault(); search.focus(); search.select();
    }
    if (e.key === 'Escape') { container.classList.remove('tl-nav-open'); }
  });

  // Estado vacío para las tablas estándar sin filas de datos. Las imágenes se resuelven a partir de la carpeta
  // de este script, de modo que el tema puede instalarse en cualquier ruta.
  var imgDir = new URL('images/tlania/', THEME_ROOT).href;
  Array.prototype.forEach.call(document.querySelectorAll('table.tlania-standard-table'), function (table) {
    var body = table.tBodies[0];
    if (!body) { return; }
    // Si la tabla ya imprime una sola fila de «ningún registro», se conserva su texto y se agrega a Tania encima.
    if (body.rows.length === 1 && body.rows[0].cells.length === 1 && body.rows[0].cells[0].colSpan > 1) {
      var only = body.rows[0].cells[0];
      var text = only.textContent.trim();
      only.className += ' tl-empty-cell';
      only.innerHTML = '<div class="tl-empty"><img src="' + imgDir + 'tania/presentando-lateral.webp" alt="" width="120" height="120"><strong></strong></div>';
      only.querySelector('strong').textContent = text || 'No hay registros';
      return;
    }
    if (body.rows.length > 0) { return; }
    var cols = (table.tHead && table.tHead.rows[0]) ? table.tHead.rows[0].cells.length : 1;
    var row = body.insertRow(); var cell = row.insertCell();
    cell.colSpan = cols;
    cell.innerHTML = '<div class="tl-empty"><img src="' + imgDir + 'tania/presentando-lateral.webp" alt="" width="120" height="120"><strong>No hay registros</strong><span>Cuando agregue uno, aparecerá aquí.</span></div>';
  });

  // DataTables Responsive (Reporte CDR) elige las columnas visibles al iniciar; si las fuentes del tema terminan de cargar
  // después, las columnas miden más y la tabla sale de su contenedor. Con las fuentes listas se vuelve a calcular una vez.
  if (document.fonts && document.fonts.ready) {
    document.fonts.ready.then(function () {
      var jq = window.jQuery;
      if (!jq || !jq.fn.dataTable || !jq.fn.dataTable.tables) { return; }
      try { jq.fn.dataTable.tables({ visible: true, api: true }).columns.adjust().responsive.recalc(); } catch (err) {}
    });
  }
})();

/*
 * Tema tlania: apariencia de la administración de la PBX (/admin/) dentro del marco de pbxadmin.
 * admin/views/header.php enlaza las hojas de tania3 (modo oscuro); aquí se desactivan dentro del marco y se
 * inyectan las de tlania. Solo marcos del mismo origen; no modifica archivos de TlaniaPBX.
 */
(function () {
  'use strict';
  // Las rutas son relativas a este script, por lo que el tema funciona con cualquier nombre de carpeta o ruta de instalación.
  var base = new URL('css/', THEME_ROOT).href;
  var themeFolder = THEME_ROOT.replace(/\/$/, '').split('/').pop();

  function adminDoc(frame) {
    try {
      var doc = frame.contentDocument;
      if (!doc || !doc.documentElement) { return null; }
      return /(^|\/)admin(\/|$)/.test(frame.contentWindow.location.pathname) ? doc : null;
    } catch (e) { return null; }
  }

  var imgBase = new URL('images/tlania/', THEME_ROOT).href;
  // Icono del catálogo para cada sección de la PBX (config.php?display=<id>); las secciones que no aparecen aquí se quedan sin icono.
  var ICONS = {
    extensions: 'extensiones', extensionsettings: 'extensiones', bulkextensions: 'extensiones', printextensions: 'extensiones', customextens: 'extensiones',
    trunks: 'troncales', trunkbalance: 'troncales', dahdi: 'troncales', dahdichandids: 'troncales',
    did: 'rutas-entrantes', bulkdids: 'rutas-entrantes', routing: 'rutas-salientes', outroutemsg: 'rutas-salientes',
    ivr: 'ivr-menu', queues: 'colas', queueprio: 'colas', queuemetrics: 'reportes', writequeuelog: 'registros',
    ringgroups: 'grupos-de-llamada', findmefollow: 'grupos-de-llamada', vmblast: 'buzon-de-voz', voicemail: 'buzon-de-voz',
    conferences: 'conferencia', paging: 'anuncios', announcement: 'anuncios', recordings: 'grabaciones', callrecording: 'grabaciones',
    music: 'musica-en-espera', timeconditions: 'horarios', timegroups: 'horarios', daynight: 'horarios', hotelwakeup: 'horarios',
    blacklist: 'lista-negra', weakpasswords: 'autenticacion', pinsets: 'autenticacion', disa: 'accesos',
    directory: 'agenda', phonebook: 'agenda', cidlookup: 'agenda', customerdb: 'base-de-datos', inventorydb: 'base-de-datos', superfecta: 'agenda', setcid: 'parametros',
    fax: 'fax', parking: 'operador', bosssecretary: 'operador', callback: 'operador', dynroute: 'rutas-entrantes', miscdests: 'rutas-salientes', customdests: 'rutas-salientes',
    miscapps: 'addons', modules: 'modulos', featurecodeadmin: 'parametros', dynamicfeatures: 'parametros', languages: 'configuracion',
    advancedsettings: 'configuracion', sipsettings: 'configuracion', pjsipsettings: 'configuracion', iaxsettings: 'configuracion', managersettings: 'api',
    phpagiconf: 'api', customcontexts: 'seguridad', customcontextsadmin: 'seguridad', dialplaninjection: 'herramientas', dundicheck: 'red',
    asteriskinfo: 'monitoreo', logfiles: 'registros', logfiles_settings: 'registros', restart: 'servicios', index: 'dashboard'
  };

  function brand(doc) {
    // Sustituye la marca de tania3 por el emblema de TLANIA y el logotipo del pie de página por el logotipo horizontal.
    var mark = doc.getElementById('MENU_BRAND_IMAGE_TANGO_LEFT');
    if (mark && mark.dataset.tl !== '1') { mark.src = imgBase + 'logo/emblema.svg'; mark.alt = 'TLANIA PBX'; mark.dataset.tl = '1'; mark.style.height = '36px'; mark.style.maxHeight = '36px'; }
    var foot = doc.getElementById('footer_logo1');
    if (foot && foot.dataset.tl !== '1') { foot.src = imgBase + 'logo/logo-horizontal.svg'; foot.alt = 'TLANIA PBX'; foot.dataset.tl = '1'; foot.style.height = '32px'; foot.style.width = 'auto'; }
    Array.prototype.forEach.call(doc.querySelectorAll('img[src*="/themes/tania"]'), function (img) {
      if (img.dataset.tl === '1') { return; }
      img.src = imgBase + 'logo/emblema.svg'; img.dataset.tl = '1';
    });
    Array.prototype.forEach.call(doc.querySelectorAll('.navbar-dropdown a.navbar-item[href*="display="]'), function (a) {
      if (a.querySelector('.tl-pbx-icon')) { return; }
      var m = /display=([a-z_0-9]+)/.exec(a.getAttribute('href'));
      var slug = m && ICONS[m[1]];
      if (!slug) { return; }
      var img = doc.createElement('img');
      img.className = 'tl-pbx-icon'; img.src = imgBase + 'iconos/compact/' + slug + '.svg'; img.alt = ''; img.width = 18; img.height = 18;
      a.insertBefore(img, a.firstChild);
    });
  }

  function skin(frame) {
    var doc = adminDoc(frame);
    if (!doc) { return; }
    if (doc.body) { brand(doc); }
    var root = doc.documentElement;
    // tl-pbx--framed: el marco está dentro de la consola (tlania-pbx.css oculta el logotipo repetido en pantalla angosta)
    root.classList.add('tl-pbx', 'tl-pbx--framed');
    root.removeAttribute('data-tlania-theme');
    var mode = document.documentElement.getAttribute('data-tl-mode');
    if (mode) { root.setAttribute('data-tl-mode', mode); } else { root.removeAttribute('data-tl-mode'); }
    Array.prototype.forEach.call(doc.querySelectorAll('link[rel=stylesheet]'), function (l) {
      var m = /\/themes\/([^\/]+)\/css\//.exec(l.href);
      if (m && m[1] !== themeFolder) { l.disabled = true; }
    });
    if (doc.getElementById('tlania-pbx-css')) { return; }
    var head = doc.head || root;
    ['tlania-fonts.css', 'tlania-tokens.css', 'tlania-dark.css', 'tlania-pbx.css'].forEach(function (file, i) {
      var link = doc.createElement('link');
      link.rel = 'stylesheet'; link.href = base + file;
      if (i === 3) { link.id = 'tlania-pbx-css'; }
      head.appendChild(link);
    });
  }

  function watch(frame) {
    frame.addEventListener('load', function () { skin(frame); });
    skin(frame);
    // Los scripts propios del marco pueden agregar hojas de estilo después de que cargue (navegación con Unpoly),
    // así que se vuelve a aplicar el tema cada vez que cambia el <head>.
    frame.addEventListener('load', function () {
      var doc = adminDoc(frame);
      if (!doc || !window.MutationObserver) { return; }
      new MutationObserver(function () { skin(frame); }).observe(doc.head || doc.documentElement, { childList: true });
    });
  }

  Array.prototype.forEach.call(document.querySelectorAll('iframe'), watch);
})();
