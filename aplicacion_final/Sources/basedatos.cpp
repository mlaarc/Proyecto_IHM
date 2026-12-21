#include "basedatos.h"
#include <QDir>
#include <QStandardPaths>
#include <QSqlQuery>
#include <QSqlError>
#include <QVariant>

BaseDatos::BaseDatos(QObject *parent)
    : QObject(parent)
{
}

BaseDatos::~BaseDatos()
{
    if (m_db.isOpen())
        m_db.close();
}

void BaseDatos::registrarError(const QString &msg)
{
    m_ultimoError = msg;
    emit ultimoErrorChanged();
}

bool BaseDatos::inicializar()
{
    // Guarda la base de datos SQLite en la carpeta de datos de la aplicación
    QString dirPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dirPath.isEmpty())
        dirPath = QDir::currentPath();
    QDir().mkpath(dirPath);
    m_rutaBD = dirPath + QStringLiteral("/invernadero_ihm.sqlite");

    m_db = QSqlDatabase::addDatabase(QStringLiteral("QSQLITE"), QStringLiteral("ihm_conn"));
    m_db.setDatabaseName(m_rutaBD);

    if (!m_db.open()) {
        registrarError(QStringLiteral("Error al abrir SQLite: %1").arg(m_db.lastError().text()));
        m_operativa = false;
        emit operativaCambiada();
        return false;
    }

    if (!crearTablas()) {
        m_operativa = false;
        emit operativaCambiada();
        return false;
    }

    sembrarDatosInicialesSiVacio();
    m_operativa = true;
    emit operativaCambiada();
    return true;
}

bool BaseDatos::crearTablas()
{
    QSqlQuery q(m_db);
    const QStringList ddl = {
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS historico ("
            "id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "fecha_hora TEXT NOT NULL,"
            "tipo TEXT NOT NULL,"
            "descripcion TEXT NOT NULL,"
            "usuario TEXT NOT NULL,"
            "ubicacion TEXT NOT NULL)"),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS cosechas ("
            "id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "fecha TEXT NOT NULL,"
            "sector_index INTEGER NOT NULL,"
            "sector_nombre TEXT NOT NULL,"
            "cultivo TEXT NOT NULL,"
            "kg_m2 REAL NOT NULL,"
            "calidad TEXT NOT NULL,"
            "destrio_pct REAL NOT NULL,"
            "usuario TEXT NOT NULL)"),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS reglas ("
            "id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "codigo TEXT NOT NULL,"
            "nombre TEXT NOT NULL,"
            "invernadero TEXT NOT NULL,"
            "variable TEXT NOT NULL,"
            "operador TEXT NOT NULL,"
            "umbral REAL NOT NULL,"
            "unidad TEXT NOT NULL,"
            "accion TEXT NOT NULL,"
            "franja_inicio TEXT NOT NULL,"
            "franja_fin TEXT NOT NULL,"
            "solo_sin_viento INTEGER NOT NULL,"
            "activa INTEGER NOT NULL)"),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS consignas ("
            "cultivo TEXT PRIMARY KEY,"
            "temp_dia_min REAL NOT NULL,"
            "temp_dia_max REAL NOT NULL,"
            "temp_noche_min REAL NOT NULL,"
            "temp_noche_max REAL NOT NULL,"
            "dpv_min REAL NOT NULL,"
            "dpv_max REAL NOT NULL,"
            "cap_campo REAL NOT NULL,"
            "pto_marchitez REAL NOT NULL,"
            "ce_min REAL NOT NULL,"
            "ce_max REAL NOT NULL,"
            "ph_min REAL NOT NULL,"
            "ph_max REAL NOT NULL)")
    };

    for (const QString &stmt : ddl) {
        if (!q.exec(stmt)) {
            registrarError(QStringLiteral("Error creando tablas: %1").arg(q.lastError().text()));
            return false;
        }
    }
    return true;
}

void BaseDatos::sembrarDatosInicialesSiVacio()
{
    // Inserta registros iniciales solo en el primer arranque con tablas vacías
    QSqlQuery q(m_db);

    if (q.exec(QStringLiteral("SELECT COUNT(*) FROM historico")) && q.next() && q.value(0).toInt() == 0) {
        Dominio::RegistroHistorico h1{0, QStringLiteral("2026-12-21 09:12"), QStringLiteral("Alarma P2"),
                                      QStringLiteral("AL-05 DPV alto detectado en INV-02 (1.83 kPa)"),
                                      QStringLiteral("Sistema"), QStringLiteral("INV-02")};
        Dominio::RegistroHistorico h2{0, QStringLiteral("2026-12-21 08:30"), QStringLiteral("Cosecha"),
                                      QStringLiteral("Registrados 3.4 kg/m² (Calidad Extra, 2% destrío)"),
                                      QStringLiteral("Agricultor"), QStringLiteral("Sector 1A")};
        Dominio::RegistroHistorico h3{0, QStringLiteral("2026-12-20 22:15"), QStringLiteral("Control Auto"),
                                      QStringLiteral("Cierre automático de ventanas cenitales por consigna nocturna"),
                                      QStringLiteral("Sistema"), QStringLiteral("INV-03")};
        insertarHistorico(h1);
        insertarHistorico(h2);
        insertarHistorico(h3);
    }

    if (q.exec(QStringLiteral("SELECT COUNT(*) FROM cosechas")) && q.next() && q.value(0).toInt() == 0) {
        Dominio::RegistroCosecha c1{0, QStringLiteral("2026-12-21"), 0, QStringLiteral("Sector 1A"),
                                    QStringLiteral("Tomate Pera"), 3.4, QStringLiteral("Calidad Extra"), 2.0,
                                    QStringLiteral("Agricultor")};
        Dominio::RegistroCosecha c2{0, QStringLiteral("2026-12-19"), 2, QStringLiteral("Sector 2A"),
                                    QStringLiteral("Pimiento Rojo"), 2.8, QStringLiteral("Primera"), 4.5,
                                    QStringLiteral("Agricultor")};
        insertarCosecha(c1);
        insertarCosecha(c2);
    }

    if (q.exec(QStringLiteral("SELECT COUNT(*) FROM reglas")) && q.next() && q.value(0).toInt() == 0) {
        Dominio::Regla r1{0, QStringLiteral("R-01"), QStringLiteral("Control Helada Nocturna"),
                          QStringLiteral("Global"), QStringLiteral("Tª Interior"), QStringLiteral("<"), 4.0,
                          QStringLiteral("°C"), QStringLiteral("Activar Calefacción + Cerrar Cenitales"),
                          QStringLiteral("20:00"), QStringLiteral("07:30"), false, true};
        Dominio::Regla r2{0, QStringLiteral("R-02"), QStringLiteral("Nebulización por DPV Alto"),
                          QStringLiteral("INV-02"), QStringLiteral("DPV"), QStringLiteral(">"), 1.5,
                          QStringLiteral("kPa"), QStringLiteral("Activar Nebulización (15s / 5m)"),
                          QStringLiteral("12:00"), QStringLiteral("16:30"), true, true};
        Dominio::Regla r3{0, QStringLiteral("R-03"), QStringLiteral("Riego Fertirrigación Coco"),
                          QStringLiteral("INV-01"), QStringLiteral("Potencial Mátrico"), QStringLiteral("<"), -25.0,
                          QStringLiteral("kPa"), QStringLiteral("Abrir Válvula Sector (CE 2.4 / pH 5.9)"),
                          QStringLiteral("07:00"), QStringLiteral("19:00"), false, true};
        insertarRegla(r1);
        insertarRegla(r2);
        insertarRegla(r3);
    }

    if (q.exec(QStringLiteral("SELECT COUNT(*) FROM consignas")) && q.next() && q.value(0).toInt() == 0) {
        guardarConsigna({QStringLiteral("Tomate"), 18.0, 27.0, 13.0, 18.0, 0.45, 1.45, -10.0, -35.0, 2.0, 3.0, 5.6, 6.2});
        guardarConsigna({QStringLiteral("Pimiento"), 20.0, 28.0, 15.0, 19.0, 0.40, 1.50, -10.0, -32.0, 1.8, 2.8, 5.5, 6.3});
        guardarConsigna({QStringLiteral("Pepino"), 19.0, 27.0, 14.0, 18.5, 0.40, 1.35, -12.0, -30.0, 1.8, 2.5, 5.6, 6.4});
    }
}

// Consultas de lectura e inserción del histórico de eventos
QVector<Dominio::RegistroHistorico> BaseDatos::cargarHistorico()
{
    QVector<Dominio::RegistroHistorico> res;
    QSqlQuery q(m_db);
    if (!q.exec(QStringLiteral("SELECT id, fecha_hora, tipo, descripcion, usuario, ubicacion FROM historico ORDER BY id DESC"))) {
        registrarError(q.lastError().text());
        return res;
    }
    while (q.next()) {
        res.append({q.value(0).toInt(), q.value(1).toString(), q.value(2).toString(),
                    q.value(3).toString(), q.value(4).toString(), q.value(5).toString()});
    }
    return res;
}

bool BaseDatos::insertarHistorico(Dominio::RegistroHistorico &reg)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral(
        "INSERT INTO historico (fecha_hora, tipo, descripcion, usuario, ubicacion) "
        "VALUES (?, ?, ?, ?, ?)"));
    q.addBindValue(reg.fechaHora);
    q.addBindValue(reg.tipo);
    q.addBindValue(reg.descripcion);
    q.addBindValue(reg.usuario);
    q.addBindValue(reg.ubicacion);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo guardar en histórico: %1").arg(q.lastError().text()));
        return false;
    }
    reg.id = q.lastInsertId().toInt();
    return true;
}

// Consultas de lectura y registro de cosechas
QVector<Dominio::RegistroCosecha> BaseDatos::cargarCosechas()
{
    QVector<Dominio::RegistroCosecha> res;
    QSqlQuery q(m_db);
    if (!q.exec(QStringLiteral(
            "SELECT id, fecha, sector_index, sector_nombre, cultivo, kg_m2, calidad, destrio_pct, usuario "
            "FROM cosechas ORDER BY id DESC"))) {
        registrarError(q.lastError().text());
        return res;
    }
    while (q.next()) {
        res.append({q.value(0).toInt(), q.value(1).toString(), q.value(2).toInt(),
                    q.value(3).toString(), q.value(4).toString(), q.value(5).toDouble(),
                    q.value(6).toString(), q.value(7).toDouble(), q.value(8).toString()});
    }
    return res;
}

bool BaseDatos::insertarCosecha(Dominio::RegistroCosecha &c)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral(
        "INSERT INTO cosechas (fecha, sector_index, sector_nombre, cultivo, kg_m2, calidad, destrio_pct, usuario) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)"));
    q.addBindValue(c.fecha);
    q.addBindValue(c.sectorIndex);
    q.addBindValue(c.sectorNombre);
    q.addBindValue(c.cultivo);
    q.addBindValue(c.kgM2);
    q.addBindValue(c.calidad);
    q.addBindValue(c.destrioPct);
    q.addBindValue(c.usuario);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo guardar la cosecha: %1").arg(q.lastError().text()));
        return false;
    }
    c.id = q.lastInsertId().toInt();
    return true;
}

// Operaciones CRUD sobre la tabla de reglas automáticas
QVector<Dominio::Regla> BaseDatos::cargarReglas()
{
    QVector<Dominio::Regla> res;
    QSqlQuery q(m_db);
    if (!q.exec(QStringLiteral(
            "SELECT id, codigo, nombre, invernadero, variable, operador, umbral, unidad, "
            "accion, franja_inicio, franja_fin, solo_sin_viento, activa FROM reglas ORDER BY id ASC"))) {
        registrarError(q.lastError().text());
        return res;
    }
    while (q.next()) {
        res.append({q.value(0).toInt(), q.value(1).toString(), q.value(2).toString(),
                    q.value(3).toString(), q.value(4).toString(), q.value(5).toString(),
                    q.value(6).toDouble(), q.value(7).toString(), q.value(8).toString(),
                    q.value(9).toString(), q.value(10).toString(), q.value(11).toInt() != 0,
                    q.value(12).toInt() != 0});
    }
    return res;
}

bool BaseDatos::insertarRegla(Dominio::Regla &r)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral(
        "INSERT INTO reglas (codigo, nombre, invernadero, variable, operador, umbral, unidad, "
        "accion, franja_inicio, franja_fin, solo_sin_viento, activa) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"));
    q.addBindValue(r.codigo);
    q.addBindValue(r.nombre);
    q.addBindValue(r.invernadero);
    q.addBindValue(r.variable);
    q.addBindValue(r.operador);
    q.addBindValue(r.umbral);
    q.addBindValue(r.unidad);
    q.addBindValue(r.accion);
    q.addBindValue(r.franjaInicio);
    q.addBindValue(r.franjaFin);
    q.addBindValue(r.soloSinViento ? 1 : 0);
    q.addBindValue(r.activa ? 1 : 0);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo guardar la regla: %1").arg(q.lastError().text()));
        return false;
    }
    r.id = q.lastInsertId().toInt();
    return true;
}

bool BaseDatos::actualizarRegla(const Dominio::Regla &r)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral(
        "UPDATE reglas SET nombre=?, invernadero=?, variable=?, operador=?, umbral=?, unidad=?, "
        "accion=?, franja_inicio=?, franja_fin=?, solo_sin_viento=?, activa=? WHERE id=?"));
    q.addBindValue(r.nombre);
    q.addBindValue(r.invernadero);
    q.addBindValue(r.variable);
    q.addBindValue(r.operador);
    q.addBindValue(r.umbral);
    q.addBindValue(r.unidad);
    q.addBindValue(r.accion);
    q.addBindValue(r.franjaInicio);
    q.addBindValue(r.franjaFin);
    q.addBindValue(r.soloSinViento ? 1 : 0);
    q.addBindValue(r.activa ? 1 : 0);
    q.addBindValue(r.id);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo actualizar la regla: %1").arg(q.lastError().text()));
        return false;
    }
    return true;
}

bool BaseDatos::eliminarRegla(int id)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral("DELETE FROM reglas WHERE id=?"));
    q.addBindValue(id);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo eliminar la regla: %1").arg(q.lastError().text()));
        return false;
    }
    return true;
}

// Lectura y guardado de consignas por cultivo
QVector<Dominio::ConsignaCultivo> BaseDatos::cargarConsignas()
{
    QVector<Dominio::ConsignaCultivo> res;
    QSqlQuery q(m_db);
    if (!q.exec(QStringLiteral(
            "SELECT cultivo, temp_dia_min, temp_dia_max, temp_noche_min, temp_noche_max, "
            "dpv_min, dpv_max, cap_campo, pto_marchitez, ce_min, ce_max, ph_min, ph_max FROM consignas"))) {
        registrarError(q.lastError().text());
        return res;
    }
    while (q.next()) {
        res.append({q.value(0).toString(), q.value(1).toDouble(), q.value(2).toDouble(),
                    q.value(3).toDouble(), q.value(4).toDouble(), q.value(5).toDouble(),
                    q.value(6).toDouble(), q.value(7).toDouble(), q.value(8).toDouble(),
                    q.value(9).toDouble(), q.value(10).toDouble(), q.value(11).toDouble(),
                    q.value(12).toDouble()});
    }
    return res;
}

bool BaseDatos::guardarConsigna(const Dominio::ConsignaCultivo &c)
{
    QSqlQuery q(m_db);
    q.prepare(QStringLiteral(
        "INSERT OR REPLACE INTO consignas "
        "(cultivo, temp_dia_min, temp_dia_max, temp_noche_min, temp_noche_max, "
        "dpv_min, dpv_max, cap_campo, pto_marchitez, ce_min, ce_max, ph_min, ph_max) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"));
    q.addBindValue(c.cultivo);
    q.addBindValue(c.tempDiaMin);
    q.addBindValue(c.tempDiaMax);
    q.addBindValue(c.tempNocheMin);
    q.addBindValue(c.tempNocheMax);
    q.addBindValue(c.dpvMin);
    q.addBindValue(c.dpvMax);
    q.addBindValue(c.capacidadCampo);
    q.addBindValue(c.puntoMarchitez);
    q.addBindValue(c.ceMin);
    q.addBindValue(c.ceMax);
    q.addBindValue(c.phMin);
    q.addBindValue(c.phMax);
    if (!q.exec()) {
        registrarError(QStringLiteral("No se pudo guardar la consigna: %1").arg(q.lastError().text()));
        return false;
    }
    return true;
}
