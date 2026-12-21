#pragma once

#include <QObject>
#include <QTimer>
#include <QString>
#include <QVector>
#include <QVariantList>
#include <QVariantMap>
#include "datos.h"

// Simulador desacoplado de los 3 invernaderos (RNF-04).
// Expone exclusivamente Q_PROPERTY, signals y slots públicos para poder
// sustituirlo sin cambios por el simulador oficial del profesor.
class SimuladorInvernadero : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double tempExterior READ tempExterior NOTIFY climaExteriorCambiado)
    Q_PROPERTY(double humExterior READ humExterior NOTIFY climaExteriorCambiado)
    Q_PROPERTY(double velocidadViento READ velocidadViento NOTIFY climaExteriorCambiado)
    Q_PROPERTY(double precipitacion READ precipitacion NOTIFY climaExteriorCambiado)
    Q_PROPERTY(bool vientoCritico READ vientoCritico NOTIFY climaExteriorCambiado)
    Q_PROPERTY(bool lluviaDetectada READ lluviaDetectada NOTIFY climaExteriorCambiado)
    Q_PROPERTY(bool activo READ activo WRITE setActivo NOTIFY activoCambiado)
    Q_PROPERTY(bool esHorarioNocturno READ esHorarioNocturno WRITE setEsHorarioNocturno NOTIFY horarioCambiado)

public:
    explicit SimuladorInvernadero(QObject *parent = nullptr);

    double tempExterior() const { return m_tempExterior; }
    double humExterior() const { return m_humExterior; }
    double velocidadViento() const { return m_velocidadViento; }
    double precipitacion() const { return m_precipitacion; }
    bool vientoCritico() const { return m_vientoCritico; }
    bool lluviaDetectada() const { return m_lluviaDetectada; }
    bool activo() const { return m_activo; }
    bool esHorarioNocturno() const { return m_esHorarioNocturno; }

    void setActivo(bool v);
    void setEsHorarioNocturno(bool v);

    const QVector<Dominio::Invernadero> &invernaderos() const { return m_invernaderos; }
    const QVector<Dominio::Sector> &sectores() const { return m_sectores; }

    // Cálculo físico real del Déficit de Presión de Vapor (kPa)
    static double calcularDPV(double tempC, double hrPct);

public slots:
    // Órdenes de control sobre actuadores (la confirmación llega de forma asíncrona)
    void enviarOrdenActuador(int invIndex, const QString &actuador, bool encender);
    void cambiarModoManual(int invIndex, bool manual);
    void enviarOrdenValvulaSector(int sectorIndex, bool abrir);
    void rearmarBomba(int invIndex);

    // Inyección de fallos para demostración (Entrega 5)
    void simularHeladaInv3();
    void simularFalloBombaInv1();
    void simularFalloActuadorInv2();
    void toggleVientoLluvia();
    void simularDPVAltoInv2();
    void simularFalloRiegoSector1A();
    void simularFalloSensorInv3();
    void restablecerTodoNormal();

signals:
    void climaExteriorCambiado();
    void activoCambiado();
    void horarioCambiado();
    void invernaderoActualizado(int invIndex);
    void sectorActualizado(int sectorIndex);
    void ordenActuadorConfirmada(int invIndex, const QString &actuador, bool estadoFinal, bool ok, const QString &detalle);
    void ordenValvulaConfirmada(int sectorIndex, bool estadoFinal);
    void condicionCriticaDetectada(const QString &idAlarma, const QString &gravedad,
                                   int invIndex, const QString &elemento,
                                   const QString &causa, const QString &consecuencia,
                                   const QString &accionSugerida, bool requiereRearme);
    void condicionNormalizada(const QString &idAlarma, int invIndex);
    void avisoSimulacion(const QString &mensaje);

private slots:
    void onTickSimulacion();

private:
    void inicializarDatos();
    void actualizarDPV(int invIndex);

    double m_tempExterior    = 16.4;
    double m_humExterior     = 58.0;
    double m_velocidadViento = 12.0; // km/h
    double m_precipitacion   = 0.0;  // mm/h
    bool   m_vientoCritico   = false;
    bool   m_lluviaDetectada = false;
    bool   m_activo          = true;
    bool   m_esHorarioNocturno = false;
    int    m_tickCount       = 0;

    QVector<Dominio::Invernadero> m_invernaderos;
    QVector<Dominio::Sector>      m_sectores;
    QTimer                        m_timer;
};
