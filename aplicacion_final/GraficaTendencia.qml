// GraficaTendencia.qml — Gráfica de tendencias temporales con Canvas (UC-07 / ISA-101)
import QtQuick
import QtQuick.Layouts
import "estilo"

Rectangle {
    id: rootGraf
    color: Estilo.superficie
    radius: Estilo.radioMedio
    border.color: Estilo.borde
    border.width: 1

    property var datos: []
    property bool mostrarTemp: true
    property bool mostrarHum: true
    property bool mostrarDPV: true
    property bool mostrarActuadores: true

    // Repintar al cambiar datos, filtros, tamaño o tema (día/noche)
    onDatosChanged: canvas.requestPaint()
    onMostrarTempChanged: canvas.requestPaint()
    onMostrarHumChanged: canvas.requestPaint()
    onMostrarDPVChanged: canvas.requestPaint()
    onMostrarActuadoresChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: "Evolución Temporal de Variables y Actuadores"
                font.pixelSize: Estilo.fuenteSubtitulo
                font.bold: true
                color: Estilo.primarioOscuro
                Layout.fillWidth: true
            }

            // Leyenda visual redundante (color + símbolo)
            Text { visible: mostrarTemp; text: "━ Tª (°C)"; color: "#C0392B"; font.bold: true; font.pixelSize: Estilo.fuenteMicro }
            Text { visible: mostrarHum;  text: "┄ HR (%)";  color: "#155A8A"; font.bold: true; font.pixelSize: Estilo.fuenteMicro }
            Text { visible: mostrarDPV;  text: "● DPV (kPa×20)"; color: "#C85A00"; font.bold: true; font.pixelSize: Estilo.fuenteMicro }
            Text { visible: mostrarActuadores; text: "█ Riego/Cenitales"; color: "#2D6A4F"; font.bold: true; font.pixelSize: Estilo.fuenteMicro }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Canvas {
                id: canvas
                anchors.fill: parent
                visible: rootGraf.datos.length > 0

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)

                    const arr = rootGraf.datos
                    if (!arr || arr.length < 2)
                        return

                    const padL = 44
                    const padR = 16
                    const padT = 12
                    const padB = rootGraf.mostrarActuadores ? 48 : 28
                    const gw = width - padL - padR
                    const gh = height - padT - padB
                    if (gw <= 20 || gh <= 20)
                        return

                    const maxVal = 95
                    const minVal = 0

                    // Cuadrícula y eje Y adaptados al tema
                    ctx.strokeStyle = String(Estilo.borde)
                    ctx.lineWidth = 1
                    ctx.fillStyle = String(Estilo.textoSecundario)
                    ctx.font = "11px sans-serif"
                    for (let step = 0; step <= 4; step++) {
                        const v = minVal + (maxVal - minVal) * (step / 4)
                        const y = padT + gh - (gh * step / 4)
                        ctx.beginPath()
                        ctx.moveTo(padL, y)
                        ctx.lineTo(padL + gw, y)
                        ctx.stroke()
                        ctx.fillText(Math.round(v).toString(), 8, y + 4)
                    }

                    const xAt = function(i) { return padL + (gw * i) / (arr.length - 1) }
                    const yAt = function(v) {
                        const clamped = Math.max(minVal, Math.min(maxVal, v))
                        return padT + gh - ((clamped - minVal) / (maxVal - minVal)) * gh
                    }

                    // Etiquetas eje X
                    ctx.fillStyle = String(Estilo.textoSecundario)
                    for (let i = 0; i < arr.length; i++) {
                        if (arr.length > 8 && i % 2 === 1 && i !== arr.length - 1) continue
                        ctx.fillText(arr[i].hora, xAt(i) - 16, padT + gh + 16)
                    }

                    // Banda de actuadores (inferior) — usa Estilo.superficieSuave en vez de #EEF2F0
                    if (rootGraf.mostrarActuadores) {
                        const bandY = padT + gh + 24
                        ctx.fillStyle = String(Estilo.superficieSuave)
                        ctx.fillRect(padL, bandY, gw, 16)
                        const slotW = gw / arr.length
                        for (let i = 0; i < arr.length; i++) {
                            const x = padL + i * slotW
                            if (arr[i].cenitales) {
                                ctx.fillStyle = "#74C69D"
                                ctx.fillRect(x, bandY, slotW - 2, 7)
                            }
                            if (arr[i].riego) {
                                ctx.fillStyle = "#155A8A"
                                ctx.fillRect(x, bandY + 9, slotW - 2, 7)
                            }
                        }
                        ctx.fillStyle = String(Estilo.textoSecundario)
                        ctx.fillText("ACT", 8, bandY + 12)
                    }

                    // Serie Temperatura (°C)
                    if (rootGraf.mostrarTemp) {
                        ctx.strokeStyle = "#C0392B"
                        ctx.lineWidth = 2.5
                        ctx.setLineDash([])
                        ctx.beginPath()
                        for (let i = 0; i < arr.length; i++) {
                            const x = xAt(i); const y = yAt(arr[i].temp)
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.stroke()
                    }

                    // Serie Humedad (%) — línea discontinua (daltonismo)
                    if (rootGraf.mostrarHum) {
                        ctx.strokeStyle = "#155A8A"
                        ctx.lineWidth = 2.5
                        ctx.setLineDash([6, 4])
                        ctx.beginPath()
                        for (let i = 0; i < arr.length; i++) {
                            const x = xAt(i); const y = yAt(arr[i].hum)
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.stroke()
                        ctx.setLineDash([])
                    }

                    // Serie DPV (escalado x20 para compartir eje visual) + marcadores circulares
                    if (rootGraf.mostrarDPV) {
                        ctx.strokeStyle = "#C85A00"
                        ctx.lineWidth = 2
                        ctx.beginPath()
                        for (let i = 0; i < arr.length; i++) {
                            const x = xAt(i); const y = yAt(arr[i].dpv * 20)
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.stroke()
                        ctx.fillStyle = "#C85A00"
                        for (let i = 0; i < arr.length; i++) {
                            const x = xAt(i); const y = yAt(arr[i].dpv * 20)
                            ctx.beginPath()
                            ctx.arc(x, y, 4, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }
                }
            }

            // Estado vacío explícito (RF-09 excepción)
            Text {
                anchors.centerIn: parent
                visible: rootGraf.datos.length === 0
                text: "Sin datos disponibles para el rango seleccionado."
                font.pixelSize: Estilo.fuenteBase
                font.bold: true
                color: Estilo.textoMuted
            }
        }
    }
}