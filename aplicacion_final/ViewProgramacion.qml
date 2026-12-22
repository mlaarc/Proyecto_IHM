// ViewProgramacion.qml — Contenedor 5 del Diagrama de Contenidos (RF-05 / RF-06 / RF-10).
// Incluye Reglas Automáticas (CRUD completo) y Consignas Día/Noche por cultivo agrupadas según Gestalt.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewProg

    property int pestanaActiva: 0   // 0: Reglas Automáticas, 1: Consignas Día/Noche
    property string cultivoActivo: "Tomate"
    property int editandoFila: -1

    readonly property color colorCampoFondo: Estilo.oscuro ? "#162032" : "#FFFFFF"
    readonly property color colorCampoTexto: Estilo.oscuro ? "#F1F5F9" : "#1A2421"
    readonly property color colorCampoPlaceholder: Estilo.oscuro ? "#94A3B8" : "#6E8278"
    readonly property color colorCampoBorde: Estilo.oscuro ? "#475569" : "#CFDAD3"

    function cargarConsigna(cultivo) {
        viewProg.cultivoActivo = cultivo
        var c = appCtrl.obtenerConsigna(cultivo)
        if (!c || c.cultivo === undefined)
            return
        tfTDiaMin.text = c.tempDiaMin.toString()
        tfTDiaMax.text = c.tempDiaMax.toString()
        tfTNocheMin.text = c.tempNocheMin.toString()
        tfTNocheMax.text = c.tempNocheMax.toString()
        tfDpvMin.text = c.dpvMin.toString()
        tfDpvMax.text = c.dpvMax.toString()
        tfCapCampo.text = c.capCampo.toString()
        tfPtoMarchitez.text = c.ptoMarchitez.toString()
        tfCeMin.text = c.ceMin.toString()
        tfCeMax.text = c.ceMax.toString()
        tfPhMin.text = c.phMin.toString()
        tfPhMax.text = c.phMax.toString()
    }

    function seleccionarIndiceCombo(combo, valor) {
        if (!combo || !combo.model) return
        for (var i = 0; i < combo.model.length; i++) {
            if (combo.model[i] === valor) {
                combo.currentIndex = i
                return
            }
        }
        combo.currentIndex = 0
    }

    function abrirNuevaRegla() {
        viewProg.editandoFila = -1
        dlgRegla.title = "Nueva Regla Automática"
        tfNombreRegla.text = ""
        cbInvRegla.currentIndex = 0
        cbVarRegla.currentIndex = 0
        cbOpRegla.currentIndex = 0
        tfUmbralRegla.text = ""
        tfAccionRegla.text = ""
        tfFranjaIni.text = "08:00"
        tfFranjaFin.text = "20:00"
        chkSinViento.checked = false
        chkActivaRegla.checked = true
        dlgRegla.open()
    }

    function abrirEditarRegla(fila, item) {
        if (fila < 0 || !item) return
        viewProg.editandoFila = fila
        dlgRegla.title = "Editar Regla Automática (" + (item.codigo || ("R-" + (fila + 1))) + ")"
        tfNombreRegla.text = item.nombre || ""
        viewProg.seleccionarIndiceCombo(cbInvRegla, item.invernadero || "Global")
        viewProg.seleccionarIndiceCombo(cbVarRegla, item.variable || "Tª Interior")
        viewProg.seleccionarIndiceCombo(cbOpRegla, item.operador || ">")
        tfUmbralRegla.text = item.umbral !== undefined ? item.umbral.toString() : ""
        tfAccionRegla.text = item.accion || ""
        tfFranjaIni.text = item.franjaInicio || "08:00"
        tfFranjaFin.text = item.franjaFin || "20:00"
        chkSinViento.checked = Boolean(item.soloSinViento)
        chkActivaRegla.checked = item.activa !== undefined ? Boolean(item.activa) : true
        dlgRegla.open()
    }

    component CampoTextoOscuro: TextField {
        Layout.fillWidth: true
        implicitHeight: 38
        font.pixelSize: Estilo.fuenteBase
        color: viewProg.colorCampoTexto
        placeholderTextColor: viewProg.colorCampoPlaceholder
        selectedTextColor: "#FFFFFF"
        selectionColor: Estilo.primario
        verticalAlignment: TextInput.AlignVCenter
        leftPadding: 10
        rightPadding: 10

        background: Rectangle {
            radius: Estilo.radioPequeno
            color: viewProg.colorCampoFondo
            border.color: parent.activeFocus ? Estilo.primarioHover : viewProg.colorCampoBorde
            border.width: parent.activeFocus ? 1.5 : 1
        }
    }

    component ComboOscuro: ComboBox {
        Layout.fillWidth: true
        implicitHeight: 38
        font.pixelSize: Estilo.fuenteBase

        contentItem: Text {
            text: parent.displayText
            font: parent.font
            color: viewProg.colorCampoTexto
            verticalAlignment: Text.AlignVCenter
            leftPadding: 10
            rightPadding: 28
            elide: Text.ElideRight
        }

        background: Rectangle {
            radius: Estilo.radioPequeno
            color: viewProg.colorCampoFondo
            border.color: parent.popup.visible ? Estilo.primarioHover : viewProg.colorCampoBorde
            border.width: 1
        }

        popup: Popup {
            y: parent.height + 2
            width: parent.width
            implicitHeight: Math.min(contentItem.implicitHeight + 6, 220)
            padding: 3

            background: Rectangle {
                radius: Estilo.radioPequeno
                color: Estilo.superficie
                border.color: Estilo.bordeFuerte
                border.width: 1
            }

            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: parent.parent.delegateModel
                currentIndex: parent.parent.highlightedIndex
                ScrollIndicator.vertical: ScrollIndicator {}
            }
        }

        delegate: ItemDelegate {
            width: parent ? parent.width : 120
            height: 36
            highlighted: ListView.isCurrentItem

            background: Rectangle {
                color: highlighted ? Estilo.primarioSuaveBg : Estilo.superficie
            }

            contentItem: Text {
                text: modelData
                font: parent.font
                color: highlighted ? Estilo.primarioOscuro : Estilo.texto
                verticalAlignment: Text.AlignVCenter
                leftPadding: 10
                elide: Text.ElideRight
            }
        }
    }

    Component.onCompleted: cargarConsigna("Tomate")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        // --- Cabecera y selector de pestaña ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: "Programación de Reglas Automáticas y Consignas por Cultivo"
                font.pixelSize: Estilo.fuenteTitulo
                font.bold: true
                color: simulador.esHorarioNocturno ? "#F1F5F9" : Estilo.primarioOscuro
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Rectangle {
                radius: Estilo.radioPequeno
                color: Estilo.superficieSuave
                border.color: Estilo.borde
                border.width: 1
                implicitHeight: 42
                implicitWidth: 340

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 2
                    spacing: 2

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Estilo.radioPequeno - 1
                        color: viewProg.pestanaActiva === 0 ? Estilo.primarioOscuro : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "Reglas Automáticas"
                            font.pixelSize: Estilo.fuenteSmall
                            font.bold: true
                            color: viewProg.pestanaActiva === 0 ? (Estilo.oscuro ? "#062814" : "white") : Estilo.texto
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: viewProg.pestanaActiva = 0
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Estilo.radioPequeno - 1
                        color: viewProg.pestanaActiva === 1 ? Estilo.primarioOscuro : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "Consignas Día/Noche"
                            font.pixelSize: Estilo.fuenteSmall
                            font.bold: true
                            color: viewProg.pestanaActiva === 1 ? (Estilo.oscuro ? "#062814" : "white") : Estilo.texto
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: viewProg.pestanaActiva = 1
                        }
                    }
                }
            }
        }

        // ============================================================
        // PESTAÑA 0: REGLAS AUTOMÁTICAS
        // ============================================================
        Rectangle {
            visible: viewProg.pestanaActiva === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Estilo.radioMedio
            color: Estilo.superficie
            border.color: Estilo.borde
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Reglas Automáticas Activas"
                        font.pixelSize: Estilo.fuenteSubtitulo
                        font.bold: true
                        color: Estilo.texto
                        Layout.fillWidth: true
                    }
                    BotonAccion {
                        variante: "primario"
                        implicitHeight: 38
                        implicitWidth: 160
                        text: "+ Nueva Regla"
                        enabled: controlAcceso.esTecnico
                        onClicked: viewProg.abrirNuevaRegla()
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: reglaModel

                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 58
                        radius: Estilo.radioPequeno
                        color: Estilo.superficieSuave
                        border.color: Estilo.borde
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Text {
                                text: model.codigo + " · " + model.nombre
                                font.bold: true
                                font.pixelSize: Estilo.fuenteSmall
                                color: Estilo.texto
                                Layout.preferredWidth: 260
                                elide: Text.ElideRight
                            }
                            Text {
                                text: model.invernadero + " | " + model.variable + " " + model.operador + " " + model.umbral + " " + model.unidad
                                font.pixelSize: Estilo.fuenteSmall
                                color: Estilo.textoSecundario
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                            Text {
                                text: model.franjaInicio + " – " + model.franjaFin
                                font.pixelSize: Estilo.fuenteMicro
                                color: Estilo.textoSecundario
                            }
                            Switch {
                                checked: model.activa
                                enabled: controlAcceso.esTecnico
                                onToggled: appCtrl.toggleReglaActiva(index, checked)
                            }
                            BotonAccion {
                                variante: "secundario"
                                implicitHeight: 34
                                implicitWidth: 82
                                text: "Editar"
                                enabled: controlAcceso.esTecnico
                                onClicked: viewProg.abrirEditarRegla(index, {
                                    codigo: model.codigo,
                                    nombre: model.nombre,
                                    invernadero: model.invernadero,
                                    variable: model.variable,
                                    operador: model.operador,
                                    umbral: model.umbral,
                                    accion: model.accion,
                                    franjaInicio: model.franjaInicio,
                                    franjaFin: model.franjaFin,
                                    soloSinViento: model.soloSinViento,
                                    activa: model.activa
                                })
                            }
                            BotonAccion {
                                variante: "peligro"
                                implicitHeight: 34
                                implicitWidth: 88
                                text: "Eliminar"
                                enabled: controlAcceso.esTecnico
                                onClicked: appCtrl.eliminarRegla(index)
                            }
                        }
                    }
                }
            }
        }

        // ============================================================
        // PESTAÑA 1: CONSIGNAS DÍA/NOCHE (REORGANIZADO SEGÚN GESTALT)
        // ============================================================
        ColumnLayout {
            visible: viewProg.pestanaActiva === 1
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 54
                radius: Estilo.radioMedio
                color: Estilo.superficieSuave
                border.color: Estilo.borde
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 24

                    Text {
                        text: "Cultivo seleccionado:"
                        font.pixelSize: Estilo.fuenteBase
                        font.bold: true
                        color: Estilo.texto
                    }

                    RadioButton {
                        id: rbTomate
                        text: "Tomate"
                        checked: viewProg.cultivoActivo === "Tomate"
                        contentItem: Text {
                            text: rbTomate.text
                            color: Estilo.texto
                            font.pixelSize: Estilo.fuenteBase
                            leftPadding: rbTomate.indicator.width + rbTomate.spacing
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: viewProg.cargarConsigna("Tomate")
                    }
                    RadioButton {
                        id: rbPimiento
                        text: "Pimiento"
                        checked: viewProg.cultivoActivo === "Pimiento"
                        contentItem: Text {
                            text: rbPimiento.text
                            color: Estilo.texto
                            font.pixelSize: Estilo.fuenteBase
                            leftPadding: rbPimiento.indicator.width + rbPimiento.spacing
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: viewProg.cargarConsigna("Pimiento")
                    }
                    RadioButton {
                        id: rbPepino
                        text: "Pepino"
                        checked: viewProg.cultivoActivo === "Pepino"
                        contentItem: Text {
                            text: rbPepino.text
                            color: Estilo.texto
                            font.pixelSize: Estilo.fuenteBase
                            leftPadding: rbPepino.indicator.width + rbPepino.spacing
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: viewProg.cargarConsigna("Pepino")
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Estilo.radioMedio
                    color: Estilo.superficie
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Text {
                            text: "Temperatura"
                            font.pixelSize: Estilo.fuenteSubtitulo
                            font.bold: true
                            color: simulador.esHorarioNocturno ? "#F1F5F9" : Estilo.primarioOscuro
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: Estilo.borde }

                        Text { text: "Horario Diurno"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "Tª Día Mín (°C)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "Tª Día Máx (°C)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfTDiaMin; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfTDiaMax; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Text { text: "Horario Nocturno"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario; Layout.topMargin: 8 }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "Tª Noche Mín (°C)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "Tª Noche Máx (°C)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfTNocheMin; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfTNocheMax; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Estilo.radioMedio
                    color: Estilo.superficie
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Text {
                            text: "DPV y Sustrato"
                            font.pixelSize: Estilo.fuenteSubtitulo
                            font.bold: true
                            color: simulador.esHorarioNocturno ? "#F1F5F9" : Estilo.primarioOscuro
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: Estilo.borde }

                        Text { text: "Déficit de Presión de Vapor"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "DPV Mín (kPa)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "DPV Máx (kPa)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfDpvMin; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfDpvMax; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Text { text: "Humedad de Sustrato"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario; Layout.topMargin: 8 }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "Cap. Campo (kPa)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "Pto. Marchitez (kPa)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfCapCampo; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfPtoMarchitez; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Estilo.radioMedio
                    color: Estilo.superficie
                    border.color: Estilo.borde
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Text {
                            text: "Fertirrigación"
                            font.pixelSize: Estilo.fuenteSubtitulo
                            font.bold: true
                            color: simulador.esHorarioNocturno ? "#F1F5F9" : Estilo.primarioOscuro
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: Estilo.borde }

                        Text { text: "Conductividad Eléctrica"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "CE Mín (dS/m)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "CE Máx (dS/m)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfCeMin; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfCeMax; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Text { text: "Acidez de la Solución"; font.pixelSize: Estilo.fuenteMicro; font.bold: true; color: Estilo.textoSecundario; Layout.topMargin: 8 }
                        GridLayout {
                            columns: 2; Layout.fillWidth: true; columnSpacing: 12; rowSpacing: 4
                            Text { text: "pH Mín"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            Text { text: "pH Máx"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                            CampoTextoOscuro { id: tfPhMin; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                            CampoTextoOscuro { id: tfPhMax; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Item { Layout.fillWidth: true }

                BotonAccion {
                    variante: "secundario"
                    implicitHeight: 42
                    implicitWidth: 165
                    text: "Descartar Cambios"
                    onClicked: viewProg.cargarConsigna(viewProg.cultivoActivo)
                }

                BotonAccion {
                    variante: "primario"
                    implicitHeight: 42
                    implicitWidth: 230
                    text: "Guardar Consignas (" + viewProg.cultivoActivo + ")"
                    enabled: controlAcceso.esTecnico
                    onClicked: {
                        appCtrl.guardarConsigna(
                            viewProg.cultivoActivo,
                            parseFloat(tfTDiaMin.text), parseFloat(tfTDiaMax.text),
                            parseFloat(tfTNocheMin.text), parseFloat(tfTNocheMax.text),
                            parseFloat(tfDpvMin.text), parseFloat(tfDpvMax.text),
                            parseFloat(tfCapCampo.text), parseFloat(tfPtoMarchitez.text),
                            parseFloat(tfCeMin.text), parseFloat(tfCeMax.text),
                            parseFloat(tfPhMin.text), parseFloat(tfPhMax.text)
                        )
                    }
                }
            }
        }
    }

    // --- Diálogo para crear o editar regla automática ---
    Dialog {
        id: dlgRegla
        modal: true
        anchors.centerIn: Overlay.overlay
        width: 480
        title: "Nueva Regla Automática"
        standardButtons: Dialog.Save | Dialog.Cancel

        header: Rectangle {
            implicitHeight: 46
            color: Estilo.superficieSuave
            radius: Estilo.radioMedio

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 10
                color: parent.color
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                text: dlgRegla.title
                font.pixelSize: Estilo.fuenteSubtitulo
                font.bold: true
                color: Estilo.texto
                elide: Text.ElideRight
            }
        }

        background: Rectangle {
            color: Estilo.superficie
            radius: Estilo.radioMedio
            border.color: Estilo.bordeFuerte
            border.width: 1
        }

        contentItem: ColumnLayout {
            spacing: 10

            Text { text: "Nombre de la regla"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
            CampoTextoOscuro { id: tfNombreRegla; placeholderText: "Ej. Ventilación por calor" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "Invernadero"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    ComboOscuro {
                        id: cbInvRegla
                        model: ["Global", "INV-01", "INV-02", "INV-03"]
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "Variable"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    ComboOscuro {
                        id: cbVarRegla
                        model: ["Tª Interior", "DPV", "Potencial Mátrico", "Radiación"]
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                ColumnLayout {
                    Layout.preferredWidth: 110
                    Text { text: "Condición"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    ComboOscuro {
                        id: cbOpRegla
                        model: [">", "<", ">=", "<="]
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "Umbral"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    CampoTextoOscuro { id: tfUmbralRegla; placeholderText: "Ej. 28" }
                }
            }

            Text { text: "Acción asociada"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
            CampoTextoOscuro { id: tfAccionRegla; placeholderText: "Ej. Abrir cenitales" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "Inicio (HH:mm)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    CampoTextoOscuro { id: tfFranjaIni; text: "08:00" }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    Text { text: "Fin (HH:mm)"; font.pixelSize: Estilo.fuenteSmall; color: Estilo.texto }
                    CampoTextoOscuro { id: tfFranjaFin; text: "20:00" }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 16
                CheckBox {
                    id: chkSinViento
                    text: "Solo si no hay viento"
                    contentItem: Text {
                        text: chkSinViento.text
                        color: Estilo.texto
                        font.pixelSize: Estilo.fuenteSmall
                        leftPadding: chkSinViento.indicator.width + chkSinViento.spacing
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                CheckBox {
                    id: chkActivaRegla
                    text: "Activa"
                    checked: true
                    contentItem: Text {
                        text: chkActivaRegla.text
                        color: Estilo.texto
                        font.pixelSize: Estilo.fuenteSmall
                        leftPadding: chkActivaRegla.indicator.width + chkActivaRegla.spacing
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        onAccepted: {
            appCtrl.guardarRegla(
                viewProg.editandoFila,
                tfNombreRegla.text,
                cbInvRegla.currentText,
                cbVarRegla.currentText,
                cbOpRegla.currentText,
                tfUmbralRegla.text,
                tfAccionRegla.text,
                tfFranjaIni.text,
                tfFranjaFin.text,
                chkSinViento.checked,
                chkActivaRegla.checked
            )
        }
    }
}
