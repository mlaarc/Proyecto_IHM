// ViewHistoricos.qml — Contenedor 5 del Diagrama de Contenidos (RF-07 / RF-09 / S6 TableView).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Item {
    id: viewHist

    property int invFiltro: 0
    property string rangoFiltro: "Últimas 24 h"
    property var datosSerie: appCtrl.obtenerSerieTendencia(invFiltro, rangoFiltro)

    function recargarSerie() {
        viewHist.datosSerie = appCtrl.obtenerSerieTendencia(viewHist.invFiltro, viewHist.rangoFiltro)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        // Cabecera y acciones
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "Tendencias Temporales e Histórico Cronológico"
                font.pixelSize: Estilo.fuenteTitulo
                font.bold: true
                color: Estilo.primarioOscuro
                Layout.fillWidth: true
                elide: Text.ElideRight
            }

            BotonAccion {
                variante: "secundario"
                implicitWidth: 165
                text: "Exportar CSV"
                onClicked: appCtrl.exportarHistoricoCSV()
            }

            BotonAccion {
                visible: controlAcceso.esTecnico
                variante: "primario"
                implicitWidth: 175
                text: "Ajustar Consignas →"
                onClicked: appCtrl.vistaActiva = 4
            }
        }

        // Controles de filtro para gráfica de tendencias (RF-09)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ComboBox {
                id: cbInv
                implicitWidth: 205
                implicitHeight: Estilo.alturaBoton
                model: ["Invernadero 1 (Norte)", "Invernadero 2 (Central)", "Invernadero 3 (Sur)"]
                onActivated: {
                    viewHist.invFiltro = currentIndex
                    recargarSerie()
                }
            }

            ComboBox {
                id: cbRango
                implicitWidth: 165
                implicitHeight: Estilo.alturaBoton
                model: ["Últimas 6 h", "Últimas 24 h", "Última semana", "Sin datos (demo)"]
                currentIndex: 1
                onActivated: {
                    viewHist.rangoFiltro = currentText
                    recargarSerie()
                }
            }

            CheckBox {
                id: chkT
                text: "Tª"
                checked: true
                font.pixelSize: Estilo.fuenteSmall

                contentItem: Text {
                    text: chkT.text
                    font: chkT.font
                    color: Estilo.texto
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: chkT.indicator.width + chkT.spacing
                }
            }

            CheckBox {
                id: chkHR
                text: "HR"
                checked: true
                font.pixelSize: Estilo.fuenteSmall

                contentItem: Text {
                    text: chkHR.text
                    font: chkHR.font
                    color: Estilo.texto
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: chkHR.indicator.width + chkHR.spacing
                }
            }

            CheckBox {
                id: chkDPV
                text: "DPV"
                checked: true
                font.pixelSize: Estilo.fuenteSmall

                contentItem: Text {
                    text: chkDPV.text
                    font: chkDPV.font
                    color: Estilo.texto
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: chkDPV.indicator.width + chkDPV.spacing
                }
            }

            CheckBox {
                id: chkAct
                text: "Actuadores"
                checked: true
                font.pixelSize: Estilo.fuenteSmall

                contentItem: Text {
                    text: chkAct.text
                    font: chkAct.font
                    color: Estilo.texto
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: chkAct.indicator.width + chkAct.spacing
                }
            }

            Item {
                Layout.fillWidth: true
            }
        }

        // Gráfica de tendencias en Canvas (RF-09)
        GraficaTendencia {
            Layout.fillWidth: true
            Layout.preferredHeight: appCtrl.esModoTactil ? 190 : 320
            datos: viewHist.datosSerie
            mostrarTemp: chkT.checked
            mostrarHum: chkHR.checked
            mostrarDPV: chkDPV.checked
            mostrarActuadores: chkAct.checked
        }

        // Barra de búsqueda en tiempo real + contador (patrón QSortFilterProxyModel S6)
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            TextField {
                id: campoBusqueda
                Layout.fillWidth: true
                implicitHeight: Estilo.alturaBoton
                placeholderText: "Buscar en histórico (alarma, INV-03, cosecha, usuario)…"
                font.pixelSize: Estilo.fuenteBase
                onTextChanged: historicoModel.setFilterFixedString(text)
            }

            Text {
                text: historicoModel.rowCount() + " registro(s)"
                font.pixelSize: Estilo.fuenteSmall
                font.bold: true
                color: Estilo.textoSecundario
            }
        }

        // Cabecera ordenable + TableView (patrón exacto Sesión 6)
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            HorizontalHeaderView {
                id: headerHist
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                syncView: tablaHist
                clip: true

                property int sortCol: -1
                property bool sortAsc: true

                delegate: Rectangle {
                    required property int column
                    required property var display

                    implicitWidth: 120
                    implicitHeight: 36
                    color: Estilo.primarioOscuro
                    border.color: Estilo.primarioHover
                    border.width: 0.5

                    Text {
                        anchors.centerIn: parent
                        text: display + (headerHist.sortCol === column ? (headerHist.sortAsc ? " ▲" : " ▼") : "")
                        color: "white"
                        font.pixelSize: Estilo.fuenteMicro
                        font.bold: true
                    }

                    TapHandler {
                        onTapped: {
                            if (headerHist.sortCol === column)
                                headerHist.sortAsc = !headerHist.sortAsc
                            else {
                                headerHist.sortCol = column
                                headerHist.sortAsc = true
                            }

                            historicoModel.sort(
                                column,
                                headerHist.sortAsc ? Qt.AscendingOrder : Qt.DescendingOrder
                            )
                        }
                    }
                }
            }

            TableView {
                id: tablaHist
                anchors.top: headerHist.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                clip: true
                model: historicoModel

                columnWidthProvider: function(col) {
                    const total = Math.max(tablaHist.width, 940)
                    if (col === 0) return Math.floor(total * 0.16)
                    if (col === 1) return Math.floor(total * 0.14)
                    if (col === 2) return Math.floor(total * 0.44)
                    if (col === 3) return Math.floor(total * 0.13)
                    return Math.floor(total * 0.13)
                }

                rowHeightProvider: function() {
                    return 40
                }

                onWidthChanged: forceLayout()

                delegate: Rectangle {
                    required property int row
                    required property int column
                    required property var display

                    implicitWidth: 120
                    implicitHeight: 40
                    color: row % 2 === 0 ? Estilo.superficie : Estilo.superficieSuave
                    border.color: Estilo.borde
                    border.width: 0.5

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 8
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                        text: display !== undefined ? display : ""
                        elide: Text.ElideRight
                        font.pixelSize: Estilo.fuenteMicro
                        font.bold: column === 1

                        color: {
                            if (column === 1 && String(display).indexOf("P1") !== -1)
                                return Estilo.p1Color

                            if (column === 1 && String(display).indexOf("P2") !== -1)
                                return Estilo.p2Color

                            if (column === 1 && String(display) === "Cosecha")
                                return Estilo.okColor

                            return Estilo.texto
                        }
                    }
                }
            }
        }
    }
}