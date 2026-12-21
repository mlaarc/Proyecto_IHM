// Diálogo de rearme seguro para la bomba de riego tras fallo AL-02
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Dialog {
    id: dlg
    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(500, parent ? parent.width - 32 : 500)
    title: "▲ Rearme de Seguridad — Bomba de Riego (AL-02)"
    closePolicy: Popup.CloseOnEscape

    property int invIndex: 0
    signal rearmeConfirmado(int invIdx, bool depositoOk, bool filtrosOk)

    // Reinicia las casillas cada vez que se abre el diálogo
    onOpened: {
        cbDeposito.checked = false
        cbFiltros.checked = false
    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(0.07, 0.18, 0.13, 0.6)
    }

    background: Rectangle {
        color: Estilo.superficie
        radius: Estilo.radioGrande
        border.color: Estilo.p1Color
        border.width: 2.5
    }

    header: Rectangle {
        implicitHeight: 50
        color: Estilo.p1Fondo
        radius: Estilo.radioGrande
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: 12; color: parent.color
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 16; anchors.rightMargin: 16
            text: dlg.title
            font.pixelSize: Estilo.fuenteSubtitulo
            font.bold: true
            color: Estilo.p1Color
            elide: Text.ElideRight
        }
    }

    contentItem: ColumnLayout {
        spacing: 12
        Text {
            text: "La bomba en INV-0" + (dlg.invIndex + 1) + " está bloqueada por seguridad para evitar que se queme en seco. Confirma las dos comprobaciones físicas antes de rearmar:"
            wrapMode: Text.WordWrap
            font.pixelSize: Estilo.fuenteBase
            color: Estilo.texto
            Layout.fillWidth: true
            Layout.topMargin: 6
        }

        CheckBox {
            id: cbDeposito
            text: "He comprobado el nivel de agua del depósito/balsa."
            font.pixelSize: Estilo.fuenteBase
            Layout.fillWidth: true
            indicator: Rectangle {
                implicitWidth: 22
                implicitHeight: 22
                x: cbDeposito.leftPadding
                y: parent.height / 2 - height / 2
                radius: 4
                color: cbDeposito.checked ? Estilo.primario : "#FFFFFF"
                border.color: cbDeposito.checked ? Estilo.primarioOscuro : "#495057"
                border.width: 2
                Text {
                    anchors.centerIn: parent
                    text: "✓"
                    color: "#FFFFFF"
                    font.pixelSize: 14
                    font.bold: true
                    visible: cbDeposito.checked
                }
            }
            contentItem: Text {
                text: cbDeposito.text
                font: cbDeposito.font
                color: Estilo.texto
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WordWrap
                leftPadding: cbDeposito.indicator.width + cbDeposito.spacing
            }
        }
        CheckBox {
            id: cbFiltros
            text: "He revisado los filtros y la línea de aspiración."
            font.pixelSize: Estilo.fuenteBase
            Layout.fillWidth: true
            indicator: Rectangle {
                implicitWidth: 22
                implicitHeight: 22
                x: cbFiltros.leftPadding
                y: parent.height / 2 - height / 2
                radius: 4
                color: cbFiltros.checked ? Estilo.primario : "#FFFFFF"
                border.color: cbFiltros.checked ? Estilo.primarioOscuro : "#495057"
                border.width: 2
                Text {
                    anchors.centerIn: parent
                    text: "✓"
                    color: "#FFFFFF"
                    font.pixelSize: 14
                    font.bold: true
                    visible: cbFiltros.checked
                }
            }
            contentItem: Text {
                text: cbFiltros.text
                font: cbFiltros.font
                color: Estilo.texto
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WordWrap
                leftPadding: cbFiltros.indicator.width + cbFiltros.spacing
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 6
            spacing: 10
            Item { Layout.fillWidth: true }

            BotonAccion {
                text: "Cancelar"
                variante: "secundario"
                onClicked: dlg.reject()
            }
            // Solo permite rearmar si ambas comprobaciones están marcadas
            BotonAccion {
                text: "Confirmar Rearme"
                variante: "peligro"
                implicitWidth: 170
                enabled: cbDeposito.checked && cbFiltros.checked
                onClicked: {
                    dlg.rearmeConfirmado(dlg.invIndex, cbDeposito.checked, cbFiltros.checked)
                    dlg.accept()
                }
            }
        }
    }
}