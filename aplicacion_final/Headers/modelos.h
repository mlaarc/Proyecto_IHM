#pragma once

#include <QAbstractListModel>
#include <QAbstractTableModel>
#include <QVector>
#include "datos.h"

// =========================================================
// MODELO 1: Invernaderos (QAbstractListModel - patrón S5/P6)
// =========================================================
class InvernaderoModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        NombreRole,
        CultivoRole,
        TempRole,
        HumRole,
        RadRole,
        DpvRole,
        CenitalesRole,
        CalefaccionRole,
        BombaRole,
        SombreoRole,
        NebulizacionRole,
        RecirculadoresRole,
        CoolingRole,
        CenitalesPendRole,
        CalefaccionPendRole,
        BombaPendRole,
        SombreoPendRole,
        NebulizacionPendRole,
        RecircPendRole,
        CoolingPendRole,
        ModoManualRole,
        AveriaCalefaccionRole,
        AveriaBombaRole,
        AveriaActuadorRole,
        SensorSinDatosRole,
        SegSinLecturaRole
    };

    explicit InvernaderoModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setInvernaderos(const QVector<Dominio::Invernadero> &lista);
    void actualizarFila(int idx, const Dominio::Invernadero &inv);
    Q_INVOKABLE QVariantMap obtener(int idx) const;

private:
    QVector<Dominio::Invernadero> m_items;
};

// =========================================================
// MODELO 2: Sectores de cultivo
// =========================================================
class SectorModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        IdSectorRole = Qt::UserRole + 1,
        InvIndexRole,
        InvIdRole,
        NombreRole,
        CultivoRole,
        SustratoRole,
        PMatricoRole,
        CeRole,
        PhRole,
        ValvulaRole,
        ValvulaPendRole,
        ProduccionAcumRole,
        FilaMapaRole,
        ColMapaRole
    };

    explicit SectorModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setSectores(const QVector<Dominio::Sector> &lista);
    void actualizarFila(int idx, const Dominio::Sector &sec);
    void sumarProduccion(int idx, double kgM2);
    Q_INVOKABLE QVariantMap obtener(int idx) const;

private:
    QVector<Dominio::Sector> m_items;
};

// =========================================================
// MODELO 3: Alarmas activas (ISA-18.2: P1/P2/P3)
// =========================================================
class AlarmaModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int totalActivas READ totalActivas NOTIFY conteoCambiado)
    Q_PROPERTY(int sinReconocer READ sinReconocer NOTIFY conteoCambiado)
    Q_PROPERTY(int criticasActivas READ criticasActivas NOTIFY conteoCambiado)
public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        CodigoUnicoRole,
        TipoRole,
        GravedadRole,
        InvernaderoRole,
        InvIdRole,
        ElementoRole,
        HoraRole,
        FechaHoraRole,
        EstadoRole,
        CausaRole,
        ConsecuenciaRole,
        AccionSugeridaRole,
        DestinoVistaRole,
        InvIndexRole,
        RequiereRearmeRole
    };

    explicit AlarmaModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int totalActivas() const { return m_items.size(); }
    int sinReconocer() const;
    int criticasActivas() const;
    const QVector<Dominio::Alarma> &items() const { return m_items; }

    void agregarOActualizar(const Dominio::Alarma &al);
    bool reconocer(int row, Dominio::Alarma *outAlarma = nullptr);
    QVector<Dominio::Alarma> resolverPorId(const QString &idAlarma, int invIndex = -1);
    Q_INVOKABLE QVariantMap primeraCritica() const;

signals:
    void conteoCambiado();

private:
    int prioridadNumerica(const QString &g) const;
    QVector<Dominio::Alarma> m_items;
};

// =========================================================
// MODELO 4: Reglas automáticas
// =========================================================
class ReglaModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        CodigoRole,
        NombreRole,
        InvernaderoRole,
        VariableRole,
        OperadorRole,
        UmbralRole,
        UnidadRole,
        AccionRole,
        FranjaInicioRole,
        FranjaFinRole,
        SoloSinVientoRole,
        ActivaRole
    };

    explicit ReglaModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    const QVector<Dominio::Regla> &items() const { return m_items; }
    void setReglas(const QVector<Dominio::Regla> &lista);
    void agregar(const Dominio::Regla &r);
    void actualizar(int row, const Dominio::Regla &r);
    void eliminar(int row);
    Q_INVOKABLE QVariantMap obtener(int row) const;

private:
    QVector<Dominio::Regla> m_items;
};

// =========================================================
// MODELO 5: Registros de cosecha
// =========================================================
class CosechaModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        FechaRole,
        SectorIndexRole,
        SectorNombreRole,
        CultivoRole,
        KgM2Role,
        CalidadRole,
        DestrioPctRole,
        UsuarioRole
    };

    explicit CosechaModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setCosechas(const QVector<Dominio::RegistroCosecha> &lista);
    void agregarAlInicio(const Dominio::RegistroCosecha &c);

private:
    QVector<Dominio::RegistroCosecha> m_items;
};

// =========================================================
// MODELO 6: Histórico tabular (QAbstractTableModel - patrón S6)
// Se expone a QML envuelto en QSortFilterProxyModel para filtrar y ordenar.
// =========================================================
class HistoricoTableModel : public QAbstractTableModel
{
    Q_OBJECT
public:
    explicit HistoricoTableModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = {}) const override;
    int columnCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QVariant headerData(int section, Qt::Orientation orientation, int role = Qt::DisplayRole) const override;

    void setRegistros(const QVector<Dominio::RegistroHistorico> &lista);
    void agregarAlInicio(const Dominio::RegistroHistorico &r);
    const QVector<Dominio::RegistroHistorico> &items() const { return m_items; }

private:
    QVector<Dominio::RegistroHistorico> m_items;
};
