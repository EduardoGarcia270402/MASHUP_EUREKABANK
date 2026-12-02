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
        var visor = document.getElementById("visor");
        if (!window.isSecureContext) {
            boton.hidden = true;
            mostrarEstado("El navegador solo permite la cámara en una conexión segura (HTTPS) o en localhost. Escribe el código a mano o abre la página por HTTPS.");
            return;
        }
        if (typeof Html5Qrcode === "undefined") {
            boton.hidden = true;
            mostrarEstado("No se pudo cargar el lector de códigos. Escribe el código a mano.");
            return;
        }

        var lector = null;
        boton.addEventListener("click", function () {
            boton.disabled = true;
            boton.setAttribute("aria-busy", "true");
            mostrarEstado("Abriendo la cámara…");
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
                boton.removeAttribute("aria-busy");
                boton.hidden = true;
                if (visor) visor.classList.add("activo");
                mostrarEstado("Apunta la cámara al código QR del comercio.");
                var aviso = document.getElementById("estado-camara");
                if (aviso) { aviso.tabIndex = -1; aviso.focus(); }
            }).catch(function () {
                boton.disabled = false;
                boton.removeAttribute("aria-busy");
                if (visor) visor.classList.remove("activo");
                mostrarEstado("No se pudo abrir la cámara. Revisa el permiso del navegador o escribe el código a mano.");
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
                boton.setAttribute("aria-busy", "true");
            }
        });
    }

    document.addEventListener("DOMContentLoaded", function () {
        iniciarLector();
        protegerEnvioUnico();
    });
})();
