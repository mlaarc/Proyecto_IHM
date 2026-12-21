#include "modelos.h"
#include <algorithm>
#include <cmath>

// ==================== InvernaderoModel ====================
InvernaderoModel::InvernaderoModel(QObject *parent) : QAbstractListModel(parent) {}

int InvernaderoModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

QHash<int, QByteArray> InvernaderoModel::roleNames() const
{
    return {
        {IdRole, "invId"},
        {NombreRole, "nombre"},
        {CultivoRole, "cultivo"},
        {TempRole, "temp"},
        {HumRole, "hum"},
        {RadRole, "rad"},
        {DpvRole, "dpv"},
        {CenitalesRole, "cenitales"},
        {CalefaccionRole, "calefaccion"},
        {BombaRole, "bomba"},
        {SombreoRole, "sombreo"},
        {NebulizacionRole, "nebulizacion"},
        {RecirculadoresRole, "recirculadores"},
        {CoolingRole, "cooling"},
        {CenitalesPendRole, "cenitalesPend"},
        {CalefaccionPendRole, "calefaccionPend"},
        {BombaPendRole, "bombaPend"},
        {SombreoPendRole, "sombreoPend"},
        {NebulizacionPendRole, "nebulizacionPend"},
        {RecircPendRole, "recircPend"},
        {CoolingPendRole, "coolingPend"},
        {ModoManualRole, "modoManual"},
        {AveriaCalefaccionRole, "averiaCalefaccion"},
        {AveriaBombaRole, "averiaBomba"},
        {AveriaActuadorRole, "averiaActuador"},
        {SensorSinDatosRole, "sensorSinDatos"},
        {SegSinLecturaRole, "segSinLectura"}
    };
}

QVariant InvernaderoModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    const auto &i = m_items.at(index.row());
    switch (role) {
    case IdRole: return i.id;
    case NombreRole: return i.nombre;
    case CultivoRole: return i.cultivo;
    case TempRole: return i.tempInterior;
    case HumRole: return i.humRelativa;
    case RadRole: return i.radiacion;
    case DpvRole: return i.dpv;
    case CenitalesRole: return i.cenitales;
    case CalefaccionRole: return i.calefaccion;
    case BombaRole: return i.bombaRiego;
    case SombreoRole: return i.sombreo;
    case NebulizacionRole: return i.nebulizacion;
    case RecirculadoresRole: return i.recirculadores;
    case CoolingRole: return i.cooling;
    case CenitalesPendRole: return i.cenitalesPendiente;
    case CalefaccionPendRole: return i.calefaccionPendiente;
    case BombaPendRole: return i.bombaPendiente;
    case SombreoPendRole: return i.sombreoPendiente;
    case NebulizacionPendRole: return i.nebulizacionPendiente;
    case RecircPendRole: return i.recircPendiente;
    case CoolingPendRole: return i.coolingPendiente;
    case ModoManualRole: return i.modoManual;
    case AveriaCalefaccionRole: return i.averiaCalefaccion;
    case AveriaBombaRole: return i.averiaBomba;
    case AveriaActuadorRole: return i.averiaActuador;
    case SensorSinDatosRole: return i.sensorSinDatos;
    case SegSinLecturaRole: return i.segundosSinLectura;
    default: return {};
    }
}

void InvernaderoModel::setInvernaderos(const QVector<Dominio::Invernadero> &lista)
{
    beginResetModel();
    m_items = lista;
    endResetModel();
}

void InvernaderoModel::actualizarFila(int idx, const Dominio::Invernadero &inv)
{
    if (idx < 0 || idx >= m_items.size())
        return;
    m_items[idx] = inv;
    const QModelIndex mi = index(idx, 0);
    emit dataChanged(mi, mi);
}

QVariantMap InvernaderoModel::obtener(int idx) const
{
    if (idx < 0 || idx >= m_items.size())
        return {};
    const auto &i = m_items.at(idx);
    return {
        {QStringLiteral("invId"), i.id},
        {QStringLiteral("nombre"), i.nombre},
        {QStringLiteral("cultivo"), i.cultivo},
        {QStringLiteral("temp"), i.tempInterior},
        {QStringLiteral("hum"), i.humRelativa},
        {QStringLiteral("rad"), i.radiacion},
        {QStringLiteral("dpv"), i.dpv},
        {QStringLiteral("modoManual"), i.modoManual},
        {QStringLiteral("averiaBomba"), i.averiaBomba},
        {QStringLiteral("averiaCalefaccion"), i.averiaCalefaccion},
        {QStringLiteral("averiaActuador"), i.averiaActuador},
        {QStringLiteral("sensorSinDatos"), i.sensorSinDatos}
    };
}

// ==================== SectorModel ====================
SectorModel::SectorModel(QObject *parent) : QAbstractListModel(parent) {}

int SectorModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

QHash<int, QByteArray> SectorModel::roleNames() const
{
    return {
        {IdSectorRole, "idSector"},
        {InvIndexRole, "invIndex"},
        {InvIdRole, "invId"},
        {NombreRole, "nombre"},
        {CultivoRole, "cultivo"},
        {SustratoRole, "sustrato"},
        {PMatricoRole, "pMatrico"},
        {CeRole, "ce"},
        {PhRole, "ph"},
        {ValvulaRole, "valvula"},
        {ValvulaPendRole, "valvulaPend"},
        {ProduccionAcumRole, "produccionAcum"},
        {FilaMapaRole, "filaMapa"},
        {ColMapaRole, "colMapa"}
    };
}

QVariant SectorModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    const auto &s = m_items.at(index.row());
    switch (role) {
    case IdSectorRole: return s.idSector;
    case InvIndexRole: return s.invIndex;
    case InvIdRole: return s.invId;
    case NombreRole: return s.nombre;
    case CultivoRole: return s.cultivo;
    case SustratoRole: return s.sustrato;
    case PMatricoRole: return s.potencialMatrico;
    case CeRole: return s.ce;
    case PhRole: return s.ph;
    case ValvulaRole: return s.valvulaAbierta;
    case ValvulaPendRole: return s.valvulaPendiente;
    case ProduccionAcumRole: return s.produccionAcum;
    case FilaMapaRole: return s.filaMapa;
    case ColMapaRole: return s.colMapa;
    default: return {};
    }
}

void SectorModel::setSectores(const QVector<Dominio::Sector> &lista)
{
    beginResetModel();
    m_items = lista;
    endResetModel();
}

void SectorModel::actualizarFila(int idx, const Dominio::Sector &sec)
{
    if (idx < 0 || idx >= m_items.size())
        return;
    const double prodPrev = m_items[idx].produccionAcum;
    m_items[idx] = sec;
    m_items[idx].produccionAcum = qMax(prodPrev, sec.produccionAcum);
    const QModelIndex mi = index(idx, 0);
    emit dataChanged(mi, mi);
}

void SectorModel::sumarProduccion(int idx, double kgM2)
{
    if (idx < 0 || idx >= m_items.size())
        return;
    m_items[idx].produccionAcum = std::round((m_items[idx].produccionAcum + kgM2) * 100.0) / 100.0;
    const QModelIndex mi = index(idx, 0);
    emit dataChanged(mi, mi, {ProduccionAcumRole});
}

QVariantMap SectorModel::obtener(int idx) const
{
    if (idx < 0 || idx >= m_items.size())
        return {};
    const auto &s = m_items.at(idx);
    return {
        {QStringLiteral("idSector"), s.idSector},
        {QStringLiteral("invIndex"), s.invIndex},
        {QStringLiteral("invId"), s.invId},
        {QStringLiteral("nombre"), s.nombre},
        {QStringLiteral("cultivo"), s.cultivo},
        {QStringLiteral("sustrato"), s.sustrato},
        {QStringLiteral("pMatrico"), s.potencialMatrico},
        {QStringLiteral("ce"), s.ce},
        {QStringLiteral("ph"), s.ph},
        {QStringLiteral("valvula"), s.valvulaAbierta},
        {QStringLiteral("valvulaPend"), s.valvulaPendiente},
        {QStringLiteral("produccionAcum"), s.produccionAcum}
    };
}

// ==================== AlarmaModel ====================
AlarmaModel::AlarmaModel(QObject *parent) : QAbstractListModel(parent) {}

int AlarmaModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

QHash<int, QByteArray> AlarmaModel::roleNames() const
{
    return {
        {IdRole, "alId"},
        {CodigoUnicoRole, "codigoUnico"},
        {TipoRole, "tipo"},
        {GravedadRole, "gravedad"},
        {InvernaderoRole, "invernadero"},
        {InvIdRole, "invId"},
        {ElementoRole, "elemento"},
        {HoraRole, "hora"},
        {FechaHoraRole, "fechaHora"},
        {EstadoRole, "estado"},
        {CausaRole, "causa"},
        {ConsecuenciaRole, "consecuencia"},
        {AccionSugeridaRole, "accionSugerida"},
        {DestinoVistaRole, "destinoVista"},
        {InvIndexRole, "invIndex"},
        {RequiereRearmeRole, "requiereRearme"}
    };
}

QVariant AlarmaModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    const auto &a = m_items.at(index.row());
    switch (role) {
    case IdRole: return a.id;
    case CodigoUnicoRole: return a.codigoUnico;
    case TipoRole: return a.tipo;
    case GravedadRole: return a.gravedad;
    case InvernaderoRole: return a.invernadero;
    case InvIdRole: return a.invId;
    case ElementoRole: return a.elemento;
    case HoraRole: return a.hora;
    case FechaHoraRole: return a.fechaHora;
    case EstadoRole: return a.estado;
    case CausaRole: return a.causa;
    case ConsecuenciaRole: return a.consecuencia;
    case AccionSugeridaRole: return a.accionSugerida;
    case DestinoVistaRole: return a.destinoVista;
    case InvIndexRole: return a.invIndex;
    case RequiereRearmeRole: return a.requiereRearmeFisico;
    default: return {};
    }
}

int AlarmaModel::sinReconocer() const
{
    int c = 0;
    for (const auto &a : m_items)
        if (a.estado == QStringLiteral("Sin reconocer")) ++c;
    return c;
}

int AlarmaModel::criticasActivas() const
{
    int c = 0;
    for (const auto &a : m_items)
        if (a.gravedad == QStringLiteral("P1")) ++c;
    return c;
}

int AlarmaModel::prioridadNumerica(const QString &g) const
{
    if (g == QStringLiteral("P1")) return 0;
    if (g == QStringLiteral("P2")) return 1;
    return 2;
}

void AlarmaModel::agregarOActualizar(const Dominio::Alarma &al)
{
    for (int i = 0; i < m_items.size(); ++i) {
        if (m_items[i].codigoUnico == al.codigoUnico) {
            m_items[i].causa = al.causa;
            m_items[i].consecuencia = al.consecuencia;
            m_items[i].accionSugerida = al.accionSugerida;
            m_items[i].gravedad = al.gravedad;
            m_items[i].hora = al.hora;
            const QModelIndex mi = index(i, 0);
            emit dataChanged(mi, mi);
            emit conteoCambiado();
            return;
        }
    }

    // Insertar ordenado por prioridad (ISA-18.2: P1 siempre arriba)
    beginResetModel();
    m_items.prepend(al);
    std::stable_sort(m_items.begin(), m_items.end(), [this](const Dominio::Alarma &a, const Dominio::Alarma &b) {
        return prioridadNumerica(a.gravedad) < prioridadNumerica(b.gravedad);
    });
    endResetModel();
    emit conteoCambiado();
}

bool AlarmaModel::reconocer(int row, Dominio::Alarma *outAlarma)
{
    if (row < 0 || row >= m_items.size())
        return false;
    if (m_items[row].estado == QStringLiteral("Reconocida"))
        return false;
    // R6: Reconocer NO elimina la alarma mientras persista la anomalía
    m_items[row].estado = QStringLiteral("Reconocida");
    if (outAlarma)
        *outAlarma = m_items[row];
    const QModelIndex mi = index(row, 0);
    emit dataChanged(mi, mi, {EstadoRole});
    emit conteoCambiado();
    return true;
}

QVector<Dominio::Alarma> AlarmaModel::resolverPorId(const QString &idAlarma, int invIndex)
{
    QVector<Dominio::Alarma> resueltas;
    for (int i = m_items.size() - 1; i >= 0; --i) {
        const auto &a = m_items.at(i);
        if (a.id == idAlarma && (invIndex < 0 || a.invIndex == invIndex)) {
            resueltas.append(a);
            beginRemoveRows({}, i, i);
            m_items.removeAt(i);
            endRemoveRows();
        }
    }
    if (!resueltas.isEmpty())
        emit conteoCambiado();
    return resueltas;
}

QVariantMap AlarmaModel::primeraCritica() const
{
    for (const auto &a : m_items) {
        if (a.gravedad == QStringLiteral("P1")) {
            return {
                {QStringLiteral("alId"), a.id},
                {QStringLiteral("tipo"), a.tipo},
                {QStringLiteral("invernadero"), a.invernadero},
                {QStringLiteral("causa"), a.causa},
                {QStringLiteral("estado"), a.estado},
                {QStringLiteral("invIndex"), a.invIndex}
            };
        }
    }
    return {};
}

// ==================== ReglaModel ====================
ReglaModel::ReglaModel(QObject *parent) : QAbstractListModel(parent) {}

int ReglaModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

QHash<int, QByteArray> ReglaModel::roleNames() const
{
    return {
        {IdRole, "reglaId"},
        {CodigoRole, "codigo"},
        {NombreRole, "nombre"},
        {InvernaderoRole, "invernadero"},
        {VariableRole, "variable"},
        {OperadorRole, "operador"},
        {UmbralRole, "umbral"},
        {UnidadRole, "unidad"},
        {AccionRole, "accion"},
        {FranjaInicioRole, "franjaInicio"},
        {FranjaFinRole, "franjaFin"},
        {SoloSinVientoRole, "soloSinViento"},
        {ActivaRole, "activa"}
    };
}

QVariant ReglaModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    const auto &r = m_items.at(index.row());
    switch (role) {
    case IdRole: return r.id;
    case CodigoRole: return r.codigo;
    case NombreRole: return r.nombre;
    case InvernaderoRole: return r.invernadero;
    case VariableRole: return r.variable;
    case OperadorRole: return r.operador;
    case UmbralRole: return r.umbral;
    case UnidadRole: return r.unidad;
    case AccionRole: return r.accion;
    case FranjaInicioRole: return r.franjaInicio;
    case FranjaFinRole: return r.franjaFin;
    case SoloSinVientoRole: return r.soloSinViento;
    case ActivaRole: return r.activa;
    default: return {};
    }
}

void ReglaModel::setReglas(const QVector<Dominio::Regla> &lista)
{
    beginResetModel();
    m_items = lista;
    endResetModel();
}

void ReglaModel::agregar(const Dominio::Regla &r)
{
    beginInsertRows({}, m_items.size(), m_items.size());
    m_items.append(r);
    endInsertRows();
}

void ReglaModel::actualizar(int row, const Dominio::Regla &r)
{
    if (row < 0 || row >= m_items.size())
        return;
    m_items[row] = r;
    const QModelIndex mi = index(row, 0);
    emit dataChanged(mi, mi);
}

void ReglaModel::eliminar(int row)
{
    if (row < 0 || row >= m_items.size())
        return;
    beginRemoveRows({}, row, row);
    m_items.removeAt(row);
    endRemoveRows();
}

QVariantMap ReglaModel::obtener(int row) const
{
    if (row < 0 || row >= m_items.size())
        return {};
    const auto &r = m_items.at(row);
    return {
        {QStringLiteral("reglaId"), r.id},
        {QStringLiteral("codigo"), r.codigo},
        {QStringLiteral("nombre"), r.nombre},
        {QStringLiteral("invernadero"), r.invernadero},
        {QStringLiteral("variable"), r.variable},
        {QStringLiteral("operador"), r.operador},
        {QStringLiteral("umbral"), r.umbral},
        {QStringLiteral("unidad"), r.unidad},
        {QStringLiteral("accion"), r.accion},
        {QStringLiteral("franjaInicio"), r.franjaInicio},
        {QStringLiteral("franjaFin"), r.franjaFin},
        {QStringLiteral("soloSinViento"), r.soloSinViento},
        {QStringLiteral("activa"), r.activa}
    };
}

// ==================== CosechaModel ====================
CosechaModel::CosechaModel(QObject *parent) : QAbstractListModel(parent) {}

int CosechaModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

QHash<int, QByteArray> CosechaModel::roleNames() const
{
    return {
        {IdRole, "cosechaId"},
        {FechaRole, "fecha"},
        {SectorIndexRole, "sectorIndex"},
        {SectorNombreRole, "sectorNombre"},
        {CultivoRole, "cultivo"},
        {KgM2Role, "kgM2"},
        {CalidadRole, "calidad"},
        {DestrioPctRole, "destrioPct"},
        {UsuarioRole, "usuario"}
    };
}

QVariant CosechaModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    const auto &c = m_items.at(index.row());
    switch (role) {
    case IdRole: return c.id;
    case FechaRole: return c.fecha;
    case SectorIndexRole: return c.sectorIndex;
    case SectorNombreRole: return c.sectorNombre;
    case CultivoRole: return c.cultivo;
    case KgM2Role: return c.kgM2;
    case CalidadRole: return c.calidad;
    case DestrioPctRole: return c.destrioPct;
    case UsuarioRole: return c.usuario;
    default: return {};
    }
}

void CosechaModel::setCosechas(const QVector<Dominio::RegistroCosecha> &lista)
{
    beginResetModel();
    m_items = lista;
    endResetModel();
}

void CosechaModel::agregarAlInicio(const Dominio::RegistroCosecha &c)
{
    beginInsertRows({}, 0, 0);
    m_items.prepend(c);
    endInsertRows();
}

// ==================== HistoricoTableModel (S6) ====================
HistoricoTableModel::HistoricoTableModel(QObject *parent) : QAbstractTableModel(parent) {}

int HistoricoTableModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_items.size();
}

int HistoricoTableModel::columnCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : 5;
}

QVariant HistoricoTableModel::headerData(int section, Qt::Orientation orientation, int role) const
{
    if (role != Qt::DisplayRole)
        return {};
    if (orientation == Qt::Horizontal) {
        switch (section) {
        case 0: return QStringLiteral("Fecha / Hora");
        case 1: return QStringLiteral("Tipo");
        case 2: return QStringLiteral("Descripción");
        case 3: return QStringLiteral("Ubicación");
        case 4: return QStringLiteral("Usuario");
        default: return {};
        }
    }
    return section + 1;
}

QVariant HistoricoTableModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size())
        return {};
    if (role != Qt::DisplayRole && role != Qt::ToolTipRole)
        return {};
    const auto &r = m_items.at(index.row());
    switch (index.column()) {
    case 0: return r.fechaHora;
    case 1: return r.tipo;
    case 2: return r.descripcion;
    case 3: return r.ubicacion;
    case 4: return r.usuario;
    default: return {};
    }
}

void HistoricoTableModel::setRegistros(const QVector<Dominio::RegistroHistorico> &lista)
{
    beginResetModel();
    m_items = lista;
    endResetModel();
}

void HistoricoTableModel::agregarAlInicio(const Dominio::RegistroHistorico &r)
{
    beginInsertRows({}, 0, 0);
    m_items.prepend(r);
    endInsertRows();
}
