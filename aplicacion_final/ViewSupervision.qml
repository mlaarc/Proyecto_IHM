// Vista de supervisión general de los tres invernaderos
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewSup

    property int pendInvIdx: 0
    property string pendActuador: ""
    property bool mostrarSimulador: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Cabecera y acceso al panel de simulación de fallos
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "Panel de Supervisión General (3 Invernaderos)"
                font.pixelSize: Estilo.fuenteTitulo
                font.bold: true
                color: simulador.esHorarioNocturno ? "#F1F5F9" : Estilo.primarioOscuro
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            // Conmutador manual de modo día y noche
            Rectangle {
                radius: 6
                color: simulador.esHorarioNocturno ? "#1E293B" : Estilo.infoFondo
                border.color: simulador.esHorarioNocturno ? "#64748B" : Estilo.infoColor
                border.width: 1
                implicitHeight: 38
                implicitWidth: txtHorario.implicitWidth + 18

                Text {
                    id: txtHorario
                    anchors.centerIn: parent
                    text: simulador.esHorarioNocturno ? "☾ Modo Noche" : "☀ Modo Día"
                    color: simulador.esHorarioNocturno ? "#F8FAFC" : Estilo.infoColor
                    font.pixelSize: Estilo.fuenteMicro
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: simulador.esHorarioNocturno = !simulador.esHorarioNocturno
                }
            }

            BotonAccion {
                variante: "secundario"
                implicitHeight: 38
                implicitWidth: 165
                text: viewSup.mostrarSimulador ? "Ocultar Pruebas ▲" : "Simular Fallos ▼"
                onClicked: viewSup.mostrarSimulador = !viewSup.mostrarSimulador
            }
        }

        // Barra desplegable para provocar fallos de prueba (AL-01 a AL-07)
        Rectangle {
            visible: viewSup.mostrarSimulador
            Layout.fillWidth: true
            implicitHeight: 54
            color: Estilo.superficie
            radius: Estilo.radioPequeno
            border.color: Estilo.bordeFuerte
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                BotonAccion { implicitHeight: 38; implicitWidth: 112; variante: "peligro"; text: "AL-01 Helada"; onClicked: simulador.simularHeladaInv3() }
                BotonAccion { implicitHeight: 38; implicitWidth: 112; variante: "peligro"; text: "AL-02 Bomba"; onClicked: simulador.simularFalloBombaInv1() }
                BotonAccion { implicitHeight: 38; implicitWidth: 112; variante: "secundario"; text: "AL-03 Sombreo"; onClicked: simulador.simularFalloActuadorInv2() }
                BotonAccion { implicitHeight: 38; implicitWidth: 118; variante: "secundario"; text: simulador.vientoCritico ? "Fin Temporal" : "AL-04 Viento"; onClicked: simulador.toggleVientoLluvia() }
                BotonAccion { implicitHeight: 38; implicitWidth: 108; variante: "secundario"; text: "AL-05 DPV"; onClicked: simulador.simularDPVAltoInv2() }
                BotonAccion { implicitHeight: 38; implicitWidth: 108; variante: "secundario"; text: "AL-06 Riego"; onClicked: simulador.simularFalloRiegoSector1A() }
                BotonAccion { implicitHeight: 38; implicitWidth: 112; variante: "secundario"; text: "AL-07 Sensor"; onClicked: simulador.simularFalloSensorInv3() }
                Item { Layout.fillWidth: true }
                BotonAccion { implicitHeight: 38; implicitWidth: 112; variante: "primario"; text: "Restablecer"; onClicked: simulador.restablecerTodoNormal() }
            }
        }

        // Tarjetas de los tres invernaderos
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            RowLayout {
                width: parent.width
                height: parent.height
                spacing: 10

                Repeater {
                    model: invModel
                    delegate: TarjetaInvernadero {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onAbrirSectores: function(idx) {
                            appCtrl.invernaderoSeleccionado = idx
                            appCtrl.sectorSeleccionado = idx * 2
                            appCtrl.vistaActiva = 1
                        }
                        onSolicitarToggleActuador: function(idx, actuador, etiqueta, estadoActual, critico) {
                            if (critico) {
                                viewSup.pendInvIdx = idx
                                viewSup.pendActuador = actuador
                                dlgConfirmAct.title = "Confirmar Acción Manual — INV-0" + (idx + 1)
                                dlgConfirmAct.mensaje = "¿Confirmas " + (estadoActual ? "APAGAR " : "ENCENDER ") +
                                                        etiqueta + " en Invernadero " + (idx + 1) + "?"
                                dlgConfirmAct.esPeligroso = (actuador === "bomba" && estadoActual)
                                dlgConfirmAct.open()
                            } else {
                                appCtrl.toggleActuador(idx, actuador)
                            }
                        }
                        onSolicitarRearmeBomba: function(idx) {
                            dlgRearme.invIndex = idx
                            dlgRearme.open()
                        }
                    }
                }
            }
        }
    }

    // Diálogo de confirmación para actuadores críticos
    DialogoConfirmacion {
        id: dlgConfirmAct
        textoConfirmar: "Sí, ejecutar orden"
        onConfirmado: appCtrl.toggleActuador(viewSup.pendInvIdx, viewSup.pendActuador)
    }

    // Diálogo de rearme tras fallo de bomba (AL-02)
    DialogoAlarmaBomba {
        id: dlgRearme
        onRearmeConfirmado: function(invIdx, depOk, filOk) {
            appCtrl.confirmarRearmeBomba(invIdx, depOk, filOk)
        }
    }
}