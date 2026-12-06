// Detecta si cambia el origen del marco para mostrar el indicador de carga
// y lo oculta cuando el marco termina de cargar (onload)
function iframeURLChange(iframe, callback) {
    var unloadHandler = function () {
        // Se necesita un temporizador porque la URL cambia inmediatamente después de que
        // se despacha el evento `unload`.
        setTimeout(function () {
            callback(iframe.contentWindow.location.href);
        }, 0);
    };

    function attachUnload() {
        // Se quita unloadHandler por si ya estaba asociado.
        // De lo contrario, el cambio se despacharía dos veces.
        iframe.contentWindow.removeEventListener("unload", unloadHandler);
        iframe.contentWindow.addEventListener("unload", unloadHandler);
    }

    iframe.addEventListener("load", attachUnload);
    attachUnload();
}

// La imagen del indicador de carga se resuelve respecto a este script (portable: cualquier host, IP o ruta de instalación).
// Tema tlania: Tania «pensando» (mapa de la mascota: carga → pensando).
var TANIA_SPINNER = (function () {
    var s = document.currentScript;
    return new URL('../images/tlania/tania/avatares/pensando.webp', s.src).href;
})();

if($('#myframe').length>0) {

    iframeURLChange(document.getElementById("myframe"), function (newURL) {
        $('#neo-contentbox').LoadingOverlay('show', {
            image: TANIA_SPINNER,
            imageAnimation: false,
            imageColor: false,
            size: 96,
            background: 'rgba(246, 248, 247, .82)',
        });
    });

    $('#myframe').get(0).onload = function() {
      calcHeight();
      $('#neo-contentbox').LoadingOverlay('hide');
    };

}
