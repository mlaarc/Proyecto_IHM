// ViewLogin.qml — Autenticación de usuarios (lógica estrictamente en C++ ControlAcceso).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: loginRoot

    Rectangle {
        anchors.fill: parent
        color: Estilo.oscuro ? Qt.rgba(0.02, 0.04, 0.09, 0.88) : Qt.rgba(0.11, 0.26, 0.20, 0.90)
        MouseArea { anchors.fill: parent; hoverEnabled: true }
    }

    Rectangle {
        width: Math.min(480, parent.width - 32)
        height: 350
        anchors.centerIn: parent
        color: Estilo.superficie
        radius: Estilo.radioGrande
        border.color: Estilo.primario
        border.width: 2

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            // Cabecera con alto contraste en Modo Día y Modo Noche
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 280
                implicitHeight: 42
                radius: 21
                color: Estilo.oscuro ? Estilo.primario : Estilo.primarioOscuro
                Text {
                    anchors.centerIn: parent
                    text: "Inicio de Sesión"
                    color: Estilo.oscuro ? "#062814" : Estilo.primarioClaro
                    font.pixelSize: Estilo.fuenteSubtitulo
                    font.bold: true
                }
            }

            // Campo Usuario
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text {
                    text: "Usuario"
                    font.pixelSize: Estilo.fuenteSmall
                    font.bold: true
                    color: Estilo.texto
                }
                TextField {
                    id: inputUsuario
                    Layout.fillWidth: true
                    implicitHeight: Estilo.alturaBoton
                    font.pixelSize: Estilo.fuenteBase
                    placeholderText: "Introduce tu usuario"
                    onTextChanged: controlAcceso.limpiarError()
                    Keys.onReturnPressed: btnEntrar.clicked()
                }
            }

            // Campo Contraseña
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Text {
                    text: "Contraseña"
                    font.pixelSize: Estilo.fuenteSmall
                    font.bold: true
                    color: Estilo.texto
                }
                TextField {
                    id: inputPassword
                    Layout.fillWidth: true
                    implicitHeight: Estilo.alturaBoton
                    echoMode: TextInput.Password
                    font.pixelSize: Estilo.fuenteBase
                    placeholderText: "Introduce tu contraseña"
                    onTextChanged: controlAcceso.limpiarError()
                    Keys.onReturnPressed: btnEntrar.clicked()
                }
            }

            // Error semántico devuelto por C++
            Text {
                visible: controlAcceso.mensajeError !== ""
                text: "▲ " + controlAcceso.mensajeError
                color: Estilo.p1Color
                font.pixelSize: Estilo.fuenteSmall
                font.bold: true
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }

            Item { Layout.fillHeight: true }

            // Botones
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                BotonAccion {
                    text: "Salir"
                    variante: "secundario"
                    Layout.fillWidth: true
                    onClicked: Qt.quit()
                }
                BotonAccion {
                    id: btnEntrar
                    text: "Iniciar Sesión"
                    variante: "primario"
                    Layout.fillWidth: true
                    onClicked: controlAcceso.iniciarSesion(inputUsuario.text, inputPassword.text)
                }
            }
        }
    }
}