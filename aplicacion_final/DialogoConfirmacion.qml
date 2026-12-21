// Diálogo modal de confirmación para acciones sobre equipos críticos
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Dialog {
    id: dlg
    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(460, parent ? parent.width - 32 : 460)
    closePolicy: Popup.CloseOnEscape

    property string mensaje: "¿Confirmas esta operación?"
    property string textoConfirmar: "Confirmar"
    property bool esPeligroso: false
    signal confirmado()

    Overlay.modal: Rectangle {
        color: Qt.rgba(0.07, 0.18, 0.13, 0.55)
    }

    background: Rectangle {
        color: Estilo.superficie
        radius: Estilo.radioGrande
        border.color: dlg.esPeligroso ? Estilo.p1Color : Estilo.primario
        border.width: 2
    }

    header: Rectangle {
        implicitHeight: 50
        color: dlg.esPeligroso ? Estilo.p1Fondo : Estilo.primarioSuaveBg
        radius: Estilo.radioGrande

        // Relleno inferior para alinear el borde recto de la cabecera
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 12
            color: parent.color
        }

        Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            text: dlg.title
            font.pixelSize: Estilo.fuenteSubtitulo
            font.bold: true
            color: dlg.esPeligroso ? Estilo.p1Color : Estilo.primarioOscuro
        }
    }

    contentItem: ColumnLayout {
        spacing: 16
        Text {
            text: dlg.mensaje
            font.pixelSize: Estilo.fuenteBase
            color: Estilo.texto
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            Layout.topMargin: 8
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Item { Layout.fillWidth: true }

            BotonAccion {
                text: "Cancelar"
                variante: "secundario"
                onClicked: dlg.reject()
            }
            BotonAccion {
                text: dlg.textoConfirmar
                variante: dlg.esPeligroso ? "peligro" : "primario"
                onClicked: {
                    dlg.accept()
                    dlg.confirmado()
                }
            }
        }
    }
}
