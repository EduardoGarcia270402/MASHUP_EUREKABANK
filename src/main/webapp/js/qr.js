// Pagos QR: lector de cámara (html5-qrcode) y protección contra doble envío.
// Todo texto que llega de la BD o del usuario se escribe con textContent.
(function () {
    "use strict";

    function mostrarEstado(texto) {
        var nodo = document.getElementById("estado-camara");
        if (nodo) {
            nodo.textContent = texto;
        }
    }

    function iniciarLector() {
        var boton = document.getElementById("iniciar-camara");
        var contenedor = document.getElementById("lector-qr");
        var campo = document.getElementById("contenidoQR");
        var formulario = document.getElementById("formulario-qr");
        if (!boton || !contenedor || !campo || !formulario) {
            return;
        }
        if (!window.isSecureContext) {
            boton.hidden = true;
            mostrarEstado("La cámara requiere HTTPS o localhost. Escriba el código a mano.");
            return;
        }
        if (typeof Html5Qrcode === "undefined") {
            boton.hidden = true;
            mostrarEstado("No se pudo cargar el lector. Escriba el código a mano.");
            return;
        }

        var lector = null;
        boton.addEventListener("click", function () {
            boton.disabled = true;
            lector = new Html5Qrcode("lector-qr");
            lector.start(
                { facingMode: "environment" },
                { fps: 10, qrbox: 250 },
                function (texto) {
                    campo.value = texto;
                    lector.stop()
                        .catch(function () { })
                        .then(function () { formulario.submit(); });
                },
                function () { }
            ).then(function () {
                mostrarEstado("Apunte la cámara al código QR del comercio.");
            }).catch(function () {
                boton.disabled = false;
                mostrarEstado("No se pudo abrir la cámara. Escriba el código a mano.");
            });
        });
    }

    function protegerEnvioUnico() {
        var formulario = document.getElementById("formulario-pago");
        if (!formulario) {
            return;
        }
        formulario.addEventListener("submit", function (evento) {
            if (formulario.dataset.enviado === "1") {
                evento.preventDefault();
                return;
            }
            formulario.dataset.enviado = "1";
            var boton = formulario.querySelector("button[type=submit]");
            if (boton) {
                boton.disabled = true;
            }
        });
    }

    document.addEventListener("DOMContentLoaded", function () {
        iniciarLector();
        protegerEnvioUnico();
    });
})();
