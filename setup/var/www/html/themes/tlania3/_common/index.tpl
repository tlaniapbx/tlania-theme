<!DOCTYPE html>
{* Tema tlania (México Claro). Cierra los contenedores que abre _menu.tpl. *}
<html lang="{if empty($LANG) || $LANG == 'es'}es-MX{else}{$LANG|replace:'_':'-'|escape}{/if}" data-tl-mode="dark">
  <head>
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="theme-color" content="#0A0C0B" />
    <title>{if $PAGE_TITLE}{$PAGE_TITLE} · {/if}TLANIA PBX</title>
    <link rel="icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/favicon.svg" type="image/svg+xml">
    <link rel="icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/favicon.ico" sizes="any">
    <link rel="apple-touch-icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/apple-touch-icon.png">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/bootstrap.css">
    <link rel="stylesheet" href="{$WEBPATH}libs/js/sticky_note/sticky_note.css">

    {$HEADER_LIBS_JQUERY}
    <script src="libs/js/base.js"></script>
    <script src="libs/js/sticky_note/sticky_note.js"></script>
    <script src="libs/js/iframe.js"></script>

    {* Las hojas del tema van después de las del framework (jQuery UI, sticky note) para ganar la cascada. *}
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-fonts.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-shell.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/font-awesome-animation.min.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-tokens.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-layout.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-components.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-legacy.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-modules.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-dark.css">

    {$HEADER}
    {$HEADER_MODULES}
  </head>
  <body class="mainBody page-body tl-app" {$BODYPARAMS}>
    <div class="page-container">

        {$MENU}
                    {if !empty($mb_message)}
                    {* Variant of the module message box. An explicit $mb_type (success, info, warning, danger) wins.
                       Otherwise the neutral titles that modules use for notices ("Message", "Information", "Notice"
                       and their Spanish translations) render as info, and any other title, or none, keeps the error style. *}
                    {$tl_mb_kind = 'danger'}
                    {$tl_mb_key = $mb_title|default:''|strip_tags|lower|regex_replace:'/[\s:.!]+/u':''}
                    {if $tl_mb_key == 'message' || $tl_mb_key == 'mensaje' || $tl_mb_key == 'information' || $tl_mb_key == 'información' || $tl_mb_key == 'informacion' || $tl_mb_key == 'notice' || $tl_mb_key == 'aviso'}{$tl_mb_kind = 'info'}{/if}
                    {if !empty($mb_type) && ($mb_type == 'success' || $mb_type == 'info' || $mb_type == 'warning' || $mb_type == 'danger')}{$tl_mb_kind = $mb_type}{/if}
                    <div class="div_msg_errors tl-alert tl-alert--{$tl_mb_kind}" id="message_error" role="{if $tl_mb_kind == 'success' || $tl_mb_kind == 'info'}status{else}alert{/if}">
                        <i class="fa {if $tl_mb_kind == 'success'}fa-check-circle{elseif $tl_mb_kind == 'info'}fa-info-circle{elseif $tl_mb_kind == 'warning'}fa-exclamation-triangle{else}fa-exclamation-circle{/if} tl-alert__icon" aria-hidden="true"></i>
                        <div class="tl-alert__body">
                            {if !empty($mb_title)}<div class="div_msg_errors_title tl-alert__title">{$mb_title}</div>{/if}
                            <div class="div_msg_errors_content">{$mb_message}</div>
                        </div>
                        <button type="button" class="div_msg_errors_dismiss tl-alert__close" onclick="hide_message_error();" aria-label="Cerrar mensaje"><i class="fa fa-times" aria-hidden="true"></i></button>
                    </div>
                    {/if}
                    {$CONTENT}
                </div>
            </div>
        </div><!-- neo-contentbox -->

        <footer class="tl-footer">
            <span>TLANIA PBX · {if empty($LANG) || $LANG == 'es'}basado en <a href="http://www.issabel.org" target="_blank" rel="noopener">Issabel</a>{else}based on <a href="http://www.issabel.org" target="_blank" rel="noopener">Issabel</a>{/if} {$TLANIA_LICENSED} <a href="http://www.opensource.org/licenses/gpl-license.php" target="_blank" rel="noopener">GPL</a> · 2006–{$currentyear}</span>
        </footer>
        </div><!-- main-content -->

        <div class="tl-scrim" aria-hidden="true"></div>

        <div id="neo-sticky-note">
            <div id="neo-sticky-note-text"></div>
            <div id="neo-sticky-note-text-edit">
                <textarea id="neo-sticky-note-textarea" aria-label="Nota del módulo"></textarea>
                <div id="neo-sticky-note-text-char-count"></div>
                <input type="button" value="{$SAVE_NOTE}" id="neo-submit-button" />
                <div id="auto-popup"><label>AutoPopUp <input type="checkbox" id="neo-sticky-note-auto-popup" value="1" /></label></div>
            </div>
            <div id="neo-sticky-note-text-edit-delete"></div>
        </div>
{if $AUTO_POPUP eq '1'}{literal}
<script type='text/javascript'>
$(document).ready(function(e) {
    $("#neo-sticky-note-auto-popup").prop('checked', true);
    $('#togglestickynote1').trigger('click');
});
</script>
{/literal}{/if}

        <div class="neo-modal-tlania-popup-box">
            <div class="neo-modal-tlania-popup-title"></div>
            <div class="neo-modal-tlania-popup-close"></div>
            <div class="neo-modal-tlania-popup-content"></div>
        </div>
        <div class="neo-modal-tlania-popup-blockmask"></div>
{if $TLANIA_PANELS}
        <aside id="chat" class="fixed tl-rightpanel" aria-label="{$LBL_TLANIA_PANELS_SIDEBAR|escape:html}">
            <div class="chat-inner">
                <h2 class="chat-header">
                    <img src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/tania/avatares/neutral.webp" width="32" height="32" alt="" />
                    <span id="panel-header-text">{$LBL_TLANIA_PANELS_SIDEBAR|escape:html}</span>
                    <a href="#" class="chat-close" aria-label="Cerrar panel"><i class="fa fa-times" aria-hidden="true"></i></a>
                </h2>
                <div id="tlania-panels" class="panel-group joined">
                    {foreach from=$TLANIA_PANELS key=panelname item=paneldata name=tlaniapanel}
                    <div class="panel">
                        <div class="panel-heading">
                            <h3 class="panel-title">
                                <a data-toggle="collapse" data-parent="#tlania-panels" href="#tlania-panel-{$panelname}">
                                    {if $paneldata.iconclass}<i class="{$paneldata.iconclass}" aria-hidden="true"></i>
                                    {elseif $paneldata.icon}<img alt="" src="{$paneldata.icon}" width="16" height="16" />
                                    {else}<i class="fa fa-file-o" aria-hidden="true"></i>{/if}
                                    <span>{$paneldata.title|escape:html}</span>
                                </a>
                            </h3>
                        </div>
                        <div id="tlania-panel-{$panelname}" class="panel-collapse collapse{if $smarty.foreach.tlaniapanel.first} in{/if}">
                            <div class="panel-body">{$paneldata.content}</div>
                        </div>
                    </div>
                    {/foreach}
                </div>
            </div>
        </aside>
{/if}
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/bootstrap.js"></script>
        <script>/* se conserva $.fn.button de jQuery UI; Bootstrap sigue accesible mediante data-toggle */ $.fn.button.noConflict();</script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/jquery.validate.min.js"></script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/tlania-shell.js"></script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/loadingoverlay.js"></script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/iframe-show-loader.js"></script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/tlania-charts.js"></script>
        <script src="{$WEBPATH}themes/{$THEMENAME}/js/tlania-theme.js"></script>
    </div>
</body>
</html>
