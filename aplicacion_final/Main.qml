// Main.qml — ApplicationWindow solo para ejecución (patrón S7 / P6 / P9).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

ApplicationWindow {
    id: window
    visible: true
    visibility: Window.Maximized
    width: appCtrl.esModoTactil ? 1024 : 1920
    height: appCtrl.esModoTactil ? 600 : 1080
    minimumWidth: 1024
    minimumHeight: 600
    title: "Supervisión de Invernaderos Automatizados — IHM UPV"
    color: Estilo.fondo

    Component.onCompleted: appCtrl.esModoTactil = false

    // Sincroniza el tema global (Estilo.qml) con el Modo Día / Noche
    Binding {
        target: Estilo
        property: "oscuro"
        value: simulador.esHorarioNocturno
    }

    // --- MenuBar de escritorio (patrón S7) ---
    menuBar: MenuBar {
        visible: controlAcceso.sesionIniciada && !appCtrl.esModoTactil
        Menu {
            title: "Archivo"
            MenuItem {
                text: "Exportar histórico (CSV)"
                onTriggered: appCtrl.exportarHistoricoCSV()
            }
            MenuSeparator {}
            MenuItem {
                text: "Cambiar a Caseta (1024×600)"
                onTriggered: appCtrl.esModoTactil = true
            }
            MenuItem {
                text: "Cerrar sesión"
                onTriggered: controlAcceso.cerrarSesion()
            }
            MenuSeparator {}
            MenuItem {
                text: "Salir"
                onTriggered: Qt.quit()
            }
        }
        Menu {
            title: "Simulación (Demo)"
            MenuItem { text: "AL-01: Helada INV-03 (P1)"; onTriggered: simulador.simularHeladaInv3() }
            MenuItem { text: "AL-02: Fallo bomba INV-01 (P1)"; onTriggered: simulador.simularFalloBombaInv1() }
            MenuItem { text: "AL-03: Fallo actuador INV-02 (P2)"; onTriggered: simulador.simularFalloActuadorInv2() }
            MenuItem { text: "AL-04: Alternar viento/lluvia (P2)"; onTriggered: simulador.toggleVientoLluvia() }
            MenuItem { text: "AL-05: DPV alto INV-02 (P2)"; onTriggered: simulador.simularDPVAltoInv2() }
            MenuItem { text: "AL-06: Riego/CE/pH Sector 1A (P2)"; onTriggered: simulador.simularFalloRiegoSector1A() }
            MenuItem { text: "AL-07: Fallo sensor INV-03"; onTriggered: simulador.simularFalloSensorInv3() }
            MenuSeparator {}
            MenuItem {
                text: simulador.esHorarioNocturno ? "Cambiar a Modo Día" : "Cambiar a Modo Noche"
                onTriggered: simulador.esHorarioNocturno = !simulador.esHorarioNocturno
            }
            MenuItem { text: "Restablecer condiciones nominales"; onTriggered: simulador.restablecerTodoNormal() }
        }
        Menu {
            title: "Ayuda"
            MenuItem {
                text: "Acerca de…"
                onTriggered: dlgAcercaDe.open()
            }
        }
    }

    // --- Contenido principal (6 contenedores del Diagrama de Contenidos) ---
    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        enabled: controlAcceso.sesionIniciada

        BarraGlobal {
            Layout.fillWidth: true
        }

        // Área de vistas (carga/visibilidad sincronizada con appCtrl.vistaActiva)
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ViewSupervision {
                anchors.fill: parent
                visible: appCtrl.vistaActiva === 0
            }
            ViewSectores {
                anchors.fill: parent
                visible: appCtrl.vistaActiva === 1
            }
            ViewAlarmas {
                anchors.fill: parent
                visible: appCtrl.vistaActiva === 2
            }
            ViewHistoricos {
                anchors.fill: parent
                visible: appCtrl.vistaActiva === 3
            }
            ViewProgramacion {
                anchors.fill: parent
                visible: appCtrl.vistaActiva === 4
            }

            // Notificación toast flotante (realimentación inmediata - Norman)
            Rectangle {
                id: toast
                visible: appCtrl.toastMensaje !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 14
                z: 500
                width: Math.min(parent.width - 40, txtToast.implicitWidth + 36)
                height: 44
                radius: 22
                color: appCtrl.toastEsError ? Estilo.p1Color : Estilo.primarioOscuro
                border.color: "white"
                border.width: 1

                Text {
                    id: txtToast
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width - 28)
                    text: (appCtrl.toastEsError ? "▲ " : "✓ ") + appCtrl.toastMensaje
                    color: Estilo.oscuro ? "#0F172A" : "white"
                    font.pixelSize: Estilo.fuenteSmall
                    font.bold: true
                    elide: Text.ElideRight
                }
            }
        }
    }

    // --- Diálogo Acerca de (S7) con información útil de uso y arquitectura ---
    Dialog {
        id: dlgAcercaDe
        modal: true
        anchors.centerIn: Overlay.overlay
        width: Math.min(560, window.width - 48)
        height: Math.min(480, window.height - 64)
        title: "Acerca de — Supervisión de Invernaderos (Tema A)"
        standardButtons: Dialog.Ok

        background: Rectangle {
            color: Estilo.superficie
            radius: Estilo.radioMedio
            border.color: Estilo.bordeFuerte
            border.width: 1
        }

        contentItem: ScrollView {
            clip: true
            contentWidth: availableWidth

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                textFormat: Text.RichText
                font.pixelSize: Estilo.fuenteSmall
                color: Estilo.texto
                text:
                    "<b>Guía rápida de la interfaz</b><br/>" +
                    "• <b>1. Clima:</b> Supervisión de los 3 invernaderos (Tª, HR, DPV, Radiación) y sus actuadores. " +
                    "Activa el <i>Modo Manual</i> para operar equipos; los actuadores críticos (bomba y calefacción) requieren confirmación en dos pasos.<br/>" +
                    "• <b>2. Sectores:</b> Mapa de los 6 sectores, lectura de sustrato (Potencial Mátrico, CE, pH), control de electroválvulas y registro de cosecha en SQLite con doble validación.<br/>" +
                    "• <b>3. Alarmas:</b> Gestión de incidencias activas (AL-01 a AL-07). La alarma de bomba (AL-02) exige checklist físico antes del rearme.<br/>" +
                    "• <b>4. Históricos:</b> Gráfica temporal (Tª, HR, DPV y banda de actuadores) y tabla SQLite filtrable en tiempo real, con exportación a CSV.<br/>" +
                    "• <b>5. Reglas:</b> Configuración de consignas día/noche por cultivo (solo disponible para perfil Técnico).<br/><br/>" +

                    "<b>Código visual y prioridades (Norma ISA-101)</b><br/>" +
                    "• <b>Neutro:</b> Valores en rango normal (sin distracción visual).<br/>" +
                    "• <b>P1 (▲ Rojo):</b> Alarma crítica (ej. helada AL-01, bomba AL-02, sensor AL-07 de noche).<br/>" +
                    "• <b>P2 (● Naranja):</b> Aviso o enclavamiento (ej. sombreo AL-03, viento AL-04, DPV AL-05, riego AL-06).<br/>" +
                    "• <b>P3 (■ Azul/Info):</b> Aviso informativo o degradado (ej. sensor AL-07 de día).<br/><br/>" +

                    "<b>Modos y roles</b><br/>" +
                    "• <b>Modo Día / Noche:</b> Cambia el tema completo de la app y la prioridad de AL-07.<br/>" +
                    "• <b>Oficina (1920×1080) / Caseta (1024×600):</b> Diseño adaptable para escritorio y pantalla táctil.<br/>" +
                    "• <b>Roles:</b> Técnico (acceso completo) y Operario/Agricultor (sin edición de consignas).<br/><br/>" +

                    "<b>Base de datos local (SQLite):</b> " + baseDatos.rutaBD
            }
        }
    }

    // --- Pantalla de Login modal (C++ ControlAcceso) ---
    ViewLogin {
        anchors.fill: parent
        z: 999
        visible: !controlAcceso.sesionIniciada
    }
}