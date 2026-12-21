#pragma once

#include <QObject>
#include <QSqlDatabase>
#include <QVector>
#include "datos.h"

// Persistencia local SQLite (RNF-05): históricos, cosechas, reglas y consignas.
class BaseDatos : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString rutaBD READ rutaBD CONSTANT)
    Q_PROPERTY(bool operativa READ operativa NOTIFY operativaCambiada)
    Q_PROPERTY(QString ultimoError READ ultimoError NOTIFY ultimoErrorChanged)

public:
    explicit BaseDatos(QObject *parent = nullptr);
    ~BaseDatos() override;

    bool inicializar();
    QString rutaBD() const { return m_rutaBD; }
    bool operativa() const { return m_operativa; }
    QString ultimoError() const { return m_ultimoError; }

    // Histórico
    QVector<Dominio::RegistroHistorico> cargarHistorico();
    bool insertarHistorico(Dominio::RegistroHistorico &reg);

    // Cosechas
    QVector<Dominio::RegistroCosecha> cargarCosechas();
    bool insertarCosecha(Dominio::RegistroCosecha &c);

    // Reglas automáticas
    QVector<Dominio::Regla> cargarReglas();
    bool insertarRegla(Dominio::Regla &r);
    bool actualizarRegla(const Dominio::Regla &r);
    bool eliminarRegla(int id);

    // Consignas por cultivo (RF-10)
    QVector<Dominio::ConsignaCultivo> cargarConsignas();
    bool guardarConsigna(const Dominio::ConsignaCultivo &c);

signals:
    void operativaCambiada();
    void ultimoErrorChanged();

private:
    bool crearTablas();
    void sembrarDatosInicialesSiVacio();
    void registrarError(const QString &msg);

    QSqlDatabase m_db;
    QString      m_rutaBD;
    bool         m_operativa = false;
    QString      m_ultimoError;
};
