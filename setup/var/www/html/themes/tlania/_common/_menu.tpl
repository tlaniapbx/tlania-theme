{* Tema tlania (México Claro): menú lateral, encabezado y cabecera de página.
   Abre .main-content > #neo-contentbox > #neo-contentbox-maincolumn > .neo-module-content; index.tpl los cierra.
   Conserva los identificadores que usan libs/js/base.js, sticky_note.js, tlania-shell.js y los módulos. *}
<input type="hidden" id="userMenuColor" value="{$MENU_COLOR}" />
<input type="hidden" id="toolTip_addBookmark" value="{$ADD_BOOKMARK}" />
<input type="hidden" id="toolTip_removeBookmark" value="{$REMOVE_BOOKMARK}" />
<input type="hidden" id="toolTip_addingBookmark" value="{$ADDING_BOOKMARK}" />
<input type="hidden" id="toolTip_removingBookmark" value="{$REMOVING_BOOKMARK}" />
<input type="hidden" id="toolTip_hideTab" value="{$HIDE_IZQTAB}" />
<input type="hidden" id="toolTip_showTab" value="{$SHOW_IZQTAB}" />
<input type="hidden" id="toolTip_hidingTab" value="{$HIDING_IZQTAB}" />
<input type="hidden" id="toolTip_showingTab" value="{$SHOWING_IZQTAB}" />
<input type="hidden" id="amount_char_label" value="{$AMOUNT_CHARACTERS}" />
<input type="hidden" id="save_note_label" value="{$MSG_SAVE_NOTE}" />
<input type="hidden" id="get_note_label" value="{$MSG_GET_NOTE}" />
<input type="hidden" id="tlania_theme_name" value="{$THEMENAME}" />
<input type="hidden" id="lbl_no_description" value="{$LBL_NO_STICKY}" />

<a class="tl-skip" href="#neo-contentbox">{$SHELL_SKIP|default:'Saltar al contenido'}</a>

<aside class="sidebar-menu" aria-label="Menú principal">
    <header class="logo-env">
        <div class="logo">
            <a href="index.php?menu=dashboard" class="tl-brand" aria-label="TLANIA PBX, ir al panel">
                <img class="tl-brand__full" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/logo/logo-horizontal.svg" width="168" height="44" alt="" />
                <img class="tl-brand__mark" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/logo/emblema.svg" width="40" height="40" alt="" />
            </a>
        </div>
    </header>

    <nav class="tl-nav">
        <ul id="main-menu">
        {foreach from=$arrMainMenu key=idMenu item=menu name=menuMain}
            <li class="tl-nav__group{if $idMenu eq $idMainMenuSelected} active opened{/if}">
                <a href="index.php?menu={$idMenu}" class="tl-nav__group-link" title="{$menu.Name|escape:html}">
                    <img class="tl-nav__icon" src="{$menu.icon_url}" width="20" height="20" alt="" />
                    <span class="tl-nav__label">{$menu.Name}</span>
                </a>
                <ul>
                {foreach from=$menu.children key=idSubMenu item=subMenu}
                    <li{if $idSubMenu eq $idSubMenuSelected} class="active opened"{/if}>
                    {if $subMenu.Type eq "popup"}
                        <a href="{$subMenu.Link}" target="{$idSubMenu}" title="{$subMenu.Name|escape:html}">
                    {else}
                        <a href="index.php?menu={$idSubMenu}" title="{$subMenu.Name|escape:html}"{if $idSubMenu eq $idSubMenuSelected && empty($idSubMenu2Selected)} aria-current="page"{/if}>
                    {/if}
                            <img class="tl-nav__icon" src="{$subMenu.icon_url}" width="20" height="20" alt="" />
                            <span class="tl-nav__label">{$subMenu.Name}</span>
                        </a>
                    {if $subMenu.children}
                        <ul>
                        {foreach from=$subMenu.children key=idSubMenu2 item=subMenu2}
                            <li{if $idSubMenu2 eq $idSubMenu2Selected} class="active"{/if}>
                            {if $subMenu2.Type eq "popup"}
                                <a href="{$subMenu2.Link}" target="{$idSubMenu2}">
                            {else}
                                <a href="index.php?menu={$idSubMenu2}"{if $idSubMenu2 eq $idSubMenu2Selected} aria-current="page"{/if}>
                            {/if}
                                    <img class="tl-nav__icon tl-nav__icon--sm" src="{$subMenu2.icon_url}" width="16" height="16" alt="" />
                                    <span class="tl-nav__label">{$subMenu2.Name}</span>
                                </a>
                            </li>
                        {/foreach}
                        </ul>
                    {/if}
                    </li>
                {/foreach}
                </ul>
            </li>
        {/foreach}
        {$SHORTCUT}
        </ul>
    </nav>

    <div class="tl-nav__foot sidebar-collapse">
        <a href="#" class="sidebar-collapse-icon tl-nav__collapse" aria-label="Contraer o expandir el menú">
            <i class="fa fa-angle-double-left" aria-hidden="true"></i>
            <span class="tl-nav__label">{$SHELL_COLLAPSE|default:'Contraer menú'}</span>
        </a>
    </div>
</aside>

<div class="main-content">
<header class="tl-topbar">
    <div class="sidebar-mobile-menu">
        <a href="#" class="tl-iconbtn" aria-label="Abrir menú"><i class="fa fa-bars" aria-hidden="true"></i></a>
    </div>
    <a href="index.php?menu=dashboard" class="tl-topbar__mark" aria-label="TLANIA PBX, ir al panel">
        <img src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/logo/emblema.svg" width="32" height="32" alt="" />
    </a>

    <div class="tl-topbar__friso" aria-hidden="true">
        <span class="tl-friso__band"></span>
        <img class="tl-friso__center" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/grecas/friso-quetzalcoatl-simetrico.webp" alt="" />
        <span class="tl-friso__band tl-friso__band--end"></span>
    </div>

    <form class="tl-search" method="get" action="" role="search">
        <i class="fa fa-search tl-search__icon" aria-hidden="true"></i>
        <label class="tl-sr" for="search_module_tlania">{$MODULES_SEARCH}</label>
        <input type="text" id="search_module_tlania" name="search_module_tlania" class="search-input" placeholder="Buscar en TLANIA…" autocomplete="off" />
        <kbd class="tl-search__kbd" aria-hidden="true">Ctrl K</kbd>
    </form>

    <ul class="tl-topbar__actions">
        <li id="header_notification_bar" class="dropdown notifications">
            <a data-toggle="dropdown" href="#" class="tl-iconbtn" aria-label="Notificaciones{if $NOTIFICATIONS.COUNT}: {$NOTIFICATIONS.COUNT} sin leer{/if}" aria-haspopup="true">
                <i id="notibell" class="fa fa-bell-o {$ANIMATE_NOTIFICATION}" aria-hidden="true"></i>
                {if $NOTIFICATIONS.COUNT}<span class="tl-badge-count">{$NOTIFICATIONS.COUNT}</span>{/if}
            </a>
            <ul class="dropdown-menu dropdown-menu-right tl-menu tl-notifications">
                <li class="tl-menu__title">{$NOTIFICATIONS.LBL_NOTIFICATION_SYSTEM}</li>
                {foreach from=$NOTIFICATIONS.NOTIFICATIONS_PUBLIC item=NOTI}
                <li id="notiitem{$NOTI.id}" class="tl-noti tl-noti--{if $NOTI.level == "warning"}warning{elseif $NOTI.level == "error"}danger{else}info{/if}">
                    <a href="#" onclick='readNoti("{$NOTI.id}"); return false;'><i class="fa {if $NOTI.level == "warning"}fa-exclamation-triangle{elseif $NOTI.level == "error"}fa-times-circle{else}fa-info-circle{/if}" aria-hidden="true"></i><span>{$NOTI.content}</span></a>
                </li>
                {foreachelse}
                <li class="tl-menu__empty">{$NOTIFICATIONS.TXT_NO_NOTIFICATIONS}</li>
                {/foreach}
                <li class="tl-menu__title">{$NOTIFICATIONS.LBL_NOTIFICATION_USER}</li>
                {foreach from=$NOTIFICATIONS.NOTIFICATIONS_PRIVATE item=NOTI}
                <li class="tl-noti tl-noti--{if $NOTI.level == "warning"}warning{elseif $NOTI.level == "error"}danger{else}info{/if}">
                    <a href="#"><i class="fa {if $NOTI.level == "warning"}fa-exclamation-triangle{elseif $NOTI.level == "error"}fa-times-circle{else}fa-info-circle{/if}" aria-hidden="true"></i><span>{$NOTI.content}</span></a>
                </li>
                {foreachelse}
                <li class="tl-menu__empty">{$NOTIFICATIONS.TXT_NO_NOTIFICATIONS}</li>
                {/foreach}
            </ul>
        </li>

        <li id="header_registration_info" class="dropdown">
            <a data-toggle="dropdown" href="#" class="tl-iconbtn" aria-label="Información de TLANIA" aria-haspopup="true"><i class="fa fa-question-circle" aria-hidden="true"></i></a>
            <ul class="dropdown-menu dropdown-menu-right tl-menu">
                <li><a href="#" id="viewDetailsRPMs"><i class="fa fa-cube" aria-hidden="true"></i>{$VersionDetails}</a></li>
                <li><a href="{$PRODUCT_URL}" target="_blank" rel="noopener"><i class="fa fa-external-link" aria-hidden="true"></i>{$TlaniaWebsite}</a></li>
                <li><a href="{$PRODUCT_DOCS_URL}" target="_blank" rel="noopener"><i class="fa fa-book" aria-hidden="true"></i>{$DOCUMENTATION}</a></li>
                <li><a href="#" id="dialogabouttlania"><i class="fa fa-info-circle" aria-hidden="true"></i>{$ABOUT_TLANIA2}</a></li>
            </ul>
        </li>

{if $TLANIA_PANELS}
        <li id="header_open_sidebar">
            <a href="#" class="tl-avatarbtn" data-toggle="chat" data-collapse-sidebar="1" aria-label="Abrir el panel de TLANIA IA" title="TLANIA IA">
                <img src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/tania/avatares/saludo.webp" width="36" height="36" alt="" />
            </a>
        </li>
{/if}

        <li class="dropdown tl-user profile-info">
            <a href="#" class="dropdown-toggle tl-user__chip" data-toggle="dropdown" aria-haspopup="true">
                <span class="tl-user__initial" aria-hidden="true">{$USER_LOGIN|truncate:1:"":true|upper}</span>
                <span class="tl-user__name">{$USER_LOGIN}</span>
                <i class="fa fa-angle-down" aria-hidden="true"></i>
            </a>
            <ul class="dropdown-menu dropdown-menu-right tl-menu">
                <li><a href="#" class="setadminpassword"><i class="fa fa-key" aria-hidden="true"></i>{$CHANGE_PASSWORD}</a></li>
                <li><a href="index.php?logout=yes"><i class="fa fa-sign-out" aria-hidden="true"></i>{$LOGOUT}</a></li>
            </ul>
        </li>
    </ul>
</header>

<div class="tl-pagehead">
    <div class="tl-pagehead__text">
        <ol class="breadcrumb tl-breadcrumb" aria-label="Ruta de navegación">
            <li><a href="index.php?menu=dashboard">{$SHELL_HOME|default:'Inicio'}</a></li>
            {foreach from=$BREADCRUMB item=value name=menu}
            <li{if $smarty.foreach.menu.last} class="active" aria-current="page"{/if}>{$value}</li>
            {/foreach}
        </ol>
        {if $PAGE_TITLE}<h1 class="tl-pagehead__title">{$PAGE_TITLE}</h1>{/if}
    </div>
    <div class="tl-pagehead__actions">
        <a id="tenant-help" class="tl-btn tl-btn--ghost" href="#" onclick="popUp('help/?id_nodo={if !empty($idSubMenu2Selected)}{$idSubMenu2Selected}&name_nodo={$nameSubMenu2Selected}{else}{$idSubMenuSelected}&name_nodo={$nameSubMenuSelected}{/if}','1000','460'); return false;">
            <i class="fa fa-life-ring" aria-hidden="true"></i><span>{$SHELL_HELP|default:'Ayuda'}</span>
        </a>
        <a id="togglestickynote1" class="tl-btn tl-btn--ghost" href="#">
            <i class="fa fa-sticky-note-o" aria-hidden="true"></i><span>{$SHELL_NOTES|default:'Notas'}</span>
        </a>
    </div>
</div>

<div id="neo-contentbox">
    <div id="neo-contentbox-maincolumn">
        <input type="hidden" id="tlania_framework_module_id" value="{if empty($idSubMenu2Selected)}{$idSubMenuSelected}{else}{$idSubMenu2Selected}{/if}" />
        <input type="hidden" id="tlania_framework_webCommon" value="{$WEBCOMMON}" />
        <div class="neo-module-content">
