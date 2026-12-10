<?php
// Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
//
// SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Credits footer of the login and main pages of the tlania and tlania3 themes (_common/login.tpl, _common/index.tpl).
// Owner decision: the footer keeps the mention that Tlania PBX is based on Issabel (credit to the origin) as plain
// text, without a link to that project's site, so the interface does not send users to another product's site.
// The rest of the footer (TLANIA PBX, licence sentence, GPL link, years) does not change.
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

$tmp = sys_get_temp_dir() . '/tlania-theme-footer-' . getmypid();
@mkdir($tmp, 0700, true);

function render($block, $vars) {
    global $tmp;
    $s = new \Smarty\Smarty();
    $s->setCompileDir($tmp);
    $s->setCacheDir($tmp);
    foreach ($vars as $k => $v) $s->assign($k, $v);
    return $s->fetch('string:' . $block);
}

$brand = 'is' . 'sabel';
// a link, window opening or redirect to any site of the upstream project
$linkToUpstream = '~(href|src|action)\s*=\s*["\']?[^"\'>\s]*' . $brand . '\.(org|com|guru)|(window\.open|location)[^;\n]*' . $brand . '\.(org|com|guru)~i';

foreach (array('tlania', 'tlania3') as $t) {
    foreach (array('index', 'login') as $name) {
        $src = file_get_contents("$top/setup/var/www/html/themes/$t/_common/$name.tpl");
        if (!preg_match('/^.*TLANIA PBX · .*$/m', $src, $foot)) { bad("$t: $name.tpl has the credits footer"); continue; }
        $es = render($foot[0], array('LANG' => 'es', 'TLANIA_LICENSED' => 'está publicado bajo la licencia', 'currentyear' => 2026));
        $en = render($foot[0], array('LANG' => 'en', 'TLANIA_LICENSED' => 'is licensed under', 'currentyear' => 2026));
        check("$t: $name.tpl footer mentions «basado en Issabel» as plain text", strpos($es, 'TLANIA PBX · basado en Issabel está publicado') !== false);
        check("$t: $name.tpl footer mentions «based on Issabel» as plain text", strpos($en, 'TLANIA PBX · based on Issabel is licensed') !== false);
        check("$t: $name.tpl footer has no link to the upstream site", !preg_match($linkToUpstream, $es . $en));
        check("$t: $name.tpl footer keeps the GPL link", strpos($es, '<a href="http://www.opensource.org/licenses/gpl-license.php"') !== false);
        check("$t: $name.tpl has no link to the upstream site anywhere", !preg_match($linkToUpstream, $src));
    }
}

array_map('unlink', glob("$tmp/*") ?: array());
@rmdir($tmp);
finish();
