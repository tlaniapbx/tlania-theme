<!DOCTYPE html>
{* Tema tlania (México Claro): inicio de sesión. *}
<html lang="{if empty($LANG) || $LANG == 'es'}es-MX{else}{$LANG|replace:'_':'-'|escape}{/if}" data-tl-mode="dark">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="theme-color" content="#0A0C0B" />
    <meta name="description" content="TLANIA PBX, central telefónica IP" />
    <title>Iniciar sesión · TLANIA PBX</title>
    <link rel="icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/favicon.svg" type="image/svg+xml">
    <link rel="icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/favicon.ico" sizes="any">
    <link rel="apple-touch-icon" href="{$WEBPATH}themes/{$THEMENAME}/images/tlania/apple-touch-icon.png">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-fonts.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-tokens.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-login.css">
    <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-dark.css">
    {$HEADER_LIBS_JQUERY}
</head>
<body class="tl-login">

<main class="tl-login__stage">
    <section class="tl-login__hero" aria-hidden="true">
        <img class="tl-login__friso" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/grecas/friso-quetzalcoatl-simetrico.webp" alt="" />
        <img class="tl-login__tania" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/tania/bienvenida.webp" alt="" fetchpriority="high" />
        <img class="tl-login__divider" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/grecas/divisor-piramide.webp" alt="" />
        <p class="tl-login__tagline">Conexiones con identidad</p>
        <p class="tl-login__sub">Central telefónica IP basada en Issabel 5</p>
    </section>

    <section class="tl-login__panel">
        <div class="tl-login__card">
            <div class="tl-login__band" aria-hidden="true"></div>
            <img class="tl-login__logo" src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/logo/logo-horizontal.svg" width="240" height="64" alt="TLANIA PBX" />
            <h1 class="tl-login__title">Iniciar sesión</h1>
            <p class="tl-login__lead">Ingrese para administrar su central telefónica</p>

{if !empty($LOGIN_INCORRECT)}
            <div class="tl-login__alert" role="alert">
                <img src="{$WEBPATH}themes/{$THEMENAME}/images/tlania/tania/avatares/preocupada.webp" width="36" height="36" alt="" />
                <span>{$LOGIN_INCORRECT}</span>
            </div>
{/if}

            <form method="post" class="tl-login__form">
                <label class="tl-login__label" for="input_user">{$USERNAME}</label>
                <input type="text" class="tl-login__input" name="input_user" id="input_user" autocomplete="username" autocapitalize="none" spellcheck="false" autofocus required />

                <label class="tl-login__label" for="input_pass">{$PASSWORD}</label>
                <div class="tl-login__pass">
                    <input type="password" class="tl-login__input" name="input_pass" id="input_pass" autocomplete="current-password" required />
                    <button type="button" class="tl-login__reveal" aria-label="Mostrar contraseña" aria-pressed="false">
                        <svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="1.8"/></svg>
                    </button>
                </div>

                <button type="submit" class="tl-login__submit" name="submit_login">{$SUBMIT}</button>
            </form>
        </div>
        <p class="tl-login__foot">TLANIA PBX · {if empty($LANG) || $LANG == 'es'}basado en <a href="http://www.issabel.org" target="_blank" rel="noopener">Issabel</a>{else}based on <a href="http://www.issabel.org" target="_blank" rel="noopener">Issabel</a>{/if} {$TLANIA_LICENSED} <a href="http://www.opensource.org/licenses/gpl-license.php" target="_blank" rel="noopener">GPL</a> · 2006–{$currentyear}</p>
    </section>
</main>
<div class="tl-login__cenefa" aria-hidden="true"></div>

<script>{literal}
(function () {
  var btn = document.querySelector('.tl-login__reveal'), input = document.getElementById('input_pass');
  if (!btn || !input) { return; }
  btn.addEventListener('click', function () {
    var show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    btn.setAttribute('aria-pressed', show ? 'true' : 'false');
    btn.setAttribute('aria-label', show ? 'Ocultar contraseña' : 'Mostrar contraseña');
  });
})();
{/literal}</script>
</body>
</html>
