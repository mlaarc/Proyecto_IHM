#include "simuladorinvernadero.h"
#include <cmath>
#include <QtGlobal>

SimuladorInvernadero::SimuladorInvernadero(QObject *parent)
    : QObject(parent)
{
    inicializarDatos();
    m_timer.setInterval(2000);
    connect(&m_timer, &QTimer::timeout, this, &SimuladorInvernadero::onTickSimulacion);
    m_timer.start();
}

double SimuladorInvernadero::calcularDPV(double tempC, double hrPct)
{
    const double es = 0.61078 * std::exp((17.27 * tempC) / (tempC + 237.3));
    const double ea = es * (hrPct / 100.0);
    return std::round((es - ea) * 100.0) / 100.0;
}

void SimuladorInvernadero::setActivo(bool v)
{
    if (m_activo == v) return;
    m_activo = v;
    if (m_activo) m_timer.start(); else m_timer.stop();
    emit activoCambiado();
}

void SimuladorInvernadero::setEsHorarioNocturno(bool v)
{
    if (m_esHorarioNocturno == v) return;
    m_esHorarioNocturno = v;
    emit horarioCambiado();
}

void SimuladorInvernadero::inicializarDatos()
{
    m_invernaderos.clear();

    Dominio::Invernadero inv1;
    inv1.id = QStringLiteral("INV-01");
    inv1.nombre = QStringLiteral("Invernadero 1 (Norte)");
    inv1.cultivo = QStringLiteral("Tomate");
    inv1.tempInterior = 23.2;
    inv1.humRelativa = 65.0;
    inv1.radiacion = 610.0;
    inv1.cenitales = true;
    inv1.calefaccion = false;
    inv1.bombaRiego = true;
    inv1.sombreo = false;
    inv1.nebulizacion = false;
    inv1.recirculadores = true;
    inv1.cooling = false;
    inv1.dpv = calcularDPV(inv1.tempInterior, inv1.humRelativa);
    m_invernaderos.append(inv1);

    Dominio::Invernadero inv2;
    inv2.id = QStringLiteral("INV-02");
    inv2.nombre = QStringLiteral("Invernadero 2 (Central)");
    inv2.cultivo = QStringLiteral("Pimiento");
    inv2.tempInterior = 26.8;
    inv2.humRelativa = 62.0; // Ajustado para arrancar con DPV normal (~1.34 kPa) y sin aviso
    inv2.radiacion = 780.0;
    inv2.cenitales = true;
    inv2.calefaccion = false;
    inv2.bombaRiego = true;
    inv2.sombreo = true;
    inv2.nebulizacion = false;
    inv2.recirculadores = true;
    inv2.cooling = false;
    inv2.dpv = calcularDPV(inv2.tempInterior, inv2.humRelativa);
    m_invernaderos.append(inv2);

    Dominio::Invernadero inv3;
    inv3.id = QStringLiteral("INV-03");
    inv3.nombre = QStringLiteral("Invernadero 3 (Sur)");
    inv3.cultivo = QStringLiteral("Pepino");
    inv3.tempInterior = 19.6;
    inv3.humRelativa = 71.0;
    inv3.radiacion = 490.0;
    inv3.cenitales = false;
    inv3.calefaccion = false;
    inv3.bombaRiego = true;
    inv3.sombreo = false;
    inv3.nebulizacion = false;
    inv3.recirculadores = false;
    inv3.cooling = false;
    inv3.dpv = calcularDPV(inv3.tempInterior, inv3.humRelativa);
    m_invernaderos.append(inv3);

    m_sectores.clear();
    m_sectores.append({0, 0, QStringLiteral("INV-01"), QStringLiteral("Sector 1A"), QStringLiteral("Tomate Pera"),
                       QStringLiteral("Fibra de coco"), -18.5, 2.4, 5.9, true, false, 14.2, 0, 0});
    m_sectores.append({1, 0, QStringLiteral("INV-01"), QStringLiteral("Sector 1B"), QStringLiteral("Tomate Cherry"),
                       QStringLiteral("Perlita"), -21.0, 2.7, 6.0, false, false, 11.8, 0, 1});
    m_sectores.append({2, 1, QStringLiteral("INV-02"), QStringLiteral("Sector 2A"), QStringLiteral("Pimiento Rojo"),
                       QStringLiteral("Lana de roca"), -15.2, 2.1, 5.8, true, false, 9.5, 0, 0});
    m_sectores.append({3, 1, QStringLiteral("INV-02"), QStringLiteral("Sector 2B"), QStringLiteral("Pimiento Amarillo"),
                       QStringLiteral("Fibra de coco"), -19.8, 2.3, 6.0, false, false, 8.7, 0, 1});
    m_sectores.append({4, 2, QStringLiteral("INV-03"), QStringLiteral("Sector 3A"), QStringLiteral("Pepino Holandés"),
                       QStringLiteral("Suelo enarenado"), -24.0, 2.2, 6.1, false, false, 16.4, 0, 0});
    m_sectores.append({5, 2, QStringLiteral("INV-03"), QStringLiteral("Sector 3B"), QStringLiteral("Pepino Corto"),
                       QStringLiteral("Suelo enarenado"), -22.5, 2.1, 6.0, true, false, 13.1, 0, 1});
}

void SimuladorInvernadero::actualizarDPV(int invIndex)
{
    if (invIndex < 0 || invIndex >= m_invernaderos.size()) return;
    m_invernaderos[invIndex].dpv = calcularDPV(m_invernaderos[invIndex].tempInterior, m_invernaderos[invIndex].humRelativa);
}

void SimuladorInvernadero::enviarOrdenActuador(int invIndex, const QString &actuador, bool encender)
{
    if (invIndex < 0 || invIndex >= m_invernaderos.size()) return;

    auto &inv = m_invernaderos[invIndex];

    // Protecciones críticas (Entrega 3 §4.2): prevalecen sobre el modo manual
    if (actuador == QStringLiteral("cenitales") && encender && (m_vientoCritico || m_lluviaDetectada)) {
        emit ordenActuadorConfirmada(invIndex, actuador, false, false,
                                     QStringLiteral("Bloqueado por protección crítica (viento/lluvia AL-04)."));
        return;
    }
    if (actuador == QStringLiteral("bomba") && encender && inv.averiaBomba) {
        emit ordenActuadorConfirmada(invIndex, actuador, false, false,
                                     QStringLiteral("Bloqueado por corte de seguridad (AL-02). Revisa el depósito y rearma."));
        return;
    }

    // Marcar orden enviada (pendiente de confirmación física)
    if (actuador == QStringLiteral("cenitales"))           inv.cenitalesPendiente = true;
    else if (actuador == QStringLiteral("calefaccion"))    inv.calefaccionPendiente = true;
    else if (actuador == QStringLiteral("bomba"))          inv.bombaPendiente = true;
    else if (actuador == QStringLiteral("sombreo"))        inv.sombreoPendiente = true;
    else if (actuador == QStringLiteral("nebulizacion"))   inv.nebulizacionPendiente = true;
    else if (actuador == QStringLiteral("recirculadores")) inv.recircPendiente = true;
    else if (actuador == QStringLiteral("cooling"))        inv.coolingPendiente = true;

    emit invernaderoActualizado(invIndex);

    // Simular latencia real de respuesta del actuador (600 ms) para mostrar orden enviada vs. confirmada
    QTimer::singleShot(600, this, [this, invIndex, actuador, encender]() {
        if (invIndex < 0 || invIndex >= m_invernaderos.size())
            return;
        auto &i = m_invernaderos[invIndex];

        if (actuador == QStringLiteral("cenitales")) {
            i.cenitalesPendiente = false;
            i.cenitales = encender;
        } else if (actuador == QStringLiteral("calefaccion")) {
            i.calefaccionPendiente = false;
            i.calefaccion = encender;
            if (encender) {
                i.averiaCalefaccion = false;
                if (i.tempInterior < 12.0)
                    i.tempInterior = 19.6;
                actualizarDPV(invIndex);
                emit condicionNormalizada(QStringLiteral("AL-01"), invIndex);
            }
        } else if (actuador == QStringLiteral("bomba")) {
            i.bombaPendiente = false;
            i.bombaRiego = encender;
        } else if (actuador == QStringLiteral("sombreo")) {
            i.sombreoPendiente = false;
            i.sombreo = encender;
            if (i.averiaActuador) {
                i.averiaActuador = false;
                emit condicionNormalizada(QStringLiteral("AL-03"), invIndex);
            }
        } else if (actuador == QStringLiteral("nebulizacion")) {
            i.nebulizacionPendiente = false;
            i.nebulizacion = encender;
            if (encender && i.dpv > 1.5) {
                i.humRelativa = qMin(72.0, qMax(62.0, i.humRelativa + 18.0));
                i.tempInterior = qMax(20.0, i.tempInterior - 2.8);
                actualizarDPV(invIndex);
                if (i.dpv <= 1.5)
                    emit condicionNormalizada(QStringLiteral("AL-05"), invIndex);
            }
        } else if (actuador == QStringLiteral("recirculadores")) {
            i.recircPendiente = false;
            i.recirculadores = encender;
        } else if (actuador == QStringLiteral("cooling")) {
            i.coolingPendiente = false;
            i.cooling = encender;
        }

        emit invernaderoActualizado(invIndex);
        emit ordenActuadorConfirmada(invIndex, actuador, encender, true,
                                     encender ? QStringLiteral("Confirmado: ON") : QStringLiteral("Confirmado: OFF"));
    });
}

void SimuladorInvernadero::cambiarModoManual(int invIndex, bool manual)
{
    if (invIndex < 0 || invIndex >= m_invernaderos.size()) return;
    m_invernaderos[invIndex].modoManual = manual;
    emit invernaderoActualizado(invIndex);
}

void SimuladorInvernadero::enviarOrdenValvulaSector(int sectorIndex, bool abrir)
{
    if (sectorIndex < 0 || sectorIndex >= m_sectores.size()) return;

    auto &sec = m_sectores[sectorIndex];
    sec.valvulaPendiente = true;
    emit sectorActualizado(sectorIndex);

    QTimer::singleShot(450, this, [this, sectorIndex, abrir]() {
        if (sectorIndex < 0 || sectorIndex >= m_sectores.size())
            return;
        auto &s = m_sectores[sectorIndex];
        s.valvulaPendiente = false;
        s.valvulaAbierta = abrir;
        if (abrir) {
            s.potencialMatrico = -18.5; // Vuelve al valor nominal para quitar la alerta visual
            s.ce = 2.3;
            s.ph = 5.9;
            emit condicionNormalizada(QStringLiteral("AL-06"), s.invIndex);
        }
        emit sectorActualizado(sectorIndex);
        emit ordenValvulaConfirmada(sectorIndex, abrir);
    });
}

void SimuladorInvernadero::rearmarBomba(int invIndex)
{
    if (invIndex < 0 || invIndex >= m_invernaderos.size()) return;
    auto &inv = m_invernaderos[invIndex];
    inv.averiaBomba = false;
    inv.bombaRiego = true;
    emit invernaderoActualizado(invIndex);
    emit condicionNormalizada(QStringLiteral("AL-02"), invIndex);
}

void SimuladorInvernadero::simularHeladaInv3()
{
    auto &inv = m_invernaderos[2];
    inv.tempInterior = 3.1;
    inv.calefaccion = false;
    inv.cenitales = false;
    inv.averiaCalefaccion = true;
    actualizarDPV(2);
    emit invernaderoActualizado(2);
    emit condicionCriticaDetectada(
        QStringLiteral("AL-01"), QStringLiteral("P1"), 2,
        QStringLiteral("Calefacción"),
        QStringLiteral("Temperatura interior en 3.1 °C (< 4.0 °C). Fallo de arranque automático en calefacción."),
        QStringLiteral("Riesgo inminente de helada y pérdida total de la cosecha de pepino."),
        QStringLiteral("Pasa a MODO MANUAL en Invernadero 3 y activa la calefacción; confirma el encendido."),
        false);
}

void SimuladorInvernadero::simularFalloBombaInv1()
{
    auto &inv = m_invernaderos[0];
    inv.bombaRiego = false;
    inv.averiaBomba = true;
    emit invernaderoActualizado(0);
    emit condicionCriticaDetectada(
        QStringLiteral("AL-02"), QStringLiteral("P1"), 0,
        QStringLiteral("Bomba de riego"),
        QStringLiteral("Caída brusca de presión / nivel mínimo en balsa de riego."),
        QStringLiteral("Riesgo de quemar la bomba en seco y desabastecimiento hídrico."),
        QStringLiteral("Corte de seguridad activo. Revisa físicamente depósito y filtros antes de rearmar."),
        true);
}

void SimuladorInvernadero::simularFalloActuadorInv2()
{
    auto &inv = m_invernaderos[1];
    inv.averiaActuador = true;
    emit invernaderoActualizado(1);
    emit condicionCriticaDetectada(
        QStringLiteral("AL-03"), QStringLiteral("P2"), 1,
        QStringLiteral("Malla de sombreo"),
        QStringLiteral("El motor de la malla de sombreo no devuelve señal de final de carrera."),
        QStringLiteral("Posible exceso de radiación y estrés térmico al mediodía."),
        QStringLiteral("Pasa a MODO MANUAL en Invernadero 2 y activa la malla de sombreo para normalizar."),
        false);
}

void SimuladorInvernadero::toggleVientoLluvia()
{
    const bool activar = !(m_vientoCritico || m_lluviaDetectada);
    m_vientoCritico = activar;
    m_lluviaDetectada = activar;
    m_velocidadViento = activar ? 54.0 : 12.0;
    m_precipitacion = activar ? 14.5 : 0.0;
    emit climaExteriorCambiado();

    if (activar) {
        for (int i = 0; i < m_invernaderos.size(); ++i) {
            m_invernaderos[i].cenitales = false;
            m_invernaderos[i].cenitalesPendiente = false;
            emit invernaderoActualizado(i);
        }
        emit condicionCriticaDetectada(
            QStringLiteral("AL-04"), QStringLiteral("P2"), 0,
            QStringLiteral("Ventanas cenitales (Global)"),
            QStringLiteral("Viento fuerte (54 km/h) y precipitación detectada (14.5 mm/h)."),
            QStringLiteral("Riesgo estructural y de entrada de lluvia en los 3 invernaderos."),
            QStringLiteral("Cierre forzoso automático activo. Apertura manual bloqueada hasta fin del temporal."),
            false);
    } else {
        emit condicionNormalizada(QStringLiteral("AL-04"), 0);
        emit avisoSimulacion(QStringLiteral("Temporal desactivado. Apertura de cenitales desbloqueada."));
    }
}

void SimuladorInvernadero::simularDPVAltoInv2()
{
    auto &inv = m_invernaderos[1];
    inv.tempInterior = 29.4;
    inv.humRelativa = 42.0;
    actualizarDPV(1);
    emit invernaderoActualizado(1);
    emit condicionCriticaDetectada(
        QStringLiteral("AL-05"), QStringLiteral("P2"), 1,
        QStringLiteral("Clima / Nebulización"),
        QStringLiteral("DPV elevado (%1 kPa > 1.50 kPa) por calor y baja humedad.").arg(inv.dpv, 0, 'f', 2),
        QStringLiteral("Riesgo de cierre estomático y freno en el crecimiento del pimiento."),
        QStringLiteral("Activa la nebulización (fog) en Invernadero 2 o revisa la franja de programación."),
        false);
}

void SimuladorInvernadero::simularFalloRiegoSector1A()
{
    auto &sec = m_sectores[0];
    sec.potencialMatrico = -36.5;
    sec.ce = 3.5;
    sec.ph = 6.9;
    sec.valvulaAbierta = false;
    emit sectorActualizado(0);
    emit condicionCriticaDetectada(
        QStringLiteral("AL-06"), QStringLiteral("P2"), 0,
        QStringLiteral("Fertirrigación Sector 1A"),
        QStringLiteral("Potencial mátrico crítico (-36.5 kPa), CE 3.5 dS/m y pH 6.9 fuera de consigna."),
        QStringLiteral("Estrés hídrico y salinización del sustrato de fibra de coco."),
        QStringLiteral("Revisa electroválvula, inyectores y sondas en Sector 1A; abre riego manual si procede."),
        false);
}

void SimuladorInvernadero::simularFalloSensorInv3()
{
    auto &inv = m_invernaderos[2];
    inv.sensorSinDatos = true;
    inv.segundosSinLectura = 7;
    emit invernaderoActualizado(2);
    const QString grav = m_esHorarioNocturno ? QStringLiteral("P1") : QStringLiteral("P3");
    emit condicionCriticaDetectada(
        QStringLiteral("AL-07"), grav, 2,
        QStringLiteral("Sonda Tª / HR"),
        QStringLiteral("Sin lectura de la sonda interior durante más de 5 segundos."),
        m_esHorarioNocturno
            ? QStringLiteral("Pérdida de vigilancia térmica en horario nocturno.")
            : QStringLiteral("Supervisión degradada en Invernadero 3 (modo seguro activo)."),
        QStringLiteral("Inspecciona el cableado/alimentación de la sonda en Invernadero 3."),
        false);
}

void SimuladorInvernadero::restablecerTodoNormal()
{
    m_vientoCritico = false;
    m_lluviaDetectada = false;
    m_velocidadViento = 12.0;
    m_precipitacion = 0.0;
    m_tempExterior = 16.4;
    m_humExterior = 58.0;
    emit climaExteriorCambiado();

    inicializarDatos();
    for (int i = 0; i < m_invernaderos.size(); ++i)
        emit invernaderoActualizado(i);
    for (int i = 0; i < m_sectores.size(); ++i)
        emit sectorActualizado(i);

    for (const QString &id : {QStringLiteral("AL-01"), QStringLiteral("AL-02"), QStringLiteral("AL-03"),
                              QStringLiteral("AL-04"), QStringLiteral("AL-05"), QStringLiteral("AL-06"),
                              QStringLiteral("AL-07")}) {
        emit condicionNormalizada(id, -1);
    }
    emit avisoSimulacion(QStringLiteral("Sistema restablecido a condiciones nominales."));
}

void SimuladorInvernadero::onTickSimulacion()
{
    m_tickCount++;
    // Pequeña variación realista para confirmar que la telemetría está viva (RF-01 < 2 s)
    const double delta = (m_tickCount % 2 == 0) ? 0.1 : -0.1;
    for (int i = 0; i < m_invernaderos.size(); ++i) {
        auto &inv = m_invernaderos[i];
        if (inv.sensorSinDatos) {
            inv.segundosSinLectura += 2;
            emit invernaderoActualizado(i);
            continue;
        }
        if (inv.calefaccion && inv.tempInterior < 22.0) {
            inv.tempInterior = std::round((inv.tempInterior + 0.3) * 10.0) / 10.0;
        } else if (inv.averiaCalefaccion) {
            inv.tempInterior = qMax(1.8, std::round((inv.tempInterior - 0.1) * 10.0) / 10.0);
        } else {
            inv.tempInterior = std::round((inv.tempInterior + ((i % 2 == 0) ? delta : -delta)) * 10.0) / 10.0;
        }
        if (inv.nebulizacion) {
            inv.humRelativa = qMin(80.0, std::round((inv.humRelativa + 0.2) * 10.0) / 10.0);
        }
        actualizarDPV(i);
        emit invernaderoActualizado(i);
    }
}
