import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Item {
    id: loginOverlay

    // Credenciales predeterminadas para iniciar sesión rápido durante el prototipo
    property string usuarioValido: "admin"
    property string passwordValida: "1234"

    // Fondo semitransparente que oscurece el fondo y bloquea los clics
    Rectangle {
        anchors.fill: parent
        color: "#991B4332"

        MouseArea {
            anchors.fill: parent
            // Impide que los clics lleguen a la interfaz de detrás
        }
    }

    // Tarjeta central de Inicio de Sesión
    Rectangle {
        id: tarjetaLogin
        width: 340
        height: 235
        anchors.centerIn: parent
        color: "#ffffff"
        radius: 12
        border.color: "#2d6a4f"
        border.width: 2

        // Píldora superior de título
        Rectangle {
            id: cabeceraLogin
            anchors.top: parent.top
            anchors.topMargin: 14
            anchors.horizontalCenter: parent.horizontalCenter
            width: 170
            height: 30
            color: "#2d6a4f"
            radius: 15

            Text {
                anchors.centerIn: parent
                color: "#d8f3dc"
                text: "Inicio de Sesión"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // Campos de Usuario y Contraseña
        ColumnLayout {
            anchors.top: cabeceraLogin.bottom
            anchors.topMargin: 18
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 12

            // Fila Usuario
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Usuario:"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#1B4332"
                    Layout.preferredWidth: 85
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 30
                    color: "#ffffff"
                    radius: 15
                    border.color: "#2d6a4f"
                    border.width: 2

                    TextInput {
                        id: inputUsuario
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        text: "admin"
                        font.pixelSize: 13
                        color: "#1B2631"
                        selectByMouse: true
                        Keys.onReturnPressed: btnAceptar.clicked()
                    }
                }
            }

            // Fila Contraseña
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Contraseña:"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#1B4332"
                    Layout.preferredWidth: 85
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 30
                    color: "#ffffff"
                    radius: 15
                    border.color: "#2d6a4f"
                    border.width: 2

                    TextInput {
                        id: inputPassword
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        text: "1234"
                        echoMode: TextInput.Password
                        font.pixelSize: 13
                        color: "#1B2631"
                        selectByMouse: true
                        Keys.onReturnPressed: btnAceptar.clicked()
                    }
                }
            }

            // Aviso si se introducen datos erróneos
            Text {
                id: textoError
                text: ""
                color: "#C0392B"
                font.pixelSize: 11
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
                visible: text !== ""
            }
        }

        // Botones inferiores
        RowLayout {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 16
            spacing: 10

            Button {
                id: btnCancelar
                text: "Cancelar"
                onClicked: Qt.quit()

                background: Rectangle {
                    implicitWidth: 82
                    implicitHeight: 28
                    radius: 6
                    color: btnCancelar.down ? "#E5E7E9" : "#F4F6F7"
                    border.color: "#2d6a4f"
                    border.width: 1.5
                }
                contentItem: Text {
                    text: btnCancelar.text
                    font.pixelSize: 12
                    font.bold: true
                    color: "#2d6a4f"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                id: btnAceptar
                text: "Aceptar"
                onClicked: {
                    if (inputUsuario.text === loginOverlay.usuarioValido && inputPassword.text === loginOverlay.passwordValida) {
                        textoError.text = ""
                        root.sesionIniciada = true
                    } else {
                        textoError.text = "Usuario o contraseña incorrectos"
                    }
                }

                background: Rectangle {
                    implicitWidth: 82
                    implicitHeight: 28
                    radius: 6
                    color: btnAceptar.down ? "#1B4332" : "#2d6a4f"
                }
                contentItem: Text {
                    text: btnAceptar.text
                    font.pixelSize: 12
                    font.bold: true
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}