// MapaSectores.qml — Mapa visual de división de cultivos por invernadero y sector (RF-02)
import QtQuick
import QtQuick.Layouts
import "estilo"

Rectangle {
    id: mapa
    color: Estilo.superficie
    radius: Estilo.radioMedio
    border.color: Estilo.borde
    border.width: 1

    property int sectorSeleccionado: appCtrl.sectorSeleccionado
    signal sectorElegido(int idx)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: appCtrl.esModoTactil ? 8 : 12
        spacing: appCtrl.esModoTactil ? 4 : 8

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Mapa de Cultivos y Sectores (3 Invernaderos)"
                font.pixelSize: Estilo.fuenteSubtitulo
                font.bold: true
                color: Estilo.primarioOscuro
                Layout.fillWidth: true
            }
            Text {
                text: "● Regando   ○ Reposo   ▲ Alerta sustrato"
                font.pixelSize: Estilo.fuenteMicro
                color: Estilo.textoSecundario
            }
        }

        // 3 columnas = 3 invernaderos
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: appCtrl.esModoTactil ? 8 : 10

            Repeater {
                model: ["INV-01 · Norte", "INV-02 · Central", "INV-03 · Sur"]
                delegate: Rectangle {
                    required property int index
                    required property string modelData
                    readonly property int invActualIdx: index

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: appCtrl.esModoTactil ? 92 : 118
                    color: Estilo.superficieSuave
                    radius: Estilo.radioPequeno
                    border.color: Estilo.bordeFuerte
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: appCtrl.esModoTactil ? 6 : 8
                        spacing: appCtrl.esModoTactil ? 4 : 6

                        Text {
                            text: modelData
                            font.pixelSize: Estilo.fuenteMicro
                            font.bold: true
                            color: Estilo.primarioOscuro
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 6

                            Repeater {
                                model: sectorModel
                                delegate: Rectangle {
                                    required property int index
                                    required property int invIndex
                                    required property string nombre
                                    required property string cultivo
                                    required property double pMatrico
                                    required property bool valvula

                                    readonly property bool pertenece: invIndex === invActualIdx
                                    readonly property bool alertaSustrato: pMatrico < -30
                                    readonly property bool seleccionado: mapa.sectorSeleccionado === index

                                    visible: pertenece
                                    Layout.fillWidth: pertenece
                                    Layout.fillHeight: true
                                    radius: Estilo.radioPequeno
                                    color: alertaSustrato ? Estilo.p2Fondo : (valvula ? Estilo.infoFondo : Estilo.superficie)
                                    border.color: seleccionado ? Estilo.primarioOscuro : (alertaSustrato ? Estilo.p2Color : (valvula ? Estilo.infoColor : Estilo.borde))
                                    border.width: seleccionado ? 3 : 1.5

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        width: parent.width - 8
                                        spacing: appCtrl.esModoTactil ? 0 : 2

                                        Text {
                                            text: (alertaSustrato ? "▲ " : (valvula ? "● " : "○ ")) + nombre
                                            font.pixelSize: appCtrl.esModoTactil ? 11 : Estilo.fuenteMicro
                                            font.bold: true
                                            color: alertaSustrato ? Estilo.p2Color : Estilo.primarioOscuro
                                            horizontalAlignment: Text.AlignHCenter
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: cultivo
                                            font.pixelSize: appCtrl.esModoTactil ? 10 : 11
                                            color: Estilo.textoSecundario
                                            horizontalAlignment: Text.AlignHCenter
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: pMatrico.toFixed(1) + " kPa"
                                            font.pixelSize: appCtrl.esModoTactil ? 10 : 11
                                            font.bold: true
                                            color: alertaSustrato ? Estilo.p2Color : Estilo.texto
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.fillWidth: true
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: mapa.sectorElegido(index)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}