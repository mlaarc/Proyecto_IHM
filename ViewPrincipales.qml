import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: vistasPrin

    // --- Componente reutilizable con la paleta ecológica ---
    component BotonEco: Button {
        id: control
        background: Rectangle {
            implicitWidth: 90
            implicitHeight: 34
            radius: 6
            color: !control.enabled ? "#D8E2DC"
                 : (control.down || control.highlighted) ? "#1B4332"
                 : "#2D6A4F"
            border.color: control.highlighted ? "#95D5B2" : "transparent"
            border.width: control.highlighted ? 1.5 : 0
        }
        contentItem: Text {
            text: control.text
            font: control.font
            color: control.enabled ? "white" : "#52796F"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    // =========================================================
    // VISTA 0: PANEL DE SUPERVISIÓN GENERAL (UC-01)
    // =========================================================
    ColumnLayout {
        visible: root.vistaActiva === 0
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Panel de Supervisión General (3 Invernaderos)"
                font.pixelSize: 18
                font.bold: true
                color: "#1B4332"
                Layout.fillWidth: true
            }
            BotonEco {
                text: "Simular Helada INV-03 (UC-02)"
                font.bold: true
                onClicked: root.simularHeladaUC02()
            }
            BotonEco {
                text: root.alertaVientoLluvia ? "Desactivar Temporal" : "Simular Viento/Lluvia (AL-04)"
                font.bold: true
                onClicked: root.simularVientoCritico()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Repeater {
                model: root.invernaderos
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "white"
                    radius: 8
                    border.color: modelData.temp < 4.0 ? "#C0392B" : "#D8E2DC"
                    border.width: modelData.temp < 4.0 ? 3 : 1

                    property real dpvActual: root.calcularDPV(modelData.temp, modelData.hum)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                spacing: 2
                                Text { text: modelData.nombre; font.bold: true; font.pixelSize: 15; color: "#1B4332" }
                                Text { text: "Cultivo: " + modelData.cultivo; font.pixelSize: 12; color: "#52796F" }
                            }
                            Item { Layout.fillWidth: true }
                            BotonEco {
                                text: "Sectores →"
                                font.bold: true
                                onClicked: {
                                    root.invernaderoSeleccionado = index
                                    root.vistaActiva = 1
                                }
                            }
                        }

                        GridLayout {
                            columns: 2
                            Layout.fillWidth: true
                            rowSpacing: 6
                            columnSpacing: 8

                            Rectangle {
                                Layout.fillWidth: true; height: 48; radius: 6
                                color: modelData.temp < 4.0 ? "#FADBD8" : "#EBF5FB"
                                Column {
                                    anchors.centerIn: parent
                                    Text { text: "Temperatura"; font.pixelSize: 11; color: "#566573" }
                                    Text { text: modelData.temp + " °C"; font.bold: true; font.pixelSize: 15; color: modelData.temp < 4.0 ? "#C0392B" : "#1B2631" }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; height: 48; radius: 6; color: "#E8F8F5"
                                Column {
                                    anchors.centerIn: parent
                                    Text { text: "Humedad Rel."; font.pixelSize: 11; color: "#566573" }
                                    Text { text: modelData.hum + " %"; font.bold: true; font.pixelSize: 15; color: "#1B2631" }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; height: 48; radius: 6
                                color: (dpvActual > 1.5 || dpvActual < 0.4) ? "#FDEBD0" : "#EAFAF1"
                                Column {
                                    anchors.centerIn: parent
                                    Text { text: "DPV (Calculado)"; font.pixelSize: 11; color: "#566573" }
                                    Text { text: dpvActual + " kPa"; font.bold: true; font.pixelSize: 15; color: (dpvActual > 1.5 || dpvActual < 0.4) ? "#D35400" : "#1E8449" }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true; height: 48; radius: 6; color: "#FEF9E7"
                                Column {
                                    anchors.centerIn: parent
                                    Text { text: "Radiación Solar"; font.pixelSize: 11; color: "#566573" }
                                    Text { text: modelData.rad + " W/m²"; font.bold: true; font.pixelSize: 15; color: "#1B2631" }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "Control Actuadores:"; font.bold: true; font.pixelSize: 13 }
                            Item { Layout.fillWidth: true }
                            BotonEco {
                                text: modelData.modoManual ? "MODO MANUAL" : "MODO AUTOMÁTICO"
                                highlighted: modelData.modoManual
                                font.bold: true
                                onClicked: root.toggleModoManual(index)
                            }
                        }

                        GridLayout {
                            columns: 2
                            Layout.fillWidth: true
                            rowSpacing: 6
                            columnSpacing: 6

                            BotonEco {
                                Layout.fillWidth: true
                                enabled: modelData.modoManual && !root.alertaVientoLluvia
                                text: root.alertaVientoLluvia ? "Cenitales: BLOQ. VIENTO" : ("Cenitales: " + (modelData.cenitales ? "ABIERTAS" : "CERRADAS"))
                                onClicked: root.toggleActuador(index, "cenitales")
                            }
                            BotonEco {
                                Layout.fillWidth: true
                                enabled: modelData.modoManual
                                highlighted: modelData.averiaCalefaccion
                                text: modelData.averiaCalefaccion ? "Calefacción: AVERÍA" : ("Calefacción: " + (modelData.calefaccion ? "ON" : "OFF"))
                                onClicked: root.toggleActuador(index, "calefaccion")
                            }
                            BotonEco {
                                Layout.fillWidth: true
                                enabled: modelData.modoManual
                                text: "Bomba Riego: " + (modelData.bomba ? "ON" : "OFF")
                                onClicked: root.toggleActuador(index, "bomba")
                            }
                            BotonEco {
                                Layout.fillWidth: true
                                enabled: modelData.modoManual
                                text: "Sombreo: " + (modelData.sombreo ? "EXTENDIDA" : "RECOGIDA")
                                onClicked: root.toggleActuador(index, "sombreo")
                            }
                            BotonEco {
                                Layout.columnSpan: 2
                                Layout.fillWidth: true
                                enabled: modelData.modoManual
                                text: "Nebulización (Fog): " + (modelData.nebulizacion ? "ACTIVA" : "APAGADA")
                                onClicked: root.toggleActuador(index, "nebulizacion")
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================
    // VISTA 1: DETALLE DE SECTORES Y COSECHA (UC-01, UC-03)
    // =========================================================
    ColumnLayout {
        visible: root.vistaActiva === 1
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Detalle de Sectores, Fertirrigación y Cosecha"; font.pixelSize: 18; font.bold: true; color: "#1B4332"; Layout.fillWidth: true }
            BotonEco { text: "← Volver a Supervisión"; font.bold: true; onClicked: root.vistaActiva = 0 }
        }

        RowLayout {
            spacing: 8
            Text { text: "Seleccionar Sector:"; font.bold: true }
            Repeater {
                model: root.sectores
                BotonEco {
                    text: modelData.nombre + " (" + modelData.cultivo + ")"
                    highlighted: root.sectorSeleccionado === index
                    onClicked: root.sectorSeleccionado = index
                }
            }
        }

        property var secActual: root.sectores[root.sectorSeleccionado]

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                radius: 8
                border.color: "#D8E2DC"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12
                    Text { text: "Parámetros de Sustrato y Fertirrigación"; font.bold: true; font.pixelSize: 15; color: "#1B4332" }
                    Text { text: "Cultivo: " + secActual.cultivo + "  |  Tipo de sustrato: " + secActual.sustrato; color: "#52796F" }
                    Text { text: "Potencial Mátrico: " + secActual.pMatrico + " kPa"; font.pixelSize: 15; font.bold: true }
                    Text { text: "Conductividad Eléctrica (CE): " + secActual.ce + " dS/m"; font.pixelSize: 15; font.bold: true }
                    Text { text: "pH Solución Nutritiva: " + secActual.ph; font.pixelSize: 15; font.bold: true }
                    Text { text: "Producción Acumulada Campaña: " + secActual.produccionAcum + " kg/m²"; font.pixelSize: 15; color: "#2D6A4F"; font.bold: true }

                    BotonEco {
                        Layout.fillWidth: true
                        text: secActual.valvula ? "Electroválvula Riego: ABIERTA (Pulsar para cerrar)" : "Electroválvula Riego: CERRADA (Pulsar para abrir)"
                        highlighted: secActual.valvula
                        font.bold: true
                        onClicked: {
                            let copia = root.sectores.slice()
                            copia[root.sectorSeleccionado].valvula = !copia[root.sectorSeleccionado].valvula
                            root.sectores = copia
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                radius: 8
                border.color: "#D8E2DC"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10
                    Text { text: "Registrar Nueva Cosecha en Sector"; font.bold: true; font.pixelSize: 15; color: "#1B4332" }

                    TextField { id: inputKg; placeholderText: "Producción (kg/m²) ej: 4.5"; Layout.fillWidth: true }
                    ComboBox { id: inputCalidad; model: ["Calidad Extra", "Primera", "Segunda"]; Layout.fillWidth: true }
                    TextField { id: inputDestrio; placeholderText: "Porcentaje de destrío (%) ej: 3"; Layout.fillWidth: true }

                    BotonEco {
                        text: "Guardar Registro de Producción"
                        highlighted: true
                        font.bold: true
                        Layout.fillWidth: true
                        onClicked: {
                            if (inputKg.text !== "") {
                                root.registrarCosecha(root.sectorSeleccionado, inputKg.text, inputCalidad.currentText, inputDestrio.text || "0")
                                inputKg.text = ""
                                inputDestrio.text = ""
                            }
                        }
                    }
                    BotonEco {
                        text: "Ver Histórico de Producción y Riego →"
                        Layout.fillWidth: true
                        onClicked: root.vistaActiva = 3
                    }
                    Item { Layout.fillHeight: true }
                }
            }
        }
    }
}