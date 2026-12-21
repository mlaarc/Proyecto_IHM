#include "controladorapp.h"
#include <QDateTime>
#include <QDate>
#include <QTime>
#include <QFile>
#include <QTextStream>
#include <QStandardPaths>
#include <QDir>
#include <QRegularExpression>
#include <cmath>
#include <iostream>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

ControladorApp::ControladorApp(SimuladorInvernadero *sim,
                               BaseDatos *bd,
                               ControlAcceso *acceso,
                               InvernaderoModel *invModel,
                               SectorModel *secModel,
                               AlarmaModel *alModel,
                               ReglaModel *regModel,
                               CosechaModel *cosModel,
                               HistoricoTableModel *histModel,
                               QObject *parent)
    : QObject(parent),
    m_sim(sim),
    m_bd(bd),
    m_acceso(acceso),
    m_invModel(invModel),
    m_secModel(secModel),
    m_alModel(alModel),
    m_regModel(regModel),
    m_cosModel(cosModel),
    m_histModel(histModel)
{
    m_horaActual = QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss"));

    connect(&m_timerReloj, &QTimer::timeout, this, &ControladorApp::onTickReloj);
    m_timerReloj.start(1000);

    m_timerToast.setSingleShot(true);
    m_timerToast.setInterval(4000);
    connect(&m_timerToast, &QTimer::timeout, this, [this]() {
        m_toastMensaje.clear();
        emit toastCambiado();
    });

    m_timerBeep.setInterval(4500);
    connect(&m_timerBeep, &QTimer::timeout, this, [this]() {
        if (hayCritica() && !m_alarmaSilenciada && m_alModel->sinReconocer() > 0)
            emitirPitidoAlarma();
    });
    m_timerBeep.start();

    connect(m_sim, &SimuladorInvernadero::invernaderoActualizado, this, &ControladorApp::onInvernaderoActualizado);
    connect(m_sim, &SimuladorInvernadero::sectorActualizado, this, &ControladorApp::onSectorActualizado);
    connect(m_sim, &SimuladorInvernadero::ordenActuadorConfirmada, this, &ControladorApp::onOrdenConfirmada);
    connect(m_sim, &SimuladorInvernadero::ordenValvulaConfirmada, this, &ControladorApp::onOrdenValvulaConfirmada);
    connect(m_sim, &SimuladorInvernadero::condicionCriticaDetectada, this, &ControladorApp::onCondicionCritica);
    connect(m_sim, &SimuladorInvernadero::condicionNormalizada, this, &ControladorApp::onCondicionNormalizada);
    connect(m_sim, &SimuladorInvernadero::avisoSimulacion, this, [this](const QString &msg) {
        mostrarToast(msg, false);
    });
    connect(m_acceso, &ControlAcceso::eventoAcceso, this, &ControladorApp::onEventoAcceso);
    connect(m_alModel, &AlarmaModel::conteoCambiado, this, &ControladorApp::alertaGlobalCambiada);
}

void ControladorApp::inicializar()
{
    m_invModel->setInvernaderos(m_sim->invernaderos());
    m_secModel->setSectores(m_sim->sectores());

    if (m_bd->operativa()) {
        m_histModel->setRegistros(m_bd->cargarHistorico());
        m_cosModel->setCosechas(m_bd->cargarCosechas());
        m_regModel->setReglas(m_bd->cargarReglas());
        const auto listaCons = m_bd->cargarConsignas();
        for (const auto &c : listaCons)
            m_consignas.insert(c.cultivo, c);
    }

    // Emite la alarma AL-05 solo si el DPV inicial del invernadero 2 supera 1.50 kPa
    const double dpvInv2 = m_sim->invernaderos().at(1).dpv;
    if (dpvInv2 > 1.50) {
        onCondicionCritica(
            QStringLiteral("AL-05"), QStringLiteral("P2"), 1,
            QStringLiteral("Clima / Nebulización"),
            QStringLiteral("DPV elevado (%1 kPa > 1.50 kPa) en Invernadero 2.").arg(dpvInv2, 0, 'f', 2),
            QStringLiteral("Riesgo de cierre estomático y freno en el crecimiento del pimiento."),
            QStringLiteral("Activa la nebulización (fog) en INV-02 o revisa las consignas de DPV."),
            false);
    }

    generarSeriesIniciales();
}

void ControladorApp::generarSeriesIniciales()
{
    m_series24h.clear();
    // 12 puntos representando las últimas 24 h (cada 2 h) por invernadero
    const QStringList horas = {
        QStringLiteral("00:00"), QStringLiteral("02:00"), QStringLiteral("04:00"),
        QStringLiteral("06:00"), QStringLiteral("08:00"), QStringLiteral("10:00"),
        QStringLiteral("12:00"), QStringLiteral("14:00"), QStringLiteral("16:00"),
        QStringLiteral("18:00"), QStringLiteral("20:00"), QStringLiteral("22:00")
    };
    const double perfilT[12]   = {14.2, 13.5, 13.1, 14.0, 17.6, 21.8, 25.4, 26.8, 24.9, 21.0, 17.5, 15.6};
    const double perfilHR[12]  = {76.0, 79.0, 81.0, 77.0, 68.0, 58.0, 49.0, 46.0, 51.0, 62.0, 70.0, 74.0};
    const double perfilRad[12] = {0, 0, 0, 40, 290, 580, 790, 820, 610, 210, 10, 0};

    for (int inv = 0; inv < 3; ++inv) {
        const double offsetT = (inv == 1) ? 1.8 : (inv == 2 ? -2.2 : 0.0);
        const double offsetHR = (inv == 1) ? -5.0 : (inv == 2 ? 6.0 : 0.0);
        for (int h = 0; h < horas.size(); ++h) {
            const double t = std::round((perfilT[h] + offsetT) * 10.0) / 10.0;
            const double hr = qBound(30.0, perfilHR[h] + offsetHR, 92.0);
            const double dpv = SimuladorInvernadero::calcularDPV(t, hr);
            Dominio::MuestraTendencia m;
            m.etiquetaHora = horas[h];
            m.invIndex = inv;
            m.temp = t;
            m.hum = hr;
            m.dpv = dpv;
            m.rad = perfilRad[h];
            m.cenitalesAct = (h >= 5 && h <= 8);
            m.calefaccionAct = (h <= 3);
            m.riegoAct = (h == 4 || h == 7 || h == 9);
            m_series24h.append(m);
        }
    }
}

bool ControladorApp::hayCritica() const
{
    return m_alModel->criticasActivas() > 0;
}

QString ControladorApp::bannerCriticaTexto() const
{
    const auto crit = m_alModel->primeraCritica();
    if (crit.isEmpty())
        return {};
    return QStringLiteral("%1 (%2) — %3: %4")
        .arg(crit.value(QStringLiteral("alId")).toString(),
             crit.value(QStringLiteral("tipo")).toString(),
             crit.value(QStringLiteral("invernadero")).toString(),
             crit.value(QStringLiteral("causa")).toString());
}

void ControladorApp::setVistaActiva(int v)
{
    if (m_vistaActiva == v)
        return;
    // El perfil Agricultor no tiene acceso a la pestaña de programación y consignas
    if (v == 4 && !m_acceso->esTecnico()) {
        mostrarToast(QStringLiteral("Acceso restringido: solo el perfil Técnico puede editar Programación y Consignas."), true);
        return;
    }
    m_vistaActiva = v;
    emit vistaActivaCambiada();
}

void ControladorApp::setEsModoTactil(bool v)
{
    if (m_esModoTactil == v)
        return;
    m_esModoTactil = v;
    emit modoTactilCambiado();
}

void ControladorApp::setInvernaderoSeleccionado(int idx)
{
    if (m_invSeleccionado == idx)
        return;
    m_invSeleccionado = idx;
    emit seleccionCambiada();
}

void ControladorApp::setSectorSeleccionado(int idx)
{
    if (m_sectorSeleccionado == idx)
        return;
    m_sectorSeleccionado = idx;
    emit seleccionCambiada();
}

void ControladorApp::emitirPitidoAlarma()
{
#ifdef Q_OS_WIN
    MessageBeep(MB_ICONWARNING);
#else
    std::cout << '\a' << std::flush;
#endif
}

void ControladorApp::mostrarToast(const QString &mensaje, bool esError)
{
    m_toastMensaje = mensaje;
    m_toastEsError = esError;
    emit toastCambiado();
    m_timerToast.start();
}

void ControladorApp::registrarEvento(const QString &tipo, const QString &descripcion, const QString &ubicacion, const QString &usuario)
{
    Dominio::RegistroHistorico r;
    r.fechaHora = QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd HH:mm"));
    r.tipo = tipo;
    r.descripcion = descripcion;
    r.ubicacion = ubicacion;
    r.usuario = usuario.isEmpty()
                    ? (m_acceso->usuarioActual().isEmpty() ? QStringLiteral("Sistema") : m_acceso->usuarioActual())
                    : usuario;
    if (m_bd->operativa())
        m_bd->insertarHistorico(r);
    m_histModel->agregarAlInicio(r);
}

void ControladorApp::toggleActuador(int invIndex, const QString &actuador)
{
    const auto &lista = m_sim->invernaderos();
    if (invIndex < 0 || invIndex >= lista.size())
        return;
    const auto &inv = lista.at(invIndex);

    if (!inv.modoManual) {
        mostrarToast(QStringLiteral("Activa el MODO MANUAL en %1 antes de accionar equipos.").arg(inv.id), true);
        return;
    }

    bool actual = false;
    if (actuador == QStringLiteral("cenitales")) actual = inv.cenitales;
    else if (actuador == QStringLiteral("calefaccion")) actual = inv.calefaccion;
    else if (actuador == QStringLiteral("bomba")) actual = inv.bombaRiego;
    else if (actuador == QStringLiteral("sombreo")) actual = inv.sombreo;
    else if (actuador == QStringLiteral("nebulizacion")) actual = inv.nebulizacion;
    else if (actuador == QStringLiteral("recirculadores")) actual = inv.recirculadores;
    else if (actuador == QStringLiteral("cooling")) actual = inv.cooling;

    const bool nuevoEstado = !actual;
    mostrarToast(QStringLiteral("Orden enviada a %1 (%2 → %3). Esperando confirmación...").arg(inv.id, actuador, nuevoEstado ? QStringLiteral("ON") : QStringLiteral("OFF")), false);
    m_sim->enviarOrdenActuador(invIndex, actuador, nuevoEstado);
}

void ControladorApp::setModoManual(int invIndex, bool manual)
{
    const auto &lista = m_sim->invernaderos();
    if (invIndex < 0 || invIndex >= lista.size())
        return;
    m_sim->cambiarModoManual(invIndex, manual);
    registrarEvento(QStringLiteral("Control Manual"),
                    QStringLiteral("Cambio de modo a %1 en %2").arg(manual ? QStringLiteral("MANUAL") : QStringLiteral("AUTOMÁTICO"), lista[invIndex].nombre),
                    lista[invIndex].id);
    mostrarToast(QStringLiteral("%1 en modo %2.").arg(lista[invIndex].id, manual ? QStringLiteral("MANUAL") : QStringLiteral("AUTOMÁTICO")), false);
}

void ControladorApp::toggleValvulaSector(int sectorIndex)
{
    const auto &lista = m_sim->sectores();
    if (sectorIndex < 0 || sectorIndex >= lista.size())
        return;
    const auto &sec = lista.at(sectorIndex);
    const bool abrir = !sec.valvulaAbierta;
    mostrarToast(QStringLiteral("Orden enviada a válvula %1 (%2)...").arg(sec.nombre, abrir ? QStringLiteral("ABRIR") : QStringLiteral("CERRAR")), false);
    m_sim->enviarOrdenValvulaSector(sectorIndex, abrir);
}

void ControladorApp::reconocerAlarma(int row)
{
    Dominio::Alarma al;
    if (m_alModel->reconocer(row, &al)) {
        m_alarmaSilenciada = (m_alModel->sinReconocer() == 0);
        emit alertaGlobalCambiada();
        registrarEvento(QStringLiteral("Alarma %1").arg(al.gravedad),
                        QStringLiteral("%1 reconocida por %2 (sigue activa hasta resolverse la causa)").arg(al.id, m_acceso->usuarioActual()),
                        al.invId);
        mostrarToast(QStringLiteral("Alarma %1 reconocida. Permanecerá visible hasta resolver el problema.").arg(al.id), false);
    }
}

void ControladorApp::confirmarRearmeBomba(int invIndex, bool depositoOk, bool filtrosOk)
{
    if (!depositoOk || !filtrosOk) {
        mostrarToast(QStringLiteral("Confirma la revisión física de depósito y filtros antes de rearmar la bomba."), true);
        return;
    }
    m_sim->rearmarBomba(invIndex);
    registrarEvento(QStringLiteral("Seguridad"),
                    QStringLiteral("Rearme manual de bomba confirmado tras revisión de depósito y filtros"),
                    QStringLiteral("INV-0%1").arg(invIndex + 1));
    mostrarToast(QStringLiteral("Bomba rearmada correctamente. AL-02 resuelta."), false);
}

void ControladorApp::silenciarAlarma()
{
    m_alarmaSilenciada = !m_alarmaSilenciada;
    emit alertaGlobalCambiada();
}

    // Validación de campos para registro de cosecha
    QString ControladorApp::validarCosecha(const QString &kgTexto, const QString &destrioTexto, const QString &fecha) const
{
    bool okKg = false;
    const double kg = kgTexto.trimmed().replace(',', '.').toDouble(&okKg);
    if (kgTexto.trimmed().isEmpty() || !okKg || kg <= 0.0 || kg > 100.0)
        return QStringLiteral("Introduce un rendimiento válido entre 0.1 y 100 kg/m².");

    if (!destrioTexto.trimmed().isEmpty()) {
        bool okD = false;
        const double d = destrioTexto.trimmed().replace(',', '.').toDouble(&okD);
        if (!okD || d < 0.0 || d > 100.0)
            return QStringLiteral("El porcentaje de destrío debe estar entre 0 y 100%.");
    }

    const QDate dt = QDate::fromString(fecha.trimmed(), QStringLiteral("yyyy-MM-dd"));
    if (!dt.isValid())
        return QStringLiteral("Formato de fecha inválido. Usa AAAA-MM-DD (ej. 2026-12-21).");
    return {};
}

bool ControladorApp::registrarCosecha(int sectorIndex, const QString &kgTexto, const QString &calidad,
                                      const QString &destrioTexto, const QString &fecha)
{
    const QString err = validarCosecha(kgTexto, destrioTexto, fecha);
    if (!err.isEmpty()) {
        mostrarToast(err, true);
        return false;
    }
    const auto &lista = m_sim->sectores();
    if (sectorIndex < 0 || sectorIndex >= lista.size())
        return false;

    const double kg = kgTexto.trimmed().replace(',', '.').toDouble();
    const double d = destrioTexto.trimmed().isEmpty() ? 0.0 : destrioTexto.trimmed().replace(',', '.').toDouble();

    Dominio::RegistroCosecha c;
    c.fecha = fecha.trimmed();
    c.sectorIndex = sectorIndex;
    c.sectorNombre = lista[sectorIndex].nombre;
    c.cultivo = lista[sectorIndex].cultivo;
    c.kgM2 = kg;
    c.calidad = calidad;
    c.destrioPct = d;
    c.usuario = m_acceso->usuarioActual().isEmpty() ? QStringLiteral("Agricultor") : m_acceso->usuarioActual();

    if (m_bd->operativa())
        m_bd->insertarCosecha(c);
    m_cosModel->agregarAlInicio(c);
    m_secModel->sumarProduccion(sectorIndex, kg);

    registrarEvento(QStringLiteral("Cosecha"),
                    QStringLiteral("Registrados +%1 kg/m² (%2, destrío %3%)").arg(kg, 0, 'f', 1).arg(calidad).arg(d, 0, 'f', 1),
                    c.sectorNombre);
    mostrarToast(QStringLiteral("Cosecha guardada en SQLite (%1: +%2 kg/m²).").arg(c.sectorNombre).arg(kg, 0, 'f', 1), false);
    return true;
}

QString ControladorApp::unidadPorVariable(const QString &variable) const
{
    if (variable.contains(QStringLiteral("Tª"))) return QStringLiteral("°C");
    if (variable.contains(QStringLiteral("DPV"))) return QStringLiteral("kPa");
    if (variable.contains(QStringLiteral("Potencial"))) return QStringLiteral("kPa");
    if (variable.contains(QStringLiteral("Radiación"))) return QStringLiteral("W/m²");
    return {};
}

bool ControladorApp::esFranjaValida(const QString &inicio, const QString &fin) const
{
    const QTime tIni = QTime::fromString(inicio.trimmed(), QStringLiteral("HH:mm"));
    const QTime tFin = QTime::fromString(fin.trimmed(), QStringLiteral("HH:mm"));
    return tIni.isValid() && tFin.isValid() && tIni != tFin;
}

QString ControladorApp::validarRegla(const QString &nombre, const QString &variable, const QString &umbralTexto,
                                     const QString &accion, const QString &franjaInicio, const QString &franjaFin,
                                     int editarRow) const
{
    if (nombre.trimmed().length() < 3)
        return QStringLiteral("El nombre de la regla debe tener al menos 3 caracteres.");
    if (accion.trimmed().length() < 3)
        return QStringLiteral("Indica la acción asociada (ej. Abrir cenitales o Activar nebulización).");

    bool okU = false;
    const double u = umbralTexto.trimmed().replace(',', '.').toDouble(&okU);
    if (!okU)
        return QStringLiteral("El umbral debe ser un valor numérico válido.");

    if (variable.contains(QStringLiteral("Tª")) && (u < -5.0 || u > 50.0))
        return QStringLiteral("Umbral de temperatura fuera de rango (-5 a 50 °C).");
    if (variable.contains(QStringLiteral("DPV")) && (u < 0.1 || u > 5.0))
        return QStringLiteral("Umbral de DPV fuera de rango (0.1 a 5.0 kPa).");
    if (variable.contains(QStringLiteral("Potencial")) && (u < -100.0 || u > 0.0))
        return QStringLiteral("Potencial mátrico fuera de rango (-100 a 0 kPa).");
    if (variable.contains(QStringLiteral("Radiación")) && (u < 0.0 || u > 1500.0))
        return QStringLiteral("Radiación fuera de rango (0 a 1500 W/m²).");

    if (!esFranjaValida(franjaInicio, franjaFin))
        return QStringLiteral("Usa formato HH:mm distinto para inicio y fin (ej. 12:00 y 16:30).");

    // Evita guardar dos reglas distintas con el mismo nombre
    const auto &lista = m_regModel->items();
    for (int i = 0; i < lista.size(); ++i) {
        if (i == editarRow) continue;
        if (lista[i].nombre.compare(nombre.trimmed(), Qt::CaseInsensitive) == 0)
            return QStringLiteral("Ya existe otra regla llamada '%1'. Elige un nombre diferente.").arg(nombre.trimmed());
    }
    return {};
}

bool ControladorApp::guardarRegla(int editarRow, const QString &nombre, const QString &invernadero,
                                  const QString &variable, const QString &operador, const QString &umbralTexto,
                                  const QString &accion, const QString &franjaInicio, const QString &franjaFin,
                                  bool soloSinViento, bool activa)
{
    if (!m_acceso->esTecnico()) {
        mostrarToast(QStringLiteral("Solo el perfil Técnico puede crear o modificar reglas."), true);
        return false;
    }
    const QString err = validarRegla(nombre, variable, umbralTexto, accion, franjaInicio, franjaFin, editarRow);
    if (!err.isEmpty()) {
        mostrarToast(err, true);
        return false;
    }

    Dominio::Regla r;
    r.nombre = nombre.trimmed();
    r.invernadero = invernadero;
    r.variable = variable;
    r.operador = operador;
    r.umbral = umbralTexto.trimmed().replace(',', '.').toDouble();
    r.unidad = unidadPorVariable(variable);
    r.accion = accion.trimmed();
    r.franjaInicio = franjaInicio.trimmed();
    r.franjaFin = franjaFin.trimmed();
    r.soloSinViento = soloSinViento;
    r.activa = activa;

    if (editarRow >= 0 && editarRow < m_regModel->items().size()) {
        r.id = m_regModel->items().at(editarRow).id;
        r.codigo = m_regModel->items().at(editarRow).codigo;
        if (m_bd->operativa())
            m_bd->actualizarRegla(r);
        m_regModel->actualizar(editarRow, r);
        registrarEvento(QStringLiteral("Programación"),
                        QStringLiteral("Regla modificada: %1 (%2 %3 %4 %5)").arg(r.nombre, r.variable, r.operador).arg(r.umbral).arg(r.unidad),
                        r.invernadero);
        mostrarToast(QStringLiteral("Regla '%1' actualizada correctamente.").arg(r.codigo), false);
    } else {
        r.codigo = QStringLiteral("R-0%1").arg(m_regModel->rowCount() + 1);
        if (m_bd->operativa())
            m_bd->insertarRegla(r);
        m_regModel->agregar(r);
        registrarEvento(QStringLiteral("Programación"),
                        QStringLiteral("Nueva regla creada: %1 (%2 - %3)").arg(r.nombre, r.franjaInicio, r.franjaFin),
                        r.invernadero);
        mostrarToast(QStringLiteral("Nueva regla '%1' guardada en SQLite.").arg(r.codigo), false);
    }
    return true;
}

void ControladorApp::toggleReglaActiva(int row, bool activa)
{
    if (!m_acceso->esTecnico()) {
        mostrarToast(QStringLiteral("Solo el perfil Técnico puede activar/desactivar reglas."), true);
        return;
    }
    if (row < 0 || row >= m_regModel->items().size())
        return;
    Dominio::Regla r = m_regModel->items().at(row);
    r.activa = activa;
    if (m_bd->operativa())
        m_bd->actualizarRegla(r);
    m_regModel->actualizar(row, r);
    registrarEvento(QStringLiteral("Programación"),
                    QStringLiteral("Regla %1 %2").arg(r.codigo, activa ? QStringLiteral("ACTIVADA") : QStringLiteral("DESACTIVADA")),
                    r.invernadero);
}

void ControladorApp::eliminarRegla(int row)
{
    if (!m_acceso->esTecnico()) {
        mostrarToast(QStringLiteral("Solo el perfil Técnico puede eliminar reglas."), true);
        return;
    }
    if (row < 0 || row >= m_regModel->items().size())
        return;
    const auto r = m_regModel->items().at(row);
    if (m_bd->operativa())
        m_bd->eliminarRegla(r.id);
    m_regModel->eliminar(row);
    registrarEvento(QStringLiteral("Programación"),
                    QStringLiteral("Regla eliminada: %1 (%2)").arg(r.codigo, r.nombre),
                    r.invernadero);
    mostrarToast(QStringLiteral("Regla %1 eliminada.").arg(r.codigo), false);
}

QVariantMap ControladorApp::obtenerConsigna(const QString &cultivo) const
{
    if (!m_consignas.contains(cultivo))
        return {};
    const auto &c = m_consignas[cultivo];
    return {
        {QStringLiteral("cultivo"), c.cultivo},
        {QStringLiteral("tempDiaMin"), c.tempDiaMin},
        {QStringLiteral("tempDiaMax"), c.tempDiaMax},
        {QStringLiteral("tempNocheMin"), c.tempNocheMin},
        {QStringLiteral("tempNocheMax"), c.tempNocheMax},
        {QStringLiteral("dpvMin"), c.dpvMin},
        {QStringLiteral("dpvMax"), c.dpvMax},
        {QStringLiteral("capCampo"), c.capacidadCampo},
        {QStringLiteral("ptoMarchitez"), c.puntoMarchitez},
        {QStringLiteral("ceMin"), c.ceMin},
        {QStringLiteral("ceMax"), c.ceMax},
        {QStringLiteral("phMin"), c.phMin},
        {QStringLiteral("phMax"), c.phMax}
    };
}

QString ControladorApp::validarConsigna(double tDiaMin, double tDiaMax, double tNocheMin, double tNocheMax,
                                        double dpvMin, double dpvMax, double ceMin, double ceMax,
                                        double phMin, double phMax) const
{
    if (tDiaMin >= tDiaMax) return QStringLiteral("En consigna diurna, la Tª mínima debe ser menor que la máxima.");
    if (tNocheMin >= tNocheMax) return QStringLiteral("En consigna nocturna, la Tª mínima debe ser menor que la máxima.");
    if (tDiaMin < 5 || tDiaMax > 45 || tNocheMin < 2 || tNocheMax > 35)
        return QStringLiteral("Temperaturas fuera de rango agronómico (Día 5–45 °C, Noche 2–35 °C).");
    if (dpvMin >= dpvMax || dpvMin < 0.1 || dpvMax > 4.0)
        return QStringLiteral("El rango DPV debe cumplir 0.1 ≤ mín < máx ≤ 4.0 kPa.");
    if (ceMin >= ceMax || ceMin < 0.2 || ceMax > 6.0)
        return QStringLiteral("La CE debe cumplir 0.2 ≤ mín < máx ≤ 6.0 dS/m.");
    if (phMin >= phMax || phMin < 4.0 || phMax > 8.5)
        return QStringLiteral("El pH debe cumplir 4.0 ≤ mín < máx ≤ 8.5.");
    return {};
}

bool ControladorApp::guardarConsigna(const QString &cultivo, double tDiaMin, double tDiaMax,
                                     double tNocheMin, double tNocheMax, double dpvMin, double dpvMax,
                                     double capCampo, double ptoMarchitez, double ceMin, double ceMax,
                                     double phMin, double phMax)
{
    if (!m_acceso->esTecnico()) {
        mostrarToast(QStringLiteral("Solo el perfil Técnico puede editar consignas por cultivo."), true);
        return false;
    }
    const QString err = validarConsigna(tDiaMin, tDiaMax, tNocheMin, tNocheMax, dpvMin, dpvMax, ceMin, ceMax, phMin, phMax);
    if (!err.isEmpty()) {
        mostrarToast(err, true);
        return false;
    }
    Dominio::ConsignaCultivo c{cultivo, tDiaMin, tDiaMax, tNocheMin, tNocheMax, dpvMin, dpvMax,
                               capCampo, ptoMarchitez, ceMin, ceMax, phMin, phMax};
    m_consignas.insert(cultivo, c);
    if (m_bd->operativa())
        m_bd->guardarConsigna(c);
    registrarEvento(QStringLiteral("Programación"),
                    QStringLiteral("Consignas actualizadas para %1 (Día %2-%3°C, Noche %4-%5°C, DPV %6-%7 kPa)")
                        .arg(cultivo).arg(tDiaMin).arg(tDiaMax).arg(tNocheMin).arg(tNocheMax).arg(dpvMin).arg(dpvMax),
                    cultivo);
    emit consignasCambiadas();
    mostrarToast(QStringLiteral("Consignas de %1 guardadas correctamente.").arg(cultivo), false);
    return true;
}

QVariantList ControladorApp::obtenerSerieTendencia(int invIndex, const QString &rango) const
{
    QVariantList out;
    if (rango == QStringLiteral("Sin datos (demo)"))
        return out;

    const bool ultimaSemana = (rango == QStringLiteral("Última semana"));
    const int stride = (rango == QStringLiteral("Últimas 6 h")) ? 1 : 1;
    Q_UNUSED(stride);

    QVector<Dominio::MuestraTendencia> filtradas;
    for (const auto &m : m_series24h) {
        if (m.invIndex == invIndex)
            filtradas.append(m);
    }

    int startIdx = (rango == QStringLiteral("Últimas 6 h")) ? qMax(0, filtradas.size() - 4) : 0;
    for (int i = startIdx; i < filtradas.size(); ++i) {
        const auto &m = filtradas.at(i);
        const double factor = ultimaSemana ? ((i % 2 == 0) ? 0.6 : -0.4) : 0.0;
        const QString label = ultimaSemana ? QStringLiteral("D%1").arg(i + 1) : m.etiquetaHora;
        out.append(QVariantMap{
            {QStringLiteral("hora"), label},
            {QStringLiteral("temp"), std::round((m.temp + factor) * 10.0) / 10.0},
            {QStringLiteral("hum"), qBound(30.0, m.hum - factor * 2.0, 92.0)},
            {QStringLiteral("dpv"), std::max(0.2, std::round((m.dpv + factor * 0.12) * 100.0) / 100.0)},
            {QStringLiteral("rad"), m.rad},
            {QStringLiteral("cenitales"), m.cenitalesAct},
            {QStringLiteral("calefaccion"), m.calefaccionAct},
            {QStringLiteral("riego"), m.riegoAct}
        });
    }
    return out;
}

QString ControladorApp::exportarHistoricoCSV()
{
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (dir.isEmpty())
        dir = QDir::currentPath();
    const QString ruta = dir + QStringLiteral("/historico_invernaderos_%1.csv")
                                   .arg(QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_HHmmss")));

    QFile file(ruta);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        mostrarToast(QStringLiteral("No se pudo escribir el CSV en: %1").arg(ruta), true);
        return {};
    }
    QTextStream out(&file);
    out << "FechaHora;Tipo;Descripcion;Ubicacion;Usuario\n";
    for (const auto &r : m_histModel->items()) {
        out << r.fechaHora << ';' << r.tipo << ';'
            << QString(r.descripcion).replace(';', ',') << ';'
            << r.ubicacion << ';' << r.usuario << '\n';
    }
    file.close();
    mostrarToast(QStringLiteral("Histórico exportado a CSV: %1").arg(ruta), false);
    return ruta;
}

double ControladorApp::calcularDPV(double tempC, double hrPct) const
{
    return SimuladorInvernadero::calcularDPV(tempC, hrPct);
}

void ControladorApp::onInvernaderoActualizado(int invIndex)
{
    if (invIndex >= 0 && invIndex < m_sim->invernaderos().size())
        m_invModel->actualizarFila(invIndex, m_sim->invernaderos().at(invIndex));
}

void ControladorApp::onSectorActualizado(int sectorIndex)
{
    if (sectorIndex >= 0 && sectorIndex < m_sim->sectores().size())
        m_secModel->actualizarFila(sectorIndex, m_sim->sectores().at(sectorIndex));
}

void ControladorApp::onOrdenConfirmada(int invIndex, const QString &actuador, bool estadoFinal, bool ok, const QString &detalle)
{
    const auto &lista = m_sim->invernaderos();
    const QString invId = (invIndex >= 0 && invIndex < lista.size()) ? lista[invIndex].id : QStringLiteral("Global");
    if (ok) {
        registrarEvento(QStringLiteral("Control Manual"),
                        QStringLiteral("%1 en %2 confirmado -> %3").arg(actuador, invId, estadoFinal ? QStringLiteral("ON") : QStringLiteral("OFF")),
                        invId);
        mostrarToast(QStringLiteral("%1 (%2): %3").arg(invId, actuador, detalle), false);
    } else {
        registrarEvento(QStringLiteral("Seguridad"),
                        QStringLiteral("Rechazo/fallo en %1 (%2): %3").arg(actuador, invId, detalle),
                        invId);
        mostrarToast(detalle, true);
    }
}

void ControladorApp::onOrdenValvulaConfirmada(int sectorIndex, bool estadoFinal)
{
    const auto &lista = m_sim->sectores();
    if (sectorIndex < 0 || sectorIndex >= lista.size())
        return;
    const auto &sec = lista[sectorIndex];
    registrarEvento(QStringLiteral("Riego"),
                    QStringLiteral("Válvula %1 confirmada -> %2").arg(sec.nombre, estadoFinal ? QStringLiteral("ABIERTA") : QStringLiteral("CERRADA")),
                    sec.nombre);
    mostrarToast(QStringLiteral("Válvula %1: %2.").arg(sec.nombre, estadoFinal ? QStringLiteral("ABIERTA") : QStringLiteral("CERRADA")), false);
}

void ControladorApp::onCondicionCritica(const QString &idAlarma, const QString &gravedad,
                                        int invIndex, const QString &elemento,
                                        const QString &causa, const QString &consecuencia,
                                        const QString &accionSugerida, bool requiereRearme)
{
    const auto &lista = m_sim->invernaderos();
    const QString invNombre = (idAlarma == QStringLiteral("AL-04"))
                                  ? QStringLiteral("Global (3 Invernaderos)")
                                  : ((invIndex >= 0 && invIndex < lista.size()) ? lista[invIndex].nombre : QStringLiteral("Global"));
    const QString invId = (idAlarma == QStringLiteral("AL-04"))
                              ? QStringLiteral("Global")
                              : ((invIndex >= 0 && invIndex < lista.size()) ? lista[invIndex].id : QStringLiteral("Global"));

    QString tipo = QStringLiteral("Incidencia");
    if (idAlarma == QStringLiteral("AL-01")) tipo = QStringLiteral("Helada Crítica");
    else if (idAlarma == QStringLiteral("AL-02")) tipo = QStringLiteral("Fallo Bomba / Sin Agua");
    else if (idAlarma == QStringLiteral("AL-03")) tipo = QStringLiteral("Fallo de Actuador");
    else if (idAlarma == QStringLiteral("AL-04")) tipo = QStringLiteral("Viento Fuerte / Lluvia");
    else if (idAlarma == QStringLiteral("AL-05")) tipo = QStringLiteral("DPV Fuera de Rango");
    else if (idAlarma == QStringLiteral("AL-06")) tipo = QStringLiteral("Riego / CE / pH");
    else if (idAlarma == QStringLiteral("AL-07")) tipo = QStringLiteral("Fallo de Sensor");

    Dominio::Alarma al;
    al.id = idAlarma;
    al.codigoUnico = QStringLiteral("%1-%2").arg(idAlarma, invId);
    al.tipo = tipo;
    al.gravedad = gravedad;
    al.invernadero = invNombre;
    al.invId = invId;
    al.elemento = elemento;
    al.hora = QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss"));
    al.fechaHora = QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd HH:mm:ss"));
    al.estado = QStringLiteral("Sin reconocer");
    al.causa = causa;
    al.consecuencia = consecuencia;
    al.accionSugerida = accionSugerida;
    al.destinoVista = (idAlarma == QStringLiteral("AL-06")) ? 1 : 0;
    al.invIndex = invIndex;
    al.requiereRearmeFisico = requiereRearme;

    m_alModel->agregarOActualizar(al);
    m_alarmaSilenciada = false;
    emit alertaGlobalCambiada();

    registrarEvento(QStringLiteral("Alarma %1").arg(gravedad),
                    QStringLiteral("%1 %2 en %3: %4").arg(idAlarma, tipo, invId, causa),
                    invId, QStringLiteral("Sistema"));

    if (gravedad == QStringLiteral("P1")) {
        emitirPitidoAlarma();
        if (m_sim->esHorarioNocturno()) {
            mostrarToast(QStringLiteral("AVISO REMOTO (SMS nocturno enviado): %1 en %2").arg(idAlarma, invNombre), true);
        }
    }
}

void ControladorApp::onCondicionNormalizada(const QString &idAlarma, int invIndex)
{
    const auto resueltas = m_alModel->resolverPorId(idAlarma, invIndex);
    for (const auto &a : resueltas) {
        registrarEvento(QStringLiteral("Alarma Resuelta"),
                        QStringLiteral("%1 (%2) resuelta y archivada").arg(a.id, a.tipo),
                        a.invId, QStringLiteral("Sistema"));
    }
}

void ControladorApp::onEventoAcceso(const QString &usuario, const QString &rol, const QString &accion)
{
    registrarEvento(QStringLiteral("Acceso"),
                    QStringLiteral("%1 — perfil %2").arg(accion, rol),
                    QStringLiteral("Sistema"), usuario);
}

void ControladorApp::onTickReloj()
{
    m_horaActual = QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss"));
    emit horaCambiada();
}
