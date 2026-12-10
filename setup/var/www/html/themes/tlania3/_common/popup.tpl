{*
  Tlania PBX
  Open Source IP Telephony and Unified Communications
  https://github.com/tlaniapbx
  Based on Issabel 5

  Modifications Copyright (C) 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
  Modified for Tlania: first modification 2026-11-19, last modification 2026-11-19.

  SPDX-FileCopyrightText: Copyright (c) 2006 Palosanto Solutions S. A.
  SPDX-FileCopyrightText: Copyright (c) 1997-2003 Palosanto Solutions S. A.
  SPDX-FileCopyrightText: The Initial Developer of the Original Code is PaloSanto Solutions
  SPDX-FileCopyrightText: 2026 Evert Daniel Romero Garrido <tlaniapbx@gmail.com>
  SPDX-License-Identifier: GPL-2.0-only
*}
{*
  vim: set expandtab tabstop=4 softtabstop=4 shiftwidth=4:
  Codificación: UTF-8
  +----------------------------------------------------------------------+
  | Issabel version 0.5                                                  |
  | http://www.issabel.org                                               |
  +----------------------------------------------------------------------+
  | Copyright (c) 2006 Palosanto Solutions S. A.                         |
  | Copyright (c) 1997-2003 Palosanto Solutions S. A.                    |
  +----------------------------------------------------------------------+
  | The contents of this file are subject to the General Public License  |
  | (GPL) Version 2 (the "License"); you may not use this file except in |
  | compliance with the License. You may obtain a copy of the License at |
  | http://www.opensource.org/licenses/gpl-license.php                   |
  |                                                                      |
  | Software distributed under the License is distributed on an "AS IS"  |
  | basis, WITHOUT WARRANTY OF ANY KIND, either express or implied. See  |
  | the License for the specific language governing rights and           |
  | limitations under the License.                                       |
  +----------------------------------------------------------------------+
  | The Initial Developer of the Original Code is PaloSanto Solutions    |
  +----------------------------------------------------------------------+
  | Autores: Gladys Carrillo B.   <gcarrillo@palosanto.com>              |
  +----------------------------------------------------------------------+
  $Id: popup.tpl,v 1.1.1.1 2007/07/06 21:31:56 gcarrillo Exp $
*}
<html lang="{if empty($LANG) || $LANG == 'es'}es-MX{else}{$LANG|replace:'_':'-'|escape}{/if}" data-tl-mode="dark">
<head>
  <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
  <title>TLANIA</title>
  <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-fonts.css">
  <link rel="stylesheet" href="{$WEBPATH}libs/font-icons/font-awesome/css/font-awesome.min.css">
  <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-tokens.css">
  <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-components.css">
  <link rel="stylesheet" href="{$WEBPATH}themes/{$THEMENAME}/css/tlania-dark.css">
  <script src="{$WEBCOMMON}js/base.js"></script>
  <script src="{$WEBCOMMON}js/iframe.js"></script>
</head>
<body class="tl-popup">
{$CONTENT}
</body>
</html>
