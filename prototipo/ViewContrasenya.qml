import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: loginOverlay
    anchors.fill: parent

    // Señal limpia hacia Main.qml cuando el login es correcto
    signal loginCorrecto()

    // Credenciales solicitadas (pre-rellenadas para agilizar pruebas; puedes borrarlas si quieres)
    property string usuarioValido: "marc"
    property string passwordValida: "contraseña"

    // Fondo oscuro que bloquea toda interacción con lo de detrás
    Rectangle {
        anchors.fill: parent
        color: "#B31B4332"

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            // Absorbe todos los clics y eventos de ratón hacia atrás
        }
    }

    // Tarjeta central más grande y proporcionada
    Rectangle {
        id: tarjetaLogin
        width: 460
        height: 330
        anchors.centerIn: parent
        color: "#ffffff"
        radius: 14
        border.color: "#2D6A4F"
        border.width: 3

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            // Cabecera tipo píldora en verde #2D6A4F
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 240
                height: 40
                color: "#2D6A4F"
                radius: 20

                Text {
                    anchors.centerIn: parent
                    color: "#D8F3DC"
                    text: "Inicio de Sesión"
                    font.pixelSize: 16
                    font.bold: true
                }
            }

            // Fila Usuario
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Usuario:"
                    font.pixelSize: 15
                    font.bold: true
                    color: "#1B4332"
                    Layout.preferredWidth: 105
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 38
                    color: "#ffffff"
                    radius: 19
                    border.color: "#2D6A4F"
                    border.width: 2

                    TextInput {
                        id: inputUsuario
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        text: "marc"
                        font.pixelSize: 15
                        color: "#1B2631"
                        selectByMouse: true
                        Keys.onReturnPressed: btnAceptar.clicked()
                    }
                }
            }

            // Fila Contraseña
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Contraseña:"
                    font.pixelSize: 15
                    font.bold: true
                    color: "#1B4332"
                    Layout.preferredWidth: 105
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 38
                    color: "#ffffff"
                    radius: 19
                    border.color: "#2D6A4F"
                    border.width: 2

                    TextInput {
                        id: inputPassword
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        text: "contraseña"
                        echoMode: TextInput.Password
                        font.pixelSize: 15
                        color: "#1B2631"
                        selectByMouse: true
                        Keys.onReturnPressed: btnAceptar.clicked()
                    }
                }
            }

            // Mensaje de error
            Text {
                id: textoError
                text: ""
                color: "#C0392B"
                font.pixelSize: 13
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
                visible: text !== ""
            }

            Item { Layout.fillHeight: true }

            // Botones Aceptar y Cancelar en verde #2D6A4F
            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 14

                Button {
                    id: btnCancelar
                    text: "Cancelar"
                    onClicked: Qt.quit()

                    background: Rectangle {
                        implicitWidth: 115
                        implicitHeight: 38
                        radius: 8
                        color: btnCancelar.down ? "#1B4332" : "#2D6A4F"
                    }
                    contentItem: Text {
                        text: btnCancelar.text
                        font.pixelSize: 14
                        font.bold: true
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: btnAceptar
                    text: "Aceptar"
                    onClicked: {
                        if (inputUsuario.text.trim() === loginOverlay.usuarioValido &&
                            inputPassword.text === loginOverlay.passwordValida) {
                            textoError.text = ""
                            loginOverlay.loginCorrecto()
                        } else {
                            textoError.text = "Usuario o contraseña incorrectos"
                        }
                    }

                    background: Rectangle {
                        implicitWidth: 115
                        implicitHeight: 38
                        radius: 8
                        color: btnAceptar.down ? "#1B4332" : "#2D6A4F"
                    }
                    contentItem: Text {
                        text: btnAceptar.text
                        font.pixelSize: 14
                        font.bold: true
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}