import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Window {
    id: root
    visible: true
    width: esModoTactil ? 1024 : 1440
    height: esModoTactil ? 600 : 850
    title: "Proyecto IHM - Supervisión de Invernaderos Automatizados (Prototipo Entrega 4)"
    color: "#F3F6F4"

    // Estado global de sesión, navegación y clima exterior
    property bool sesionIniciada: false
    property string rolUsuario: "Técnico"
    property bool esModoTactil: true
    property int vistaActiva: 0
    property int invernaderoSeleccionado: 0
    property int sectorSeleccionado: 0

    property real tempExterior: 16.4
    property real humExterior: 58.0
    property bool alertaVientoLluvia: false

    // Cálculo del DPV (kPa) a partir de la temperatura y la humedad relativa
    function calcularDPV(tempC, hrPct) {
        let es = 0.61078 * Math.exp((17.27 * tempC) / (tempC + 237.3))
        let ea = es * (hrPct / 100.0)
        return Number((es - ea).toFixed(2))
    }

    property var invernaderos: [
        { id: "INV-01", nombre: "Invernadero 1 (Norte)", cultivo: "Tomate Pera", temp: 23.5, hum: 64.0, rad: 610, cenitales: true, calefaccion: false, bomba: true, sombreo: false, nebulizacion: false, modoManual: false, averiaCalefaccion: false },
        { id: "INV-02", nombre: "Invernadero 2 (Central)", cultivo: "Pimiento California", temp: 26.8, hum: 48.0, rad: 780, cenitales: true, calefaccion: false, bomba: true, sombreo: true, nebulizacion: true, modoManual: false, averiaCalefaccion: false },
        { id: "INV-03", nombre: "Invernadero 3 (Sur)", cultivo: "Pepino Holandés", temp: 19.2, hum: 72.0, rad: 490, cenitales: false, calefaccion: false, bomba: true, sombreo: false, nebulizacion: false, modoManual: false, averiaCalefaccion: false }
    ]

    property var sectores: [
        { inv: 0, nombre: "Sector 1A", cultivo: "Tomate Pera", sustrato: "Fibra de coco", pMatrico: -18.5, ce: 2.4, ph: 5.9, valvula: true, produccionAcum: 14.2 },
        { inv: 0, nombre: "Sector 1B", cultivo: "Tomate Cherry", sustrato: "Perlita", pMatrico: -21.0, ce: 2.7, ph: 6.0, valvula: false, produccionAcum: 11.8 },
        { inv: 1, nombre: "Sector 2A", cultivo: "Pimiento Rojo", sustrato: "Lana de roca", pMatrico: -15.2, ce: 2.1, ph: 5.8, valvula: true, produccionAcum: 9.5 },
        { inv: 2, nombre: "Sector 3A", cultivo: "Pepino", sustrato: "Suelo enarenado", pMatrico: -24.0, ce: 2.2, ph: 6.1, valvula: false, produccionAcum: 16.4 }
    ]

    property var alarmas: [
        { id: "AL-05", tipo: "DPV fuera de rango", gravedad: "P2", inv: "Invernadero 2", hora: "09:12", estado: "Sin reconocer", detalle: "DPV en 1.83 kPa (> 1.5 kPa). Riesgo de cierre estomático.", destinoManual: 0 }
    ]

    property var reglas: [
        { id: "R-01", nombre: "Control Helada Nocturna", variable: "Tª Interior < 4.0 °C", accion: "Activar Calefacción + Cerrar Cenitales", franja: "20:00 - 07:30", activa: true },
        { id: "R-02", nombre: "Nebulización por DPV Alto", variable: "DPV > 1.5 kPa", accion: "Activar Nebulización (15s/5m)", franja: "11:00 - 17:00", activa: true },
        { id: "R-03", nombre: "Riego Fertirrigación Coco", variable: "Potencial Mátrico < -25 kPa", accion: "Abrir Válvula Sector (CE 2.4 / pH 5.9)", franja: "07:00 - 19:00", activa: true }
    ]

    property var historico: [
        { fecha: "2026-12-15 09:12", tipo: "Alarma P2", desc: "AL-05 DPV alto detectado en INV-02", usuario: "Sistema", inv: "INV-02" },
        { fecha: "2026-12-15 08:30", tipo: "Cosecha", desc: "Registrados 3.4 kg/m² (Calidad Extra, 2% destrío)", usuario: "Agricultor", inv: "INV-01" },
        { fecha: "2026-12-14 22:15", tipo: "Control Auto", desc: "Cierre automático de ventanas cenitales", usuario: "Sistema", inv: "INV-03" }
    ]

    // Simulación de escenarios de fallo para probar las alertas
    function simularHeladaUC02() {
        let copia = invernaderos.slice()
        copia[2].temp = 3.1
        copia[2].calefaccion = false
        copia[2].averiaCalefaccion = true
        invernaderos = copia

        let listaAlarmas = alarmas.slice()
        listaAlarmas.unshift({ id: "AL-01", tipo: "Helada Crítica (< 4°C)", gravedad: "P1", inv: "Invernadero 3", hora: "Ahora", estado: "Sin reconocer", detalle: "Tª interior en 3.1 °C. Fallo de arranque automático en calefacción.", destinoManual: 0 })
        alarmas = listaAlarmas
        registrarEvento("Alarma P1", "AL-01 Helada en INV-03 (3.1 °C) - Fallo auto calefacción", "Sistema", "INV-03")
    }

    function simularVientoCritico() {
        alertaVientoLluvia = !alertaVientoLluvia
        if (alertaVientoLluvia) {
            let copia = invernaderos.slice()
            for (let i = 0; i < copia.length; i++) copia[i].cenitales = false
            invernaderos = copia
            let listaAlarmas = alarmas.slice()
            listaAlarmas.unshift({ id: "AL-04", tipo: "Viento Fuerte / Lluvia", gravedad: "P2", inv: "Global (3 Invernaderos)", hora: "Ahora", estado: "Sin reconocer", detalle: "Cierre forzoso de ventanas cenitales. Apertura manual bloqueada.", destinoManual: 0 })
            alarmas = listaAlarmas
            registrarEvento("Protección Crítica", "Cierre forzoso cenitales por viento/lluvia (AL-04)", "Sistema", "Global")
        }
    }

    function toggleActuador(idxInv, campo) {
        // Las cenitales no pueden abrirse mientras haya temporal
        if (campo === "cenitales" && alertaVientoLluvia) return
        let copia = invernaderos.slice()
        copia[idxInv][campo] = !copia[idxInv][campo]
        if (idxInv === 2 && campo === "calefaccion" && copia[2].calefaccion) {
            copia[2].temp = 6.5
            copia[2].averiaCalefaccion = false
            alarmas = alarmas.filter(a => a.id !== "AL-01")
            registrarEvento("Resolución Manual", "Calefacción activada manualmente en INV-03. AL-01 resuelta.", rolUsuario, "INV-03")
        } else {
            registrarEvento("Control Manual", "Cambio en " + campo + " (" + (copia[idxInv][campo] ? "ON" : "OFF") + ")", rolUsuario, copia[idxInv].id)
        }
        invernaderos = copia
    }

    function toggleModoManual(idxInv) {
        let copia = invernaderos.slice()
        copia[idxInv].modoManual = !copia[idxInv].modoManual
        invernaderos = copia
    }

    function reconocerAlarma(index) {
        let copia = alarmas.slice()
        copia[index].estado = "Reconocida"
        alarmas = copia
        registrarEvento("Alarma Reconocida", copia[index].id + " reconocida por " + rolUsuario, rolUsuario, copia[index].inv)
    }

    function registrarCosecha(idxSector, kgM2, calidad, destrio) {
        let copia = sectores.slice()
        copia[idxSector].produccionAcum = Number((copia[idxSector].produccionAcum + parseFloat(kgM2)).toFixed(2))
        sectores = copia
        registrarEvento("Cosecha", "Registro +" + kgM2 + " kg/m² (" + calidad + ", destrío " + destrio + "%)", rolUsuario, copia[idxSector].nombre)
    }

    function agregarRegla(nombre, variable, accion, franja) {
        let copia = reglas.slice()
        copia.push({ id: "R-0" + (copia.length + 1), nombre: nombre, variable: variable, accion: accion, franja: franja, activa: true })
        reglas = copia
        registrarEvento("Programación", "Nueva regla creada: " + nombre, rolUsuario, "Global")
    }

    function registrarEvento(tipo, desc, usuario, inv) {
        let copia = historico.slice()
        copia.unshift({ fecha: "2026-12-15 Ahora", tipo: tipo, desc: desc, usuario: usuario, inv: inv })
        historico = copia
    }

        // Interfaz principal bloqueada hasta completar el inicio de sesión
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            enabled: root.sesionIniciada

            BarraGlobal {
                Layout.fillWidth: true
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ViewPrincipales {
                    anchors.fill: parent
                    visible: root.vistaActiva === 0 || root.vistaActiva === 1
                }

                ViewGestion {
                    anchors.fill: parent
                    visible: root.vistaActiva >= 2
                }
            }
        }

        // Pantalla modal de inicio de sesión
        ViewContrasenya {
            width: root.width
            height: root.height
            z: 999
            visible: !root.sesionIniciada
            onLoginCorrecto: root.sesionIniciada = true
        }
    }
