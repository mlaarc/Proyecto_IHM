// TarjetaInvernadero.qml — Tarjeta de supervisión general por invernadero (UC-01 / ISA-101 / Gestalt)
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"

Rectangle {
    id: card

    required property int index
    required property string invId
    required property string nombre
    required property string cultivo
    required property double temp
    required property double hum
    required property double rad
    required property double dpv
    required property bool cenitales
    required property bool calefaccion
    required property bool bomba
    required property bool sombreo
    required property bool nebulizacion
    required property bool recirculadores
    required property bool cooling
    required property bool cenitalesPend
    required property bool calefaccionPend
    required property bool bombaPend
    required property bool sombreoPend
    required property bool nebulizacionPend
    required property bool recircPend
    required property bool coolingPend
    required property bool modoManual
    required property bool averiaCalefaccion
    required property bool averiaBomba
    required property bool averiaActuador
    required property bool sensorSinDatos
    required property int segSinLectura

    readonly property int invIndex: index
    readonly property var datos: ({
        invId: card.invId,
        nombre: card.nombre,
        cultivo: card.cultivo,
        temp: card.temp,
        hum: card.hum,
        rad: card.rad,
        dpv: card.dpv,
        cenitales: card.cenitales,
        calefaccion: card.calefaccion,
        bomba: card.bomba,
        sombreo: card.sombreo,
        nebulizacion: card.nebulizacion,
        recirculadores: card.recirculadores,
        cooling: card.cooling,
        cenitalesPend: card.cenitalesPend,
        calefaccionPend: card.calefaccionPend,
        bombaPend: card.bombaPend,
        sombreoPend: card.sombreoPend,
        nebulizacionPend: card.nebulizacionPend,
        recircPend: card.recircPend,
        coolingPend: card.coolingPend,
        modoManual: card.modoManual,
        averiaCalefaccion: card.averiaCalefaccion,
        averiaBomba: card.averiaBomba,
        averiaActuador: card.averiaActuador,
        sensorSinDatos: card.sensorSinDatos,
        segSinLectura: card.segSinLectura
    })

    signal abrirSectores(int idx)
    signal solicitarToggleActuador(int idx, string actuador, string etiqueta, bool estadoActual, bool critico)
    signal solicitarRearmeBomba(int idx)

    property bool hayAlarmaInv: card.temp < 4.0 || card.averiaCalefaccion || card.averiaBomba || card.sensorSinDatos
    // No marcar aviso de DPV bajo si ya hay helada (temp < 4.0 °C)
    property bool dpvFueraRango: !card.sensorSinDatos && (card.dpv > 1.5 || (card.dpv < 0.4 && card.temp >= 4.0))
    property bool hayAdvInv: card.dpvFueraRango || card.averiaActuador

    color: Estilo.superficie
    radius: Estilo.radioMedio
    border.color: hayAlarmaInv ? Estilo.p1Color : (hayAdvInv ? Estilo.p2Color : Estilo.borde)
    border.width: hayAlarmaInv ? 3 : (hayAdvInv ? 2 : 1)

    // Componente interno para KPI con código redundante (color + icono + texto)
    component TileSensor: Rectangle {
        property string etiqueta: ""
        property string valor: ""
        property string estadoTexto: "OK"
        property color colorTexto: Estilo.texto
        property color colorBg: Estilo.superficieSuave
        property color colorBorde: Estilo.borde

        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 64
        radius: Estilo.radioPequeno
        color: colorBg
        border.color: colorBorde
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: etiqueta
                    font.pixelSize: Estilo.fuenteMicro + 1
                    color: Estilo.textoSecundario
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    visible: estadoTexto !== "OK"
                    text: estadoTexto
                    font.pixelSize: 12
                    font.bold: true
                    color: colorTexto
                }
            }
            Text {
                text: valor
                font.pixelSize: Math.max(Estilo.fuenteKPI + 6, Math.round(parent.height * 0.42))
                font.bold: true
                color: colorTexto
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Botón de actuador con separación orden enviada vs. estado confirmado (Norman / E5)
    component BotonActuador: Rectangle {
        property string nombre: ""
        property bool activo: false
        property bool pendiente: false
        property bool habilitadoManual: false
        property bool bloqueadoSeguridad: false
        property string textoBloqueo: ""
        property bool averia: false
        property string textoOn: "ON"
        property string textoOff: "OFF"
        signal pulsado()

        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 46
        radius: Estilo.radioPequeno
        color: {
            if (averia) return Estilo.p1Fondo
            if (bloqueadoSeguridad) return Estilo.p2Fondo
            if (pendiente) return Estilo.infoFondo
            if (!habilitadoManual) return activo ? Estilo.okFondo : Estilo.superficieSuave
            return activo ? Estilo.primarioSuaveBg : Estilo.superficie
        }
        border.color: {
            if (averia) return Estilo.p1Color
            if (bloqueadoSeguridad) return Estilo.p2Color
            if (pendiente) return Estilo.infoColor
            if (activo) return Estilo.okColor
            return habilitadoManual ? Estilo.primario : Estilo.borde
        }
        border.width: (averia || bloqueadoSeguridad || pendiente) ? 2 : (activo ? 1.5 : 1)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 4

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    text: nombre
                    font.pixelSize: Estilo.fuenteMicro
                    font.bold: true
                    color: Estilo.texto
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: {
                        if (averia) return "▲ AVERÍA"
                        if (bloqueadoSeguridad) return "● " + textoBloqueo
                        if (pendiente) return "◌ Enviando..."
                        return activo ? ("✓ " + textoOn) : ("○ " + textoOff)
                    }
                    font.pixelSize: 11
                    font.bold: true
                    color: {
                        if (averia) return Estilo.p1Color
                        if (bloqueadoSeguridad) return Estilo.p2Color
                        if (pendiente) return Estilo.infoColor
                        return activo ? Estilo.okColor : Estilo.textoMuted
                    }
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: habilitadoManual && !pendiente && !bloqueadoSeguridad
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.pulsado()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // --- Cabecera (Región común) ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    text: datos.nombre
                    font.pixelSize: Estilo.fuenteSubtitulo
                    font.bold: true
                    color: Estilo.primarioOscuro
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: datos.invId + " · Cultivo: " + datos.cultivo
                    font.pixelSize: Estilo.fuenteMicro
                    color: Estilo.textoSecundario
                }
            }

            // Etiqueta de estado global del invernadero (color + símbolo + texto)
            Rectangle {
                radius: 12
                implicitHeight: 26
                implicitWidth: txtEstadoInv.implicitWidth + 16
                color: hayAlarmaInv ? Estilo.p1Fondo : (hayAdvInv ? Estilo.p2Fondo : Estilo.okFondo)
                border.color: hayAlarmaInv ? Estilo.p1Color : (hayAdvInv ? Estilo.p2Color : Estilo.okColor)
                border.width: 1
                Text {
                    id: txtEstadoInv
                    anchors.centerIn: parent
                    font.pixelSize: Estilo.fuenteMicro
                    font.bold: true
                    color: hayAlarmaInv ? Estilo.p1Color : (hayAdvInv ? Estilo.p2Color : Estilo.okColor)
                    text: hayAlarmaInv ? "▲ CRÍTICA" : (hayAdvInv ? "● AVISO" : "✓ NORMAL")
                }
            }
        }

        // --- Grupo 1: Sensores ambientales (Proximidad Gestalt) ---
        GridLayout {
            columns: 2
            Layout.fillWidth: true
            Layout.fillHeight: true
            rowSpacing: 6
            columnSpacing: 6

            TileSensor {
                etiqueta: "Temperatura"
                valor: datos.sensorSinDatos ? "SIN DATOS" : (datos.temp.toFixed(1) + " °C")
                estadoTexto: datos.sensorSinDatos ? ("■ " + datos.segSinLectura + "s") : (datos.temp < 4.0 ? "▲ BAJA" : "OK")
                colorBg: (datos.temp < 4.0 || datos.sensorSinDatos) ? Estilo.p1Fondo : Estilo.superficieSuave
                colorBorde: (datos.temp < 4.0 || datos.sensorSinDatos) ? Estilo.p1Color : Estilo.borde
                colorTexto: (datos.temp < 4.0 || datos.sensorSinDatos) ? Estilo.p1Color : Estilo.texto
            }
            TileSensor {
                etiqueta: "Humedad Rel."
                valor: datos.sensorSinDatos ? "SIN DATOS" : (datos.hum.toFixed(0) + " %")
                estadoTexto: datos.sensorSinDatos ? ("■ " + datos.segSinLectura + "s") : "OK"
                colorBg: datos.sensorSinDatos ? Estilo.p3Fondo : Estilo.superficieSuave
                colorBorde: datos.sensorSinDatos ? Estilo.p3Color : Estilo.borde
                colorTexto: datos.sensorSinDatos ? Estilo.p3Color : Estilo.texto
            }
            TileSensor {
                etiqueta: "DPV (Fisiológico)"
                valor: datos.sensorSinDatos ? "—" : (datos.dpv.toFixed(2) + " kPa")
                estadoTexto: (!datos.sensorSinDatos && datos.dpv > 1.5) ? "● ALTO"
                           : (!datos.sensorSinDatos && datos.dpv < 0.4 && datos.temp >= 4.0) ? "● BAJO" : "OK"
                colorBg: card.dpvFueraRango ? Estilo.p2Fondo : Estilo.superficieSuave
                colorBorde: card.dpvFueraRango ? Estilo.p2Color : Estilo.borde
                colorTexto: card.dpvFueraRango ? Estilo.p2Color : Estilo.texto
            }
            TileSensor {
                etiqueta: "Radiación Solar"
                valor: datos.rad.toFixed(0) + " W/m²"
                estadoTexto: "OK"
                colorBg: Estilo.superficieSuave
                colorBorde: Estilo.borde
                colorTexto: Estilo.texto
            }
        }

        // --- Separador visual y Switch Modo Auto/Manual ---
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Estilo.borde
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Text {
                text: datos.modoManual ? "MODO MANUAL" : "MODO AUTO"
                font.pixelSize: Estilo.fuenteMicro
                font.bold: true
                color: datos.modoManual ? Estilo.p2Color : Estilo.primarioOscuro
                Layout.fillWidth: true
            }
            Switch {
                id: swModo
                checked: datos.modoManual
                text: datos.modoManual ? "Manual" : "Auto"
                font.pixelSize: Estilo.fuenteMicro
                indicator: Rectangle {
                    implicitWidth: 44
                    implicitHeight: 24
                    x: swModo.leftPadding
                    y: parent.height / 2 - height / 2
                    radius: 12
                    color: swModo.checked ? Estilo.p2Color : Estilo.borde
                    border.color: swModo.checked ? Estilo.p2Color : Estilo.bordeFuerte
                    Rectangle {
                        x: swModo.checked ? parent.width - width - 2 : 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        radius: 10
                        color: "#FFFFFF"
                        border.color: "#888888"
                        border.width: 0.5
                    }
                }
                contentItem: Text {
                    text: swModo.text
                    font: swModo.font
                    color: Estilo.texto
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: swModo.indicator.width + swModo.spacing
                }
                onToggled: appCtrl.setModoManual(card.invIndex, checked)
            }
        }

        // --- Grupo 2: Actuadores con estado confirmado ---
        GridLayout {
            columns: 2
            Layout.fillWidth: true
            Layout.fillHeight: true
            rowSpacing: 6
            columnSpacing: 6

            BotonActuador {
                nombre: "Cenitales"
                activo: datos.cenitales
                pendiente: datos.cenitalesPend
                habilitadoManual: datos.modoManual
                bloqueadoSeguridad: simulador.vientoCritico || simulador.lluviaDetectada
                textoBloqueo: "BLOQ. AL-04"
                textoOn: "ABIERTAS"
                textoOff: "CERRADAS"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "cenitales", "Ventanas cenitales", datos.cenitales, false)
            }
            BotonActuador {
                nombre: "Calefacción"
                activo: datos.calefaccion
                pendiente: datos.calefaccionPend
                habilitadoManual: datos.modoManual
                averia: datos.averiaCalefaccion
                textoOn: "ENCENDIDA"
                textoOff: "APAGADA"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "calefaccion", "Calefacción", datos.calefaccion, true)
            }
            BotonActuador {
                nombre: "Bomba Riego"
                activo: datos.bomba
                pendiente: datos.bombaPend
                habilitadoManual: datos.modoManual
                bloqueadoSeguridad: datos.averiaBomba
                averia: datos.averiaBomba
                textoBloqueo: "BLOQ. AL-02"
                textoOn: "MARCHA"
                textoOff: "PARADA"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "bomba", "Bomba de riego", datos.bomba, true)
            }
            BotonActuador {
                nombre: "Malla Sombreo"
                activo: datos.sombreo
                pendiente: datos.sombreoPend
                habilitadoManual: datos.modoManual
                averia: datos.averiaActuador
                textoOn: "EXTENDIDA"
                textoOff: "RECOGIDA"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "sombreo", "Malla de sombreo", datos.sombreo, false)
            }
            BotonActuador {
                nombre: "Nebulización"
                activo: datos.nebulizacion
                pendiente: datos.nebulizacionPend
                habilitadoManual: datos.modoManual
                textoOn: "ACTIVA"
                textoOff: "APAGADA"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "nebulizacion", "Nebulización (fog)", datos.nebulizacion, false)
            }
            BotonActuador {
                nombre: "Recirculadores"
                activo: datos.recirculadores
                pendiente: datos.recircPend
                habilitadoManual: datos.modoManual
                textoOn: "ACTIVOS"
                textoOff: "PARADOS"
                onPulsado: card.solicitarToggleActuador(card.invIndex, "recirculadores", "Recirculadores", datos.recirculadores, false)
            }
        }

        // Acción especial cuando la bomba está bloqueada por AL-02
        BotonAccion {
            visible: datos.averiaBomba
            Layout.fillWidth: true
            variante: "peligro"
            text: "▲ Revisar y Rearmar Bomba (AL-02)"
            onClicked: card.solicitarRearmeBomba(card.invIndex)
        }

        // Navegación directa a sectores de este invernadero (Mapping)
        BotonAccion {
            Layout.fillWidth: true
            variante: "secundario"
            text: "Ver Sectores y Cosecha →"
            onClicked: card.abrirSectores(card.invIndex)
        }
    }
}