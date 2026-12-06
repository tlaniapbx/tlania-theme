<?php
/*
 * Tlania PBX
 * Open Source IP Telephony and Unified Communications
 * https://github.com/tlaniapbx
 * Based on Issabel 5
 *
 * SPDX-FileCopyrightText: Copyright (c) 2021 Issabel Foundation
 * SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
 * SPDX-License-Identifier: GPL-2.0-only
 *
 * Tema tlania3 (México Claro con contraste en negro; es el mismo diseño que tlania). Asigna a cada entrada
 * del menú un icono del catálogo (images/tlania/iconos/compact/<slug>.svg), la ruta de navegación, los accesos directos
 * y las notificaciones. Solo se carga un tema por petición.
 */

function themeSetup(&$smarty, $selectedMenu, $pdbACL, $pACL, $idUser)
{
    $arrMainMenu = $smarty->get_template_vars('arrMainMenu');
    // Se usa el nombre de la carpeta del tema para que este mismo archivo sirva a tlania y a tlania3.
    $iconBase = $smarty->get_template_vars('WEBPATH').'themes/'.basename(__DIR__).'/images/tlania/iconos/compact/';

    foreach ($arrMainMenu as $idMenu => $menu) {
        $arrMainMenu[$idMenu]['icon_url'] = $iconBase.tlaniaMenuIcon($idMenu).'.svg';
        if (empty($menu['children']) || !is_array($menu['children'])) continue;
        foreach ($menu['children'] as $idSub => $sub) {
            $arrMainMenu[$idMenu]['children'][$idSub]['icon_url'] = $iconBase.tlaniaMenuIcon($idSub).'.svg';
            if (empty($sub['children']) || !is_array($sub['children'])) continue;
            foreach ($sub['children'] as $idSub2 => $sub2) {
                $arrMainMenu[$idMenu]['children'][$idSub]['children'][$idSub2]['icon_url'] =
                    $iconBase.tlaniaMenuIcon($idSub2).'.svg';
            }
        }
    }

    $breadcrumb = tlaniaBreadcrumb($arrMainMenu, $selectedMenu);
    $smarty->assign('arrMainMenu', $arrMainMenu);
    $smarty->assign('LANG', get_language());
    $smarty->assign(array(
        'ABOUT_TLANIA2'      => _tr('About Tlania'),
        'HELP'               => _tr('HELP'),
        'USER_LOGIN'         => $_SESSION['tlania_user'],
        'USER_ID'            => $idUser,
        'EXTENSION'          => $pACL->getUserExtension($_SESSION['tlania_user']),
        'CHANGE_PASSWORD'    => _tr('Change Tlania Password'),
        'MODULES_SEARCH'     => _tr('Search modules'),
        'ADD_BOOKMARK'       => _tr('Add Bookmark'),
        'REMOVE_BOOKMARK'    => _tr('Remove Bookmark'),
        'ADDING_BOOKMARK'    => _tr('Adding Bookmark'),
        'REMOVING_BOOKMARK'  => _tr('Removing Bookmark'),
        'HIDING_IZQTAB'      => _tr('Hiding left panel'),
        'SHOWING_IZQTAB'     => _tr('Loading left panel'),
        'HIDE_IZQTAB'        => _tr('Hide left panel'),
        'SHOW_IZQTAB'        => _tr('Load left panel'),
        'viewMenuTab'        => getStatusNeoTabToggle($pdbACL, $idUser),
        'MENU_COLOR'         => getMenuColorByMenu($pdbACL, $idUser),
        'IMG_BOOKMARKS'      => menuIsBookmark($pdbACL, $idUser, $selectedMenu) ? 'bookmarkon.png' : 'bookmark.png',
        'SHORTCUT'           => loadShortcut($pdbACL, $idUser, $smarty),
        'BREADCRUMB'         => $breadcrumb,
        'PAGE_TITLE'         => empty($breadcrumb) ? '' : end($breadcrumb),
        'NOTIFICATIONS'      => tlaniaNotifications($pdbACL, $idUser),
    ));
}

/* Icono del catálogo para cada identificador de menú; los desconocidos usan «modulos». */
function tlaniaMenuIcon($idMenu)
{
    static $map = array(
        // Grupos de primer nivel
        'system' => 'sistema', 'pbxconfig' => 'pbx', 'reports' => 'reportes', 'security' => 'seguridad',
        'email_admin' => 'correo-electronico', 'agenda' => 'agenda', 'extras' => 'addons',
        'my_extension' => 'extensiones', 'addons' => 'modulos', 'im' => 'chat', 'fax' => 'fax',
        // Sistema
        'sysdash' => 'dashboard', 'dashboard' => 'dashboard', 'applet_admin' => 'modulos',
        'network' => 'red', 'network_parameters' => 'red', 'dhcp_server' => 'servidor',
        'dhcp_clientlist' => 'registros', 'dhcp_by_mac' => 'parametros', 'ping' => 'monitoreo',
        'usermgr' => 'usuarios', 'userlist' => 'usuarios', 'grouplist' => 'roles-y-permisos',
        'group_permission' => 'accesos', 'shutdown' => 'servicios', 'hardware_detector' => 'herramientas',
        'betachannel' => 'actualizacion', 'updates' => 'actualizacion', 'packages' => 'addons',
        'repositories' => 'sincronizacion', 'backup_restore' => 'respaldo', 'preferences' => 'configuracion',
        'time_config' => 'horarios', 'currency' => 'parametros', 'language' => 'configuracion',
        'themes_system' => 'plantillas', 'storage' => 'base-de-datos',
        // PBX
        'pbxadmin' => 'pbx', 'control_panel' => 'operador', 'voicemail' => 'buzon-de-voz',
        'monitoring' => 'grabaciones', 'endpoints' => 'extensiones', 'endpoint_configurator' => 'extensiones',
        'endpoints_batch' => 'plantillas', 'extensions_batch' => 'extensiones', 'qr_batch' => 'app-movil',
        'conference' => 'conferencia', 'tools' => 'herramientas', 'asterisk_cli' => 'herramientas',
        'file_editor' => 'documentacion', 'festival' => 'anuncios', 'recordings' => 'grabaciones',
        // Reportes
        'cdrreport' => 'registros', 'channelusage' => 'monitoreo', 'billing' => 'reportes',
        'billing_rates' => 'parametros', 'billing_report' => 'reportes', 'dest_distribution' => 'rutas-salientes',
        'billing_setup' => 'configuracion', 'asterisk_log' => 'registros', 'graphic_report' => 'reportes',
        'summary_by_extension' => 'extensiones', 'missed_calls' => 'alertas',
        // Seguridad
        'sec_firewall' => 'firewall', 'sec_rules' => 'firewall', 'sec_ports' => 'red',
        'sec_portknock_if' => 'accesos', 'sec_portknock_users' => 'usuarios', 'sec_whitelist' => 'accesos',
        'sec_geoip_key' => 'autenticacion', 'sec_geoip_map' => 'nube', 'fail2ban' => 'lista-negra',
        'sec_fb_admin' => 'configuracion', 'sec_fb_banned' => 'lista-negra', 'sec_accessaudit' => 'auditoria',
        'sec_weak_keys' => 'autenticacion', 'sec_advanced_settings' => 'parametros', 'sec_letsencrypt' => 'seguridad',
        // Correo
        'email_domains' => 'nube', 'email_accounts' => 'correo-electronico', 'email_relay' => 'rutas-salientes',
        'antispam' => 'lista-negra', 'remote_smtp' => 'servidor', 'webmail' => 'correo-electronico',
        'email_list' => 'usuarios', 'email_stats' => 'reportes', 'vacations' => 'horarios',
        // Agenda, extras, mi extensión
        'calendar' => 'agenda', 'address_book' => 'agenda', 'meet' => 'videollamada', 'myex_config' => 'configuracion',
    );
    return isset($map[$idMenu]) ? $map[$idMenu] : 'modulos';
}

/* Nombres de la ruta desde el grupo hasta el módulo seleccionado (hasta tres niveles). */
function tlaniaBreadcrumb($arrMainMenu, $currentMenu)
{
    foreach ($arrMainMenu as $key => $value) {
        if ($key == $currentMenu) return array($value['Name']);
        if (empty($value['children'])) continue;
        foreach ($value['children'] as $akey) {
            if ($akey['id'] == $currentMenu) return array($value['Name'], $akey['Name']);
            if (empty($akey['HasChild']) || empty($akey['children'])) continue;
            foreach ($akey['children'] as $bkey => $bvalue) {
                if ($bkey == $currentMenu) return array($value['Name'], $akey['Name'], $bvalue['Name']);
            }
        }
    }
    return array();
}

function tlaniaNotifications($pdbACL, $idUser)
{
    require_once 'libs/paloSantoNotification.class.php';
    $pNot = new paloNotification($pdbACL);
    $public = $pNot->listPublicNotifications(3);
    $private = $pNot->listUserNotifications($idUser, 3);
    return array(
        'LBL_NOTIFICATION_SYSTEM' => _tr('System'),
        'LBL_NOTIFICATION_USER'   => _tr('User'),
        'NOTIFICATIONS_PUBLIC'    => $public,
        'NOTIFICATIONS_PRIVATE'   => $private,
        'COUNT'                   => (is_array($public) ? count($public) : 0) + (is_array($private) ? count($private) : 0),
        'TXT_NO_NOTIFICATIONS'    => _tr('No notifications'),
    );
}
?>
