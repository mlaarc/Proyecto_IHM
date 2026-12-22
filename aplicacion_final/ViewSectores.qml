// ViewSectores.qml — Contenedor 3 del Diagrama de Contenidos (RF-02 / RF-11 / S8 StateGroup).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewSec

    property var secActual: sectorModel.obtener(appCtrl.sectorSeleccionado)
    property date fechaCalendario: new Date(2026, 11, 21)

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

    function formatearFechaISO(d) {
        const y = d.getFullYear()
        const m = String(d.getMonth() + 1).padStart(2, "0")
        const day = String(d.getDate()).padStart(2, "0")
        return y + "-" + m + "-" + day
    }

    function parsearFechaISO(texto) {
        const partes = texto.trim().split("-")
        if (partes.length === 3) {
            const y = parseInt(partes[0], 10)
            const m = parseInt(partes[1], 10) - 1
            const d = parseInt(partes[2], 10)
            const dt = new Date(y, m, d)
            if (!isNaN(dt.getTime()))
                return dt
        }
        return new Date()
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
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: parent.width - 24
            x: 12
            y: appCtrl.esModoTactil ? 6 : 10
            spacing: appCtrl.esModoTactil ? 6 : 10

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
                implicitHeight: appCtrl.esModoTactil ? 136 : 152
                sectorSeleccionado: appCtrl.sectorSeleccionado
                onSectorElegido: function(idx) {
                    appCtrl.sectorSeleccionado = idx
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // --- Tarjeta Izquierda: Sustrato, fertirrigación y válvula ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: appCtrl.esModoTactil ? 292 : 318
                    color: Estilo.superficie
                    radius: Estilo.radioMedio
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: appCtrl.esModoTactil ? 10 : 14
                        spacing: appCtrl.esModoTactil ? 6 : 10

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

                        GridLayout {
                            columns: 2
                            Layout.fillWidth: true
                            rowSpacing: appCtrl.esModoTactil ? 6 : 8
                            columnSpacing: 8

                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: appCtrl.esModoTactil ? 56 : 66; radius: Estilo.radioPequeno
                                color: (secActual.pMatrico < -30) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.pMatrico < -30) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Text { text: "Potencial Mátrico"; font.pixelSize: Estilo.fuenteMicro; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.pMatrico !== undefined ? secActual.pMatrico.toFixed(1) : "0") + " kPa"
                                        font.pixelSize: Estilo.fuenteKPI + 6; font.bold: true
                                        color: (secActual.pMatrico < -30) ? Estilo.p2Color : Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: appCtrl.esModoTactil ? 56 : 66; radius: Estilo.radioPequeno
                                color: (secActual.ce > 3.0 || secActual.ce < 1.5) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.ce > 3.0 || secActual.ce < 1.5) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Text { text: "Conductividad (CE)"; font.pixelSize: Estilo.fuenteMicro; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.ce !== undefined ? secActual.ce.toFixed(2) : "0") + " dS/m"
                                        font.pixelSize: Estilo.fuenteKPI + 6; font.bold: true
                                        color: Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: appCtrl.esModoTactil ? 56 : 66; radius: Estilo.radioPequeno
                                color: (secActual.ph > 6.5 || secActual.ph < 5.4) ? Estilo.p2Fondo : Estilo.superficieSuave
                                border.color: (secActual.ph > 6.5 || secActual.ph < 5.4) ? Estilo.p2Color : Estilo.borde
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Text { text: "pH Solución"; font.pixelSize: Estilo.fuenteMicro; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: secActual.ph !== undefined ? secActual.ph.toFixed(1) : "0"
                                        font.pixelSize: Estilo.fuenteKPI + 6; font.bold: true
                                        color: Estilo.texto
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: appCtrl.esModoTactil ? 56 : 66; radius: Estilo.radioPequeno
                                color: Estilo.okFondo
                                border.color: Estilo.okColor
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Text { text: "Acumulado Campaña"; font.pixelSize: Estilo.fuenteMicro; color: Estilo.textoSecundario; anchors.horizontalCenter: parent.horizontalCenter }
                                    Text {
                                        text: (secActual.produccionAcum !== undefined ? secActual.produccionAcum.toFixed(2) : "0") + " kg/m²"
                                        font.pixelSize: Estilo.fuenteKPI + 6; font.bold: true
                                        color: Estilo.okColor
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                        }

                        BotonAccion {
                            Layout.fillWidth: true
                            implicitHeight: appCtrl.esModoTactil ? 40 : Estilo.alturaBoton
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
                            implicitHeight: appCtrl.esModoTactil ? 40 : Estilo.alturaBoton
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
                    implicitHeight: appCtrl.esModoTactil ? 292 : 318
                    color: Estilo.superficie
                    radius: Estilo.radioMedio
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: appCtrl.esModoTactil ? 10 : 14
                        spacing: appCtrl.esModoTactil ? 6 : 8

                        Text {
                            text: "Registrar Nueva Cosecha (SQLite)"
                            font.pixelSize: Estilo.fuenteSubtitulo
                            font.bold: true
                            color: Estilo.primarioOscuro
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text { text: "Rendimiento (kg/m²) *"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                                TextField {
                                    id: inputKg
                                    Layout.fillWidth: true
                                    implicitHeight: Estilo.alturaBoton
                                    placeholderText: "Ej: 4.2"
                                    font.pixelSize: Estilo.fuenteBase
                                    validator: DoubleValidator { bottom: 0.1; top: 100.0; decimals: 2 }
                                    onTextChanged: validarFormCosecha()
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text { text: "Destrío (%)"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                                TextField {
                                    id: inputDestrio
                                    Layout.fillWidth: true
                                    implicitHeight: Estilo.alturaBoton
                                    placeholderText: "0 – 100 (ej: 3)"
                                    font.pixelSize: Estilo.fuenteBase
                                    validator: DoubleValidator { bottom: 0.0; top: 100.0; decimals: 1 }
                                    onTextChanged: validarFormCosecha()
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text { text: "Calidad comercial"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                                ComboBox {
                                    id: inputCalidad
                                    Layout.fillWidth: true
                                    implicitHeight: Estilo.alturaBoton
                                    model: ["Calidad Extra", "Primera", "Segunda"]
                                    font.pixelSize: Estilo.fuenteBase
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 3
                                Text { text: "Fecha (AAAA-MM-DD) *"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    TextField {
                                        id: inputFecha
                                        Layout.fillWidth: true
                                        implicitHeight: Estilo.alturaBoton
                                        text: "2026-12-21"
                                        font.pixelSize: Estilo.fuenteBase
                                        onTextChanged: validarFormCosecha()
                                    }

                                    BotonAccion {
                                        variante: "secundario"
                                        implicitWidth: 46
                                        implicitHeight: Estilo.alturaBoton
                                        text: "📅"
                                        onClicked: {
                                            viewSec.fechaCalendario = parsearFechaISO(inputFecha.text)
                                            popupCalendario.open()
                                        }
                                    }
                                }

                                Popup {
                                    id: popupCalendario
                                    x: parent.width - width
                                    y: parent.height + 4
                                    width: 280
                                    padding: 10
                                    modal: false
                                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

                                    background: Rectangle {
                                        color: Estilo.superficie
                                        radius: Estilo.radioMedio
                                        border.color: Estilo.bordeFuerte
                                        border.width: 1
                                    }

                                    ColumnLayout {
                                        width: parent.width
                                        spacing: 8

                                        RowLayout {
                                            Layout.fillWidth: true
                                            BotonAccion {
                                                variante: "sutil"
                                                implicitWidth: 36
                                                implicitHeight: 32
                                                text: "◀"
                                                onClicked: {
                                                    viewSec.fechaCalendario = new Date(
                                                        viewSec.fechaCalendario.getFullYear(),
                                                        viewSec.fechaCalendario.getMonth() - 1,
                                                        1
                                                    )
                                                }
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignHCenter
                                                font.pixelSize: Estilo.fuenteSmall
                                                font.bold: true
                                                color: Estilo.texto
                                                text: (viewSec.fechaCalendario.getMonth() + 1) + "/" + viewSec.fechaCalendario.getFullYear()
                                            }
                                            BotonAccion {
                                                variante: "sutil"
                                                implicitWidth: 36
                                                implicitHeight: 32
                                                text: "▶"
                                                onClicked: {
                                                    viewSec.fechaCalendario = new Date(
                                                        viewSec.fechaCalendario.getFullYear(),
                                                        viewSec.fechaCalendario.getMonth() + 1,
                                                        1
                                                    )
                                                }
                                            }
                                        }

                                        GridLayout {
                                            id: gridDiasMes
                                            columns: 7
                                            Layout.fillWidth: true
                                            rowSpacing: 4
                                            columnSpacing: 4

                                            property int primerDiaSemana: {
                                                var d = new Date(viewSec.fechaCalendario.getFullYear(), viewSec.fechaCalendario.getMonth(), 1).getDay()
                                                return (d + 6) % 7 // Lunes = 0
                                            }
                                            property int diasEnMes: new Date(
                                                viewSec.fechaCalendario.getFullYear(),
                                                viewSec.fechaCalendario.getMonth() + 1,
                                                0
                                            ).getDate()

                                            Repeater {
                                                model: ["L", "M", "X", "J", "V", "S", "D"]
                                                delegate: Text {
                                                    text: modelData
                                                    font.pixelSize: Estilo.fuenteMicro
                                                    font.bold: true
                                                    color: Estilo.textoSecundario
                                                    horizontalAlignment: Text.AlignHCenter
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            Repeater {
                                                model: gridDiasMes.primerDiaSemana + gridDiasMes.diasEnMes
                                                delegate: Item {
                                                    required property int index
                                                    readonly property bool esDiaValido: index >= gridDiasMes.primerDiaSemana
                                                    readonly property int diaNumero: index - gridDiasMes.primerDiaSemana + 1
                                                    readonly property date fechaCelda: new Date(
                                                        viewSec.fechaCalendario.getFullYear(),
                                                        viewSec.fechaCalendario.getMonth(),
                                                        diaNumero
                                                    )
                                                    readonly property bool seleccionada: esDiaValido &&
                                                                                       fechaCelda.getFullYear() === viewSec.fechaCalendario.getFullYear() &&
                                                                                       fechaCelda.getMonth() === viewSec.fechaCalendario.getMonth() &&
                                                                                       fechaCelda.getDate() === viewSec.fechaCalendario.getDate()

                                                    Layout.fillWidth: true
                                                    implicitHeight: 28

                                                    Rectangle {
                                                        visible: esDiaValido
                                                        anchors.fill: parent
                                                        radius: 6
                                                        color: seleccionada ? Estilo.primario : Estilo.superficieSuave
                                                        border.color: seleccionada ? Estilo.primarioOscuro : Estilo.borde
                                                        border.width: 1

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: diaNumero
                                                            font.pixelSize: Estilo.fuenteMicro
                                                            font.bold: seleccionada
                                                            color: seleccionada ? "#FFFFFF" : Estilo.texto
                                                        }

                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: {
                                                                viewSec.fechaCalendario = fechaCelda
                                                                inputFecha.text = formatearFechaISO(fechaCelda)
                                                                popupCalendario.close()
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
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
                            implicitHeight: appCtrl.esModoTactil ? 42 : Estilo.alturaBoton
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
