// Centro de gestión de alarmas activas y acceso rápido a control manual
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewAl

    property string filtroGravedad: "TODAS" // "TODAS" | "P1" | "P2" | "P3"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: "Centro de Alarmas y Diagnóstico (" + alarmaModel.totalActivas + " activas · " + alarmaModel.sinReconocer + " sin reconocer)"
                    font.pixelSize: Estilo.fuenteTitulo
                    font.bold: true
                    color: Estilo.primarioOscuro
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: "Reconocer una alarma silencia el aviso, pero NO la elimina mientras persista la anomalía."
                    font.pixelSize: Estilo.fuenteMicro
                    color: Estilo.textoSecundario
                }
            }

            // Filtros por gravedad
            Repeater {
                model: ["TODAS", "P1", "P2", "P3"]
                BotonAccion {
                    implicitWidth: 74
                    variante: viewAl.filtroGravedad === modelData ? "primario" : "secundario"
                    text: modelData === "TODAS" ? "Todas" : modelData
                    onClicked: viewAl.filtroGravedad = modelData
                }
            }

            BotonAccion {
                variante: "secundario"
                implicitWidth: 165
                text: "Ver Histórico →"
                onClicked: appCtrl.vistaActiva = 3
            }
        }

        // Listado de alarmas ordenado por prioridad
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: listaAlarmas
                anchors.fill: parent
                model: alarmaModel
                spacing: 8
                clip: true

                delegate: Rectangle {
                    required property int index
                    required property string alId
                    required property string tipo
                    required property string gravedad
                    required property string invernadero
                    required property string elemento
                    required property string hora
                    required property string estado
                    required property string causa
                    required property string consecuencia
                    required property string accionSugerida
                    required property int destinoVista
                    required property int invIndex
                    required property bool requiereRearme

                    readonly property bool pasaFiltro: viewAl.filtroGravedad === "TODAS" || viewAl.filtroGravedad === gravedad
                    visible: pasaFiltro
                    width: listaAlarmas.width
                    height: pasaFiltro ? 118 : 0
                    radius: Estilo.radioMedio
                    color: Estilo.superficie
                    border.color: Estilo.colorPorGravedad(gravedad)
                    border.width: gravedad === "P1" ? 3 : 2

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        // Indicador lateral con icono, código de gravedad y etiqueta
                        Rectangle {
                            Layout.preferredWidth: 76
                            Layout.fillHeight: true
                            radius: Estilo.radioPequeno
                            color: Estilo.fondoPorGravedad(gravedad)
                            border.color: Estilo.colorPorGravedad(gravedad)
                            border.width: 1

                            Column {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Estilo.iconoPorGravedad(gravedad)
                                    font.pixelSize: 22
                                    color: Estilo.colorPorGravedad(gravedad)
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: gravedad
                                    font.pixelSize: Estilo.fuenteSubtitulo
                                    font.bold: true
                                    color: Estilo.colorPorGravedad(gravedad)
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: gravedad === "P1" ? "CRÍTICA" : (gravedad === "P2" ? "AVISO" : "INFO")
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: Estilo.colorPorGravedad(gravedad)
                                }
                            }
                        }

                        // Detalle de causa, riesgo y acción recomendada
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                Text {
                                    text: alId + " — " + tipo + " · " + invernadero + " (" + elemento + ")"
                                    font.pixelSize: Estilo.fuenteBase
                                    font.bold: true
                                    color: Estilo.texto
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: hora
                                    font.pixelSize: Estilo.fuenteMicro
                                    color: Estilo.textoMuted
                                }
                            }

                            Text {
                                text: "Causa: " + causa
                                font.pixelSize: Estilo.fuenteMicro
                                color: Estilo.texto
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "Riesgo: " + consecuencia
                                font.pixelSize: Estilo.fuenteMicro
                                color: Estilo.textoSecundario
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10
                                Text {
                                    text: "Acción: " + accionSugerida
                                    font.pixelSize: Estilo.fuenteMicro
                                    font.bold: true
                                    color: Estilo.primarioOscuro
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    radius: 10
                                    implicitHeight: 22
                                    implicitWidth: txtEst.implicitWidth + 14
                                    color: estado === "Reconocida" ? Estilo.okFondo : Estilo.p1Fondo
                                    border.color: estado === "Reconocida" ? Estilo.okColor : Estilo.p1Color
                                    border.width: 1
                                    Text {
                                        id: txtEst
                                        anchors.centerIn: parent
                                        text: estado === "Reconocida" ? "✓ Reconocida" : "● Sin reconocer"
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: estado === "Reconocida" ? Estilo.okColor : Estilo.p1Color
                                    }
                                }
                            }
                        }

                        // Botones de reconocimiento y salto a control manual o rearme
                        ColumnLayout {
                            spacing: 6
                            Layout.preferredWidth: 168

                            BotonAccion {
                                Layout.fillWidth: true
                                variante: estado === "Reconocida" ? "sutil" : "secundario"
                                enabled: estado !== "Reconocida"
                                text: estado === "Reconocida" ? "Reconocida ✓" : "Reconocer Alarma"
                                onClicked: appCtrl.reconocerAlarma(index)
                            }
                            BotonAccion {
                                Layout.fillWidth: true
                                variante: requiereRearme ? "peligro" : "primario"
                                text: requiereRearme ? "Rearmar Bomba" : "Ir a Control Manual →"
                                onClicked: {
                                    if (requiereRearme) {
                                        dlgRearmeAl.invIndex = invIndex
                                        dlgRearmeAl.open()
                                    } else {
                                        appCtrl.invernaderoSeleccionado = invIndex
                                        appCtrl.vistaActiva = destinoVista
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Mensaje cuando no hay alarmas activas
            Rectangle {
                visible: alarmaModel.totalActivas === 0
                anchors.centerIn: parent
                width: 440
                height: 110
                radius: Estilo.radioMedio
                color: Estilo.okFondo
                border.color: Estilo.okColor
                border.width: 1.5

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "✓ Sin alarmas activas"
                        font.pixelSize: Estilo.fuenteSubtitulo
                        font.bold: true
                        color: Estilo.okColor
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Los 3 invernaderos operan dentro de los parámetros previstos."
                        font.pixelSize: Estilo.fuenteSmall
                        color: Estilo.textoSecundario
                    }
                }
            }
        }
    }

    DialogoAlarmaBomba {
        id: dlgRearmeAl
        onRearmeConfirmado: function(invIdx, depOk, filOk) {
            appCtrl.confirmarRearmeBomba(invIdx, depOk, filOk)
        }
    }
}
