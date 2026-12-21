// ViewSectores.qml — Contenedor 3 del Diagrama de Contenidos (RF-02 / RF-11 / S8 StateGroup).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewSec

    property var secActual: sectorModel.obtener(appCtrl.sectorSeleccionado)

    Connections {
        target: sectorModel
        function onDataChanged() {
            viewSec.secActual = sectorModel.obtener(appCtrl.sectorSeleccionado)
        }
        function onModelReset() {
            viewSec.secActual = sectorModel.obtener(appCtrl.sectorSeleccionado)
        }
    }
    Connections {
        target: appCtrl
        function onSeleccionCambiada() {
            viewSec.secActual = sectorModel.obtener(appCtrl.sectorSeleccionado)
        }
    }

    // Validación en doble capa (S8: client-side + Q_INVOKABLE C++)
    function validarFormCosecha() {
        var err = appCtrl.validarCosecha(inputKg.text, inputDestrio.text, inputFecha.text)
        if (inputKg.text.trim() === "" && inputDestrio.text.trim() === "") {
            errCosecha.text = ""
            estadoCosecha.state = "vacio"
        } else if (err === "") {
            errCosecha.text = ""
            estadoCosecha.state = "valido"
        } else {
            errCosecha.text = "▲ " + err
            estadoCosecha.state = "editando"
        }
    }

    // Gestión declarativa del estado del formulario (patrón StateGroup S8)
    StateGroup {
        id: estadoCosecha
        state: "vacio"
        states: [
            State {
                name: "vacio"
                PropertyChanges { target: btnGuardarCos; enabled: false }
                PropertyChanges { target: msgOkCos; visible: false }
            },
            State {
                name: "editando"
                PropertyChanges { target: btnGuardarCos; enabled: false }
                PropertyChanges { target: msgOkCos; visible: false }
            },
            State {
                name: "valido"
                PropertyChanges { target: btnGuardarCos; enabled: true }
                PropertyChanges { target: msgOkCos; visible: false }
            },
            State {
                name: "guardado"
                PropertyChanges { target: btnGuardarCos; enabled: false }
                PropertyChanges { target: msgOkCos; visible: true }
            }
        ]
        transitions: [
            Transition {
                from: "*"; to: "guardado"
                SequentialAnimation {
                    PauseAnimation { duration: 2200 }
                    ScriptAction { script: estadoCosecha.state = "vacio" }
                }
            }
        ]
    }

    ScrollView {
        id: scrollSec
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            id: colPrincipal
            width: scrollSec.availableWidth - 24
            height: Math.max(implicitHeight, scrollSec.availableHeight - (appCtrl.esModoTactil ? 12 : 20))
            x: 12
            y: appCtrl.esModoTactil ? 6 : 10
            spacing: appCtrl.esModoTactil ? 8 : 12

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Detalle de Sectores, Fertirrigación y Registro de Cosecha"
                    font.pixelSize: Estilo.fuenteTitulo
                    font.bold: true
                    color: Estilo.primarioOscuro
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                BotonAccion {
                    variante: "secundario"
                    implicitWidth: 180
                    implicitHeight: appCtrl.esModoTactil ? 38 : Estilo.alturaBoton
                    text: "← Volver a Supervisión"
                    onClicked: appCtrl.vistaActiva = 0
                }
            }

            // Mapa visual de cultivos por invernadero y sector (RF-02)
            MapaSectores {
                Layout.fillWidth: true
                Layout.minimumHeight: appCtrl.esModoTactil ? 136 : 152
                implicitHeight: appCtrl.esModoTactil ? 136 : 168
                sectorSeleccionado: appCtrl.sectorSeleccionado
                onSectorElegido: function(idx) {
                    appCtrl.sectorSeleccionado = idx
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // --- Tarjeta Izquierda: Sustrato, fertirrigación y válvula ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: appCtrl.esModoTactil ? 292 : 340
                    color: Estilo.superficie
                    radius: Estilo.radioMedio
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: appCtrl.esModoTactil ? 10 : 16
                        spacing: appCtrl.esModoTactil ? 8 : 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: (secActual.nombre || "Sector") + " — " + (secActual.cultivo || "")
                                font.pixelSize: Estilo.fuenteSubtitulo
                                font.bold: true
                                color: Estilo.primarioOscuro
                            }
                            Text {
                                text: "Invernadero: " + (secActual.invId || "") + "  ·  Sustrato: " + (secActual.sustrato || "")
                                font.pixelSize: Estilo.fuenteSmall
                                color: Estilo.textoSecundario
                            }
                        }

                        GridLayout {
                            columns: 2
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            rowSpacing: appCtrl.esModoTactil ? 6 : 10
                            columnSpacing: 10

                            Rectangle {
                                id: tileMatrico
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: appCtrl.esModoTactil ? 56 : 72
                                radius: Estilo.radioPequeno
                                color: (secActual.pMatrico < -30) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.pMatrico < -30) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 4
                                    Text { text: "Potencial Mátrico"; font.pixelSize: Estilo.fuenteMicro + 2; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.pMatrico !== undefined ? secActual.pMatrico.toFixed(1) : "0") + " kPa"
                                        font.pixelSize: Math.max(Estilo.fuenteKPI + 4, Math.round(tileMatrico.height * 0.30))
                                        font.bold: true
                                        color: (secActual.pMatrico < -30) ? Estilo.p2Color : Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                id: tileCE
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: appCtrl.esModoTactil ? 56 : 72
                                radius: Estilo.radioPequeno
                                color: (secActual.ce > 3.0 || secActual.ce < 1.5) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.ce > 3.0 || secActual.ce < 1.5) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 4
                                    Text { text: "Conductividad (CE)"; font.pixelSize: Estilo.fuenteMicro + 2; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.ce !== undefined ? secActual.ce.toFixed(2) : "0") + " dS/m"
                                        font.pixelSize: Math.max(Estilo.fuenteKPI + 4, Math.round(tileCE.height * 0.30))
                                        font.bold: true
                                        color: Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                id: tilePH
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: appCtrl.esModoTactil ? 56 : 72
                                radius: Estilo.radioPequeno
                                color: (secActual.ph > 6.5 || secActual.ph < 5.4) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.ph > 6.5 || secActual.ph < 5.4) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 4
                                    Text { text: "pH Solución"; font.pixelSize: Estilo.fuenteMicro + 2; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: secActual.ph !== undefined ? secActual.ph.toFixed(1) : "0"
                                        font.pixelSize: Math.max(Estilo.fuenteKPI + 4, Math.round(tilePH.height * 0.30))
                                        font.bold: true
                                        color: Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                id: tileAcum
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: appCtrl.esModoTactil ? 56 : 72
                                radius: Estilo.radioPequeno
                                color: Estilo.superficieSuave
                                border.color: Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 4
                                    Text { text: "Acumulado Campaña"; font.pixelSize: Estilo.fuenteMicro + 2; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.produccionAcum !== undefined ? secActual.produccionAcum.toFixed(2) : "0") + " kg/m²"
                                        font.pixelSize: Math.max(Estilo.fuenteKPI + 4, Math.round(tileAcum.height * 0.30))
                                        font.bold: true
                                        color: Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                        }

                        BotonAccion {
                            Layout.fillWidth: true
                            implicitHeight: appCtrl.esModoTactil ? 42 : Math.max(Estilo.alturaBoton, 46)
                            variante: secActual.valvula ? "secundario" : "primario"
                            enabled: !secActual.valvulaPend
                            text: secActual.valvulaPend
                                  ? "◌ Enviando orden a electroválvula..."
                                  : (secActual.valvula
                                     ? "● Electroválvula ABIERTA (Pulsar para cerrar)"
                                     : "○ Electroválvula CERRADA (Pulsar para abrir)")
                            onClicked: appCtrl.toggleValvulaSector(appCtrl.sectorSeleccionado)
                        }

                        BotonAccion {
                            Layout.fillWidth: true
                            implicitHeight: appCtrl.esModoTactil ? 42 : Math.max(Estilo.alturaBoton, 46)
                            variante: "sutil"
                            text: "Ver histórico de producción y riego →"
                            onClicked: appCtrl.vistaActiva = 3
                        }
                    }
                }

                // --- Tarjeta Derecha: Formulario de cosecha (RF-11, doble validación + StateGroup) ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: appCtrl.esModoTactil ? 292 : 340
                    color: Estilo.superficie
                    radius: Estilo.radioMedio
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: appCtrl.esModoTactil ? 10 : 16
                        spacing: appCtrl.esModoTactil ? 8 : 14

                        Text {
                            text: "Registrar Nueva Cosecha (SQLite)"
                            font.pixelSize: Estilo.fuenteSubtitulo
                            font.bold: true
                            color: Estilo.primarioOscuro
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 5
                                Text { text: "Rendimiento (kg/m²) *"; font.pixelSize: Estilo.fuenteSmall; font.bold: true; color: Estilo.textoSecundario }
                                TextField {
                                    id: inputKg
                                    Layout.fillWidth: true
                                    implicitHeight: Math.max(Estilo.alturaBoton, 46)
                                    placeholderText: "Ej: 4.2"
                                    font.pixelSize: Estilo.fuenteBase
                                    validator: DoubleValidator { bottom: 0.1; top: 100.0; decimals: 2 }
                                    onTextChanged: validarFormCosecha()
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 5
                                Text { text: "Destrío (%)"; font.pixelSize: Estilo.fuenteSmall; font.bold: true; color: Estilo.textoSecundario }
                                TextField {
                                    id: inputDestrio
                                    Layout.fillWidth: true
                                    implicitHeight: Math.max(Estilo.alturaBoton, 46)
                                    placeholderText: "0 – 100 (ej: 3)"
                                    font.pixelSize: Estilo.fuenteBase
                                    validator: DoubleValidator { bottom: 0.0; top: 100.0; decimals: 1 }
                                    onTextChanged: validarFormCosecha()
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 5
                                Text { text: "Calidad comercial"; font.pixelSize: Estilo.fuenteSmall; font.bold: true; color: Estilo.textoSecundario }
                                ComboBox {
                                    id: inputCalidad
                                    Layout.fillWidth: true
                                    implicitHeight: Math.max(Estilo.alturaBoton, 46)
                                    model: ["Calidad Extra", "Primera", "Segunda"]
                                    font.pixelSize: Estilo.fuenteBase
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 5
                                Text { text: "Fecha (AAAA-MM-DD) *"; font.pixelSize: Estilo.fuenteSmall; font.bold: true; color: Estilo.textoSecundario }
                                TextField {
                                    id: inputFecha
                                    Layout.fillWidth: true
                                    implicitHeight: Math.max(Estilo.alturaBoton, 46)
                                    text: "2026-12-21"
                                    font.pixelSize: Estilo.fuenteBase
                                    onTextChanged: validarFormCosecha()
                                }
                            }
                        }

                        Text {
                            id: errCosecha
                            visible: text !== ""
                            color: Estilo.p1Color
                            font.pixelSize: Estilo.fuenteMicro
                            font.bold: true
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Text {
                            id: msgOkCos
                            visible: false
                            text: "✓ Cosecha registrada correctamente en SQLite."
                            color: Estilo.okColor
                            font.pixelSize: Estilo.fuenteMicro
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        Item { Layout.fillHeight: true }

                        BotonAccion {
                            id: btnGuardarCos
                            Layout.fillWidth: true
                            implicitHeight: appCtrl.esModoTactil ? 42 : Math.max(Estilo.alturaBoton, 48)
                            text: "Guardar Registro de Producción"
                            onClicked: {
                                if (appCtrl.registrarCosecha(appCtrl.sectorSeleccionado, inputKg.text,
                                                             inputCalidad.currentText, inputDestrio.text, inputFecha.text)) {
                                    inputKg.text = ""
                                    inputDestrio.text = ""
                                    estadoCosecha.state = "guardado"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}