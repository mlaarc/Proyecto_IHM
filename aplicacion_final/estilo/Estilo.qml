pragma Singleton
import QtQuick

QtObject {
    id: estilo

    // Se enlaza automáticamente desde Main.qml con simulador.esHorarioNocturno
    property bool oscuro: false

    // --- Fondos y superficies ---
    readonly property color fondo:           oscuro ? "#0F172A" : "#F0F4F1"
    readonly property color superficie:      oscuro ? "#1E293B" : "#FFFFFF"
    readonly property color superficieSuave: oscuro ? "#162032" : "#F7FAF8"
    readonly property color borde:           oscuro ? "#334155" : "#CFDAD3"
    readonly property color bordeFuerte:     oscuro ? "#475569" : "#9BB0A3"

    // --- Textos ---
    readonly property color texto:           oscuro ? "#F1F5F9" : "#1A2421"
    readonly property color textoSecundario: oscuro ? "#CBD5E1" : "#4A5D54"
    readonly property color textoMuted:      oscuro ? "#94A3B8" : "#6E8278"

    // --- Paleta principal ---
    // barraFondo mantiene la barra superior siempre oscura y elegante
    readonly property color barraFondo:      oscuro ? "#0B2219" : "#1B4332"
    readonly property color barraInfoBg:     oscuro ? "#132E24" : "#24543F"

    // En Modo Día son los colores originales; en Modo Noche se aclaran solo los textos/acentos
    readonly property color primarioOscuro:  oscuro ? "#86EFAC" : "#1B4332"
    readonly property color primario:        oscuro ? "#22C55E" : "#2D6A4F"
    readonly property color primarioHover:   oscuro ? "#4ADE80" : "#40916C"
    readonly property color primarioClaro:   oscuro ? "#BBF7D0" : "#D8F3DC"
    readonly property color primarioSuaveBg: oscuro ? "#123026" : "#E9F5EE"

    // --- Estados / Alarmas ISA-18.2 (originales en día, adaptados en noche) ---
    readonly property color p1Color:         oscuro ? "#FCA5A5" : "#C62828"
    readonly property color p1Fondo:         oscuro ? "#451A1A" : "#FDECEC"

    readonly property color p2Color:         oscuro ? "#FDBA74" : "#D97706"
    readonly property color p2Fondo:         oscuro ? "#3F2612" : "#FEF3E2"

    readonly property color p3Color:         oscuro ? "#93C5FD" : "#1D4ED8"
    readonly property color p3Fondo:         oscuro ? "#172554" : "#EFF6FF"

    readonly property color okColor:         oscuro ? "#6EE7B7" : "#15803D"
    readonly property color okFondo:         oscuro ? "#123127" : "#ECFDF3"

    readonly property color infoColor:       oscuro ? "#7DD3FC" : "#0369A1"
    readonly property color infoFondo:       oscuro ? "#132B3D" : "#E0F2FE"

    // --- Tipografía ---
    readonly property int fuenteTitulo:    20
    readonly property int fuenteSubtitulo: 16
    readonly property int fuenteKPI:       20
    readonly property int fuenteBase:      14
    readonly property int fuenteSmall:     13
    readonly property int fuenteMicro:     12

    // --- Radios y dimensiones ---
    readonly property int radioPequeno: 6
    readonly property int radioMedio:   10
    readonly property int radioGrande:  14
    readonly property int alturaBoton:  44

    // --- Helpers de gravedad ---
    function colorPorGravedad(grav) {
        if (grav === "P1") return p1Color
        if (grav === "P2") return p2Color
        return p3Color
    }
    function fondoPorGravedad(grav) {
        if (grav === "P1") return p1Fondo
        if (grav === "P2") return p2Fondo
        return p3Fondo
    }
    function iconoPorGravedad(grav) {
        if (grav === "P1") return "▲"
        if (grav === "P2") return "●"
        return "■"
    }
}
