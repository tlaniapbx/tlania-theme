/*
 * SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
 * SPDX-License-Identifier: GPL-2.0-only
 *
 * Tema tlania: aplica la paleta México Claro a las gráficas de los módulos sin modificarlos.
 * - Chart.js: valores por defecto y un complemento global que recolorea cada gráfica al crearse;
 *   las gráficas que ya existían se recolorean al cargar este archivo.
 * - Flot ($.plot, panel de control) y JustGage (medidores del panel): se envuelven para inyectar colores.
 * Debe cargarse al final de <body>: después de las bibliotecas y antes de que los módulos dibujen
 * en $(document).ready o por AJAX.
 */
(function () {
  'use strict';
  var PALETTE = ['#006847', '#D99A18', '#007F83', '#C65A32', '#CE1126', '#52616B', '#4E9F7B', '#9A6A0B'];
  // Se leen los tokens del tema para que tlania3 (modo oscuro) use sus propios colores de texto y de cuadrícula.
  var css = window.getComputedStyle(document.documentElement);
  function token(name, fallback) { var v = css.getPropertyValue(name).trim(); return v || fallback; }
  var DARK = document.documentElement.getAttribute('data-tl-mode') === 'dark';
  var NEUTRAL = DARK ? '#2C3431' : '#E6ECE9', TEXT = token('--tl-text', '#17212B'), MUTED = token('--tl-text-muted', '#52616B');
  var FONT = "Inter, system-ui, 'Segoe UI', sans-serif";
  if (DARK) { PALETTE = ['#45C98E', '#E0A82E', '#3FB8BC', '#E07A52', '#FF6B7A', '#A9B5B0', '#8FD9B3', '#F2C25B']; }

  function rgba(hex, a) {
    var n = parseInt(hex.slice(1), 16);
    return 'rgba(' + (n >> 16 & 255) + ',' + (n >> 8 & 255) + ',' + (n & 255) + ',' + a + ')';
  }
  function isPlaceholder(c) { return typeof c === 'string' && /^#(ddd|dddddd|eee|eeeeee|ccc|cccccc)$/i.test(c); }

  /* ---------- Chart.js ---------- */
  function recolorChart(config) {
    var type = config.type;
    var data = config.data || {};
    (data.datasets || []).forEach(function (ds, i) {
      var t = ds.type || type;
      var color = PALETTE[i % PALETTE.length];
      if (t === 'pie' || t === 'doughnut' || t === 'polarArea') {
        var n = (ds.data || []).length;
        if (Array.isArray(ds.backgroundColor) && ds.backgroundColor.every(isPlaceholder)) { return; }
        ds.backgroundColor = []; for (var k = 0; k < n; k++) { ds.backgroundColor.push(PALETTE[k % PALETTE.length]); }
        ds.borderColor = DARK ? '#121514' : '#FFFFFF'; ds.borderWidth = 2; ds.hoverOffset = 6;
      } else if (t === 'line') {
        ds.borderColor = color; ds.pointBackgroundColor = color; ds.pointBorderColor = DARK ? '#121514' : '#FFFFFF';
        ds.backgroundColor = ds.fill ? rgba(color, .14) : color;
        ds.borderWidth = 2; ds.tension = ds.tension == null ? .3 : ds.tension; ds.pointRadius = ds.pointRadius == null ? 2 : ds.pointRadius;
      } else {
        ds.backgroundColor = color; ds.borderColor = color; ds.borderWidth = 0;
        ds.borderRadius = ds.borderRadius == null ? 6 : ds.borderRadius; ds.maxBarThickness = ds.maxBarThickness || 48;
      }
    });
  }
  function setupChartJs(Chart) {
    var d = Chart.defaults;
    d.font.family = FONT; d.font.size = 12; d.color = MUTED; d.borderColor = NEUTRAL;
    if (d.plugins) {
      if (d.plugins.legend && d.plugins.legend.labels) { d.plugins.legend.labels.usePointStyle = true; d.plugins.legend.labels.color = TEXT; }
      if (d.plugins.tooltip) {
        d.plugins.tooltip.backgroundColor = TEXT; d.plugins.tooltip.padding = 10; d.plugins.tooltip.cornerRadius = 8;
        d.plugins.tooltip.titleFont = { family: FONT, weight: '600' }; d.plugins.tooltip.bodyFont = { family: FONT };
      }
      if (d.plugins.title) { d.plugins.title.color = TEXT; d.plugins.title.font = { family: FONT, size: 14, weight: '600' }; }
    }
    Chart.register({ id: 'tlaniaPalette', beforeInit: function (chart) { recolorChart(chart.config); } });
    var list = Chart.instances ? Object.keys(Chart.instances).map(function (k) { return Chart.instances[k]; }) : [];
    list.forEach(function (chart) { recolorChart(chart.config); chart.update('none'); });
  }
  if (window.Chart && window.Chart.register) { setupChartJs(window.Chart); }

  /* ---------- Flot ---------- */
  var $ = window.jQuery;
  if ($ && typeof $.plot === 'function' && !$.plot.tlania) {
    var origPlot = $.plot;
    var wrapped = function (placeholder, data, options) {
      options = options || {};
      (data || []).forEach(function (s, i) {
        if (!s || typeof s !== 'object' || Array.isArray(s)) { return; }
        var c = PALETTE[i % PALETTE.length];
        s.color = c;
        if (s.lines && s.lines.fill || (options.series && options.series.lines && options.series.lines.fill)) {
          s.lines = $.extend({}, s.lines, { fillColor: rgba(c, .12), lineWidth: 2 });
        }
        delete s.fillColor;
      });
      var axisFont = { size: 11, lineHeight: 13, family: FONT, color: MUTED };
      (options.yaxes || []).forEach(function (ax, i) { ax.font = $.extend({}, ax.font, axisFont, { color: PALETTE[i % PALETTE.length] }); });
      (options.xaxes || []).forEach(function (ax) { ax.font = $.extend({}, ax.font, axisFont); });
      options.grid = $.extend({}, options.grid, { tickColor: NEUTRAL, borderWidth: 0, color: MUTED });
      options.legend = $.extend({}, options.legend, { labelBoxBorderColor: 'transparent', backgroundOpacity: .9 });
      return origPlot.call(this, placeholder, data, options);
    };
    for (var k in origPlot) { if (Object.prototype.hasOwnProperty.call(origPlot, k)) { wrapped[k] = origPlot[k]; } }
    wrapped.tlania = true;
    $.plot = wrapped;
  }

  /* ---------- JustGage ---------- */
  if (typeof window.JustGage === 'function' && !window.JustGage.tlania) {
    var OrigGage = window.JustGage;
    var Gage = function (config) {
      config = config || {};
      config.levelColors = ['#006847', '#D99A18', '#CE1126'];
      config.gaugeColor = NEUTRAL;
      config.valueFontColor = TEXT; config.valueFontFamily = FONT;
      config.titleFontColor = MUTED; config.titleFontFamily = FONT; config.titleFontWeight = '600';
      config.labelFontColor = MUTED; config.labelFontFamily = FONT;
      config.startAnimationType = 'linear'; config.refreshAnimationType = 'linear';
      if (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches) { config.startAnimationTime = 0; config.refreshAnimationTime = 0; }
      return new OrigGage(config);
    };
    Gage.prototype = OrigGage.prototype; Gage.tlania = true;
    window.JustGage = Gage;
  }
})();
