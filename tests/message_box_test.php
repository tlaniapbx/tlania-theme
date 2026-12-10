<?php
// Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
//
// SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Module message box of the tlania and tlania3 themes (_common/index.tpl, $mb_title / $mb_message).
// Renders the {if !empty($mb_message)} block of each index.tpl with the real Smarty 5 of tlania-framework:
//   - without $mb_type and with an error title (or no title) the box keeps the error style (tl-alert--danger,
//     role="alert"), as before;
//   - the neutral titles that modules use for notices ("Message", "Information", "Notice" and their Spanish
//     translations, with or without a trailing colon) render as tl-alert--info with role="status";
//   - an explicit $mb_type (success, info, warning, danger) wins; any other value is ignored;
//   - the box keeps id="message_error" and the div_msg_errors* classes (hide_message_error() of base.js).
//   - T6-13: <html lang> of index, login, popup and help follows $LANG (es-MX when empty or "es", pt_BR -> pt-BR) and
//     the footer of index and login says "based on" outside Spanish.
// Smarty: $TLANIA_SMARTY (path to libs/Smarty.class.php), else the one tlania-framework installs.
// Requires: php-cli, tlania-framework (or TLANIA_SMARTY).

$top = dirname(__DIR__);
$smartyClass = getenv('TLANIA_SMARTY') ?: '/var/www/html/libs/smarty/libs/Smarty.class.php';
$pass = 0; $fail = 0;
function ok($m)  { global $pass; $pass++; echo "PASS: $m\n"; }
function bad($m) { global $fail; $fail++; echo "FAIL: $m\n"; }
function check($m, $c) { if ($c) ok($m); else bad($m); }
function finish() { global $pass, $fail; echo "tests: pass=$pass fail=$fail\n"; exit($fail === 0 ? 0 : 1); }

if (!is_file($smartyClass)) { bad("Smarty 5 found at $smartyClass (install tlania-framework or set TLANIA_SMARTY)"); finish(); }
require_once $smartyClass;

$tmp = sys_get_temp_dir() . '/tlania-theme-mb-' . getmypid();
@mkdir($tmp, 0700, true);

// The message box block of an index.tpl: from {if !empty($mb_message)} to its {/if} (nested {if} counted).
function mbBlock($tpl) {
    $src = file_get_contents($tpl);
    $start = strpos($src, '{if !empty($mb_message)}');
    if ($start === false) return null;
    $depth = 0;
    if (!preg_match_all('/\{if\b|\{\/if\}/', $src, $m, PREG_OFFSET_CAPTURE, $start)) return null;
    foreach ($m[0] as $tok) {
        $depth += ($tok[0] === '{/if}') ? -1 : 1;
        if ($depth === 0) return substr($src, $start, $tok[1] + 5 - $start);
    }
    return null;
}

function render($block, $vars) {
    global $tmp;
    $s = new \Smarty\Smarty();
    $s->setCompileDir($tmp);
    $s->setCacheDir($tmp);
    foreach ($vars as $k => $v) $s->assign($k, $v);
    return $s->fetch('string:' . $block);
}

// The alert class and role of the rendered box, or null when nothing was rendered.
function box($html) {
    if (!preg_match('/<div class="([^"]*\btl-alert\b[^"]*)"[^>]*>/', $html, $m)) return null;
    preg_match('/\btl-alert--(\w+)/', $m[1], $k);
    preg_match('/role="(\w+)"/', $m[0], $r);
    return array('kind' => $k[1] ?? '', 'role' => $r[1] ?? '', 'tag' => $m[0]);
}

foreach (array('tlania', 'tlania3') as $t) {
    $tpl = "$top/setup/var/www/html/themes/$t/_common/index.tpl";
    $block = mbBlock($tpl);
    if ($block === null) { bad("$t: index.tpl has the {if !empty(\$mb_message)} block"); continue; }

    $cases = array(
        // [description, vars, expected kind, expected role]
        array('no title (default unchanged)', array('mb_message' => 'x'), 'danger', 'alert'),
        array('title "Error"', array('mb_title' => 'Error', 'mb_message' => 'x'), 'danger', 'alert'),
        array('title "ERROR:"', array('mb_title' => 'ERROR:', 'mb_message' => 'x'), 'danger', 'alert'),
        array('title "Validation Error"', array('mb_title' => 'Validation Error', 'mb_message' => 'x'), 'danger', 'alert'),
        array('title "Error de validación"', array('mb_title' => 'Error de validación', 'mb_message' => 'x'), 'danger', 'alert'),
        array('title "Message"', array('mb_title' => 'Message', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Mensaje"', array('mb_title' => 'Mensaje', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Mensaje:"', array('mb_title' => 'Mensaje:', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Información"', array('mb_title' => 'Información', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Informacion"', array('mb_title' => 'Informacion', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Aviso"', array('mb_title' => 'Aviso', 'mb_message' => 'x'), 'info', 'status'),
        array('title "Notice"', array('mb_title' => 'Notice', 'mb_message' => 'x'), 'info', 'status'),
        array('mb_type success', array('mb_type' => 'success', 'mb_message' => 'x'), 'success', 'status'),
        array('mb_type success over the "Mensaje" title', array('mb_type' => 'success', 'mb_title' => 'Mensaje', 'mb_message' => 'x'), 'success', 'status'),
        array('mb_type warning', array('mb_type' => 'warning', 'mb_message' => 'x'), 'warning', 'alert'),
        array('mb_type danger over the "Mensaje" title', array('mb_type' => 'danger', 'mb_title' => 'Mensaje', 'mb_message' => 'x'), 'danger', 'alert'),
        array('unknown mb_type is ignored', array('mb_type' => 'bogus" onclick="x', 'mb_message' => 'x'), 'danger', 'alert'),
    );
    foreach ($cases as $c) {
        try { $b = box(render($block, $c[1])); } catch (\Throwable $e) { $b = null; echo "  error: " . $e->getMessage() . "\n"; }
        check("$t: {$c[0]} renders tl-alert--{$c[2]} with role=\"{$c[3]}\"",
            $b !== null && $b['kind'] === $c[2] && $b['role'] === $c[3]);
    }

    $html = render($block, array('mb_title' => 'Mensaje', 'mb_message' => 'Asterisk se ha recargado'));
    check("$t: the box keeps id=\"message_error\" and the div_msg_errors classes",
        strpos($html, 'id="message_error"') !== false && strpos($html, 'class="div_msg_errors ') !== false
        && strpos($html, 'div_msg_errors_content') !== false && strpos($html, 'hide_message_error()') !== false);
    check("$t: the title and message are rendered", strpos($html, '>Mensaje<') !== false && strpos($html, 'Asterisk se ha recargado') !== false);
    check("$t: no box without mb_message", box(render($block, array('mb_title' => 'Error'))) === null);
}

// T6-13: the <html> line and the credits footer rendered for each interface language
foreach (array('tlania', 'tlania3') as $t) {
    foreach (array('index', 'login', 'popup', 'help') as $name) {
        $src = file_get_contents("$top/setup/var/www/html/themes/$t/_common/$name.tpl");
        if (!preg_match('/^<html lang=.*$/m', $src, $line)) { bad("$t: $name.tpl has an <html lang> line"); continue; }
        foreach (array(array(null, 'es-MX'), array('es', 'es-MX'), array('en', 'en'), array('pt_BR', 'pt-BR'), array('fr', 'fr')) as $c) {
            $vars = ($c[0] === null) ? array() : array('LANG' => $c[0]);
            check("$t: $name.tpl renders lang=\"{$c[1]}\" for LANG=" . var_export($c[0], true),
                preg_match('/^<html lang="' . preg_quote($c[1], '/') . '"( data-tl-mode="dark")?>$/', render($line[0], $vars)) === 1);
        }
        if ($name !== 'index' && $name !== 'login') continue;
        if (!preg_match('/^.*TLANIA PBX · .*$/m', $src, $foot)) { bad("$t: $name.tpl has the credits footer"); continue; }
        $es = strip_tags(render($foot[0], array('LANG' => 'es', 'TLANIA_LICENSED' => 'está publicado bajo la licencia', 'currentyear' => 2026)));
        $en = strip_tags(render($foot[0], array('LANG' => 'en', 'TLANIA_LICENSED' => 'is licensed under', 'currentyear' => 2026)));
        check("$t: $name.tpl footer in Spanish", strpos($es, 'TLANIA PBX · basado en Issabel está publicado bajo la licencia GPL · 2006–2026') !== false);
        check("$t: $name.tpl footer in English", strpos($en, 'TLANIA PBX · based on Issabel is licensed under GPL · 2006–2026') !== false);
    }
}

array_map('unlink', glob("$tmp/*") ?: array());
@rmdir($tmp);
finish();
