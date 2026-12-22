// BarraGlobal.qml — Contenedor 1 del Diagrama de Contenidos (persistente).
// Incluye navegación, contador global de alarmas + silenciar, clima exterior (Tª/HR/viento/lluvia),
// modo Caseta/Oficina y banner P1 dinámico (ISA-18.2 / E1–E3).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Rectangle {
    id: barra
    implicitHeight: appCtrl.hayCritica ? 104 : 60
    Layout.preferredHeight: appCtrl.hayCritica ? 104 : 60
    color: simulador.esHorarioNocturno ? "#0F172A" : Estilo.primarioOscuro

    // Pulso visual suave en alarma P1 sin reconocer (Tema 2 / Entrega 3)
    property bool parpadeo: false
    Timer {
        interval: 650
        running: appCtrl.hayCritica && alarmaModel.sinReconocer > 0
        repeat: true
        onTriggered: barra.parpadeo = !barra.parpadeo
        onRunningChanged: if (!running) barra.parpadeo = false
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            spacing: 6

            // 1. Navegación principal (botón >= 44 px Fitts)
            BotonAccion {
                variante: "nav"
                implicitWidth: appCtrl.esModoTactil ? 82 : 124
                text: appCtrl.esModoTactil ? "1. Clima" : "1. Supervisión"
                activo: appCtrl.vistaActiva === 0
                onClicked: appCtrl.vistaActiva = 0
            }
            BotonAccion {
                variante: "nav"
                implicitWidth: appCtrl.esModoTactil ? 94 : 114
                text: "2. Sectores"
                activo: appCtrl.vistaActiva === 1
                onClicked: appCtrl.vistaActiva = 1
            }
            BotonAccion {
                variante: appCtrl.hayCritica ? "peligro" : "nav"
                implicitWidth: appCtrl.esModoTactil ? 118 : 134
                text: (appCtrl.hayCritica ? "▲ " : "") + "3. Alarmas (" + alarmaModel.totalActivas + ")"
                activo: appCtrl.vistaActiva === 2
                onClicked: appCtrl.vistaActiva = 2
            }
            BotonAccion {
                variante: "nav"
                implicitWidth: appCtrl.esModoTactil ? 104 : 122
                text: "4. Históricos"
                activo: appCtrl.vistaActiva === 3
                onClicked: appCtrl.vistaActiva = 3
            }
            BotonAccion {
                variante: "nav"
                implicitWidth: appCtrl.esModoTactil ? 86 : 140
                text: appCtrl.esModoTactil ? "5. Reglas" : "5. Programación"
                activo: appCtrl.vistaActiva === 4
                enabled: controlAcceso.esTecnico
                onClicked: appCtrl.vistaActiva = 4
                ToolTip.visible: hovered && !enabled
                ToolTip.text: "Solo disponible para el perfil Técnico"
            }

            Item { Layout.fillWidth: true }

            // 2. Clima exterior y seguridad meteorológica (RF-01) — Estilo píldora informativa (NO botón)
            Rectangle {
                property bool enAlerta: simulador.vientoCritico || simulador.lluviaDetectada
                color: enAlerta
                       ? Estilo.p2Color
                       : (simulador.esHorarioNocturno ? "#0B1220" : "#102A1D")
                border.color: enAlerta
                              ? "#FFD8A8"
                              : (simulador.esHorarioNocturno ? "#334155" : "#2D6A4F")
                border.width: 1
                radius: 20
                Layout.preferredHeight: 36
                Layout.preferredWidth: rowClima.implicitWidth + 24

                RowLayout {
                    id: rowClima
                    anchors.centerIn: parent
                    spacing: 10
                    Text {
                        text: (appCtrl.esModoTactil ? "" : "EXT ") + simulador.tempExterior.toFixed(1) + "°C"
                        color: simulador.esHorarioNocturno ? "#F1F5F9" : "#E8F5E9"
                        font.bold: true
                        font.pixelSize: Estilo.fuenteMicro
                    }
                    Rectangle {
                        width: 1; height: 14
                        color: simulador.esHorarioNocturno ? "#475569" : "#40916C"
                    }
                    Text {
                        text: simulador.humExterior.toFixed(0) + "% HR"
                        color: simulador.esHorarioNocturno ? "#CBD5E1" : "#B7E4C7"
                        font.bold: true
                        font.pixelSize: Estilo.fuenteMicro
                    }
                    Rectangle {
                        width: 1; height: 14
                        color: simulador.esHorarioNocturno ? "#475569" : "#40916C"
                    }
                    Text {
                        text: (simulador.vientoCritico ? "● " : "") + simulador.velocidadViento.toFixed(0) + " km/h"
                        color: simulador.vientoCritico ? "white" : (simulador.esHorarioNocturno ? "#CBD5E1" : "#D8F3DC")
                        font.bold: true
                        font.pixelSize: Estilo.fuenteMicro
                    }
                    Rectangle {
                        visible: !appCtrl.esModoTactil || simulador.lluviaDetectada
                        width: 1; height: 14
                        color: simulador.esHorarioNocturno ? "#475569" : "#40916C"
                    }
                    Text {
                        visible: !appCtrl.esModoTactil || simulador.lluviaDetectada
                        text: simulador.lluviaDetectada ? "● LLUVIA" : "0 mm"
                        color: simulador.lluviaDetectada ? "white" : (simulador.esHorarioNocturno ? "#94A3B8" : "#95D5B2")
                        font.bold: true
                        font.pixelSize: Estilo.fuenteMicro
                    }
                }
            }

            // 3. Reloj (visible siempre con estilo informativo)
            Text {
                text: appCtrl.horaActual
                color: simulador.esHorarioNocturno ? "#94A3B8" : Estilo.primarioClaro
                font.bold: true
                font.pixelSize: Estilo.fuenteSmall
                Layout.leftMargin: 6
                Layout.rightMargin: 6
            }

            // 4. Selector plataforma Caseta / Oficina (RNF-01 / RNF-02)
            BotonAccion {
                variante: "nav"
                implicitWidth: appCtrl.esModoTactil ? 92 : 140
                text: appCtrl.esModoTactil ? "Caseta" : "Oficina 1920×1080"
                onClicked: appCtrl.esModoTactil = !appCtrl.esModoTactil
            }

            // 5. Cerrar sesión (mismo estilo que los demás botones de la barra)
            BotonAccion {
                variante: "nav"
                implicitWidth: 74
                text: "Salir"
                onClicked: controlAcceso.cerrarSesion()
            }
        }

        // Banner dinámico de Alarma Crítica P1 (ISA-18.2 / E1–E3)
        Rectangle {
            visible: appCtrl.hayCritica
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            color: barra.parpadeo ? "#8E1111" : Estilo.p1Color

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Text {
                    text: "▲ CRÍTICA (P1): " + appCtrl.bannerCriticaTexto
                    color: "white"
                    font.bold: true
                    font.pixelSize: Estilo.fuenteSmall
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                BotonAccion {
                    variante: "sutil"
                    implicitHeight: 34
                    implicitWidth: 118
                    text: appCtrl.alarmaSilenciada ? "🔇 Silenciada" : "🔊 Silenciar"
                    onClicked: appCtrl.silenciarAlarma()
                }
                BotonAccion {
                    variante: "sutil"
                    implicitHeight: 34
                    implicitWidth: 158
                    text: "Ir a Alarmas →"
                    onClicked: appCtrl.vistaActiva = 2
                }
            }
        }
    }
}
