// BotonAccion.qml — Botón reutilizable con soporte para Modo Día / Noche y variantes semánticas.
import QtQuick
import QtQuick.Controls.Basic
import "estilo"

Button {
    id: btn

    // "primario" | "secundario" | "peligro" | "nav" | "sutil"
    property string variante: "primario"
    property bool activo: false

    implicitHeight: Estilo.alturaBoton
    implicitWidth: Math.max(90, contentItem.implicitWidth + 24)
    hoverEnabled: true

    font.pixelSize: Estilo.fuenteSmall
    font.bold: true

    readonly property color colorFondo: {
        if (!enabled) {
            return Estilo.oscuro ? "#334155" : "#E2E8F0"
        }
        if (variante === "peligro") {
            return down ? "#991B1B" : (hovered ? "#DC2626" : "#C62828")
        }
        if (variante === "nav") {
            if (activo) return "#40916C"
            return down ? "#1B4332" : (hovered ? "#3A7D5E" : "#2D6A4F")
        }
        if (variante === "secundario") {
            return down ? Estilo.borde : (hovered ? Estilo.superficieSuave : Estilo.superficie)
        }
        if (variante === "sutil") {
            return down ? Estilo.borde : (hovered ? Estilo.superficie : Estilo.superficieSuave)
        }
        // "primario"
        return down ? "#1B4332" : (hovered ? "#40916C" : "#2D6A4F")
    }

    readonly property color colorBorde: {
        if (!enabled) return Estilo.borde
        if (variante === "peligro") return "#991B1B"
        if (variante === "nav") return activo ? "#D8F3DC" : "#40916C"
        if (variante === "secundario") return Estilo.bordeFuerte
        if (variante === "sutil") return Estilo.borde
        return "#1B4332"
    }

    readonly property color colorTexto: {
        if (!enabled) {
            return Estilo.textoMuted
        }
        if (variante === "primario" || variante === "peligro" || variante === "nav") {
            return "#FFFFFF"
        }
        return Estilo.texto
    }

    background: Rectangle {
        radius: Estilo.radioPequeno
        color: btn.colorFondo
        border.color: btn.colorBorde
        border.width: (btn.variante === "nav" && btn.activo) ? 2 : 1
    }

    contentItem: Text {
        text: btn.text
        font: btn.font
        color: btn.colorTexto
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}