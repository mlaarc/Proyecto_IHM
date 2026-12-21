import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: barra
    height: hayCritica ? 104 : 64
    color: "#1B4332"

    // Estilo común para los botones de la barra superior
    component BotonNav: Button {
        id: control
        background: Rectangle {
            implicitWidth: 112
            implicitHeight: 36
            radius: 6
            color: (control.down || control.highlighted) ? "#40916C" : "#2D6A4F"
            border.color: control.highlighted ? "#D8F3DC" : "transparent"
            border.width: control.highlighted ? 1.5 : 0
        }
        contentItem: Text {
            text: control.text
            font: control.font
            color: "white"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    // Comprueba si hay alguna alarma P1 activa para mostrar el banner superior
    property bool hayCritica: {
        for (let i = 0; i < root.alarmas.length; i++) {
            if (root.alarmas[i].gravedad === "P1") return true
        }
        return false
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            spacing: 8

            // Pestañas de navegación principal
            Repeater {
                model: [
                    "1. Supervisión",
                    "2. Sectores",
                    "3. Alarmas (" + root.alarmas.length + ")",
                    "4. Históricos",
                    "5. Programación"
                ]
                BotonNav {
                    text: modelData
                    highlighted: root.vistaActiva === index
                    font.pixelSize: 13
                    font.bold: true
                    onClicked: root.vistaActiva = index
                }
            }

            Item { Layout.fillWidth: true }

            // Indicador de clima exterior
            Rectangle {
                color: "#122E22"
                border.color: "#40916C"
                border.width: 1
                radius: 6
                Layout.preferredHeight: 36
                Layout.preferredWidth: 175
                RowLayout {
                    anchors.centerIn: parent
                    spacing: 10
                    Text { text: "Ext: " + root.tempExterior + "°C"; color: "#95D5B2"; font.bold: true; font.pixelSize: 12 }
                    Text { text: "|"; color: "#40916C"; font.pixelSize: 12 }
                    Text { text: "HR: " + root.humExterior + "%"; color: "#74C69D"; font.bold: true; font.pixelSize: 12 }
                }
            }

            // Cambio entre resolución de caseta táctil y oficina
            BotonNav {
                text: root.esModoTactil ? "Caseta 1024x600" : "Oficina 1920x1080"
                font.pixelSize: 12
                font.bold: true
                Layout.preferredWidth: 138
                onClicked: root.esModoTactil = !root.esModoTactil
            }
        }

        // Banner rojo visible cuando existe una alarma crítica P1
        Rectangle {
            visible: hayCritica
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            color: "#C0392B"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                Text {
                    text: "⚠ ALARMA CRÍTICA (P1): Helada detectada en Invernadero 3 (< 4°C) - Fallo automático de calefacción"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 13
                    Layout.fillWidth: true
                }
                Button {
                    id: btnIrAlarmas
                    text: "Ir a Centro de Alarmas →"
                    font.bold: true
                    font.pixelSize: 12
                    onClicked: root.vistaActiva = 2

                    background: Rectangle {
                        implicitWidth: 165
                        implicitHeight: 30
                        radius: 6
                        color: btnIrAlarmas.down ? "#78281F" : "#922B21"
                        border.color: "white"
                        border.width: 1
                    }
                    contentItem: Text {
                        text: btnIrAlarmas.text
                        font: btnIrAlarmas.font
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
