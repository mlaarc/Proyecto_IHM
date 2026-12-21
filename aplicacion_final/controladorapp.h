#pragma once

#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>
#include <QMap>
#include "datos.h"
#include "simuladorinvernadero.h"
#include "basedatos.h"
#include "controlacceso.h"
#include "modelos.h"

// Controlador central de la aplicación (patrón lógica C++ separada de vistas QML).
class ControladorApp : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int vistaActiva READ vistaActiva WRITE setVistaActiva NOTIFY vistaActivaCambiada)
    Q_PROPERTY(bool esModoTactil READ esModoTactil WRITE setEsModoTactil NOTIFY modoTactilCambiado)
    Q_PROPERTY(int invernaderoSeleccionado READ invernaderoSeleccionado WRITE setInvernaderoSeleccionado NOTIFY seleccionCambiada)
    Q_PROPERTY(int sectorSeleccionado READ sectorSeleccionado WRITE setSectorSeleccionado NOTIFY seleccionCambiada)
    Q_PROPERTY(bool alarmaSilenciada READ alarmaSilenciada NOTIFY alertaGlobalCambiada)
    Q_PROPERTY(bool hayCritica READ hayCritica NOTIFY alertaGlobalCambiada)
    Q_PROPERTY(QString bannerCriticaTexto READ bannerCriticaTexto NOTIFY alertaGlobalCambiada)
    Q_PROPERTY(QString toastMensaje READ toastMensaje NOTIFY toastCambiado)
    Q_PROPERTY(bool toastEsError READ toastEsError NOTIFY toastCambiado)
    Q_PROPERTY(QString horaActual READ horaActual NOTIFY horaCambiada)

public:
    explicit ControladorApp(SimuladorInvernadero *sim,
                            BaseDatos *bd,
                            ControlAcceso *acceso,
                            InvernaderoModel *invModel,
                            SectorModel *secModel,
                            AlarmaModel *alModel,
                            ReglaModel *regModel,
                            CosechaModel *cosModel,
                            HistoricoTableModel *histModel,
                            QObject *parent = nullptr);

    void inicializar();

    int vistaActiva() const { return m_vistaActiva; }
    bool esModoTactil() const { return m_esModoTactil; }
    int invernaderoSeleccionado() const { return m_invSeleccionado; }
    int sectorSeleccionado() const { return m_sectorSeleccionado; }
    bool alarmaSilenciada() const { return m_alarmaSilenciada; }
    bool hayCritica() const;
    QString bannerCriticaTexto() const;
    QString toastMensaje() const { return m_toastMensaje; }
    bool toastEsError() const { return m_toastEsError; }
    QString horaActual() const { return m_horaActual; }

    void setVistaActiva(int v);
    void setEsModoTactil(bool v);
    void setInvernaderoSeleccionado(int idx);
    void setSectorSeleccionado(int idx);

    // Control de actuadores y alarmas
    Q_INVOKABLE void toggleActuador(int invIndex, const QString &actuador);
    Q_INVOKABLE void setModoManual(int invIndex, bool manual);
    Q_INVOKABLE void toggleValvulaSector(int sectorIndex);
    Q_INVOKABLE void reconocerAlarma(int row);
    Q_INVOKABLE void confirmarRearmeBomba(int invIndex, bool depositoOk, bool filtrosOk);
    Q_INVOKABLE void silenciarAlarma();
    Q_INVOKABLE void mostrarToast(const QString &mensaje, bool esError = false);

    // Cosechas
    Q_INVOKABLE QString validarCosecha(const QString &kgTexto, const QString &destrioTexto, const QString &fecha) const;
    Q_INVOKABLE bool registrarCosecha(int sectorIndex, const QString &kgTexto, const QString &calidad,
                                      const QString &destrioTexto, const QString &fecha);

    // Reglas automáticas
    Q_INVOKABLE QString validarRegla(const QString &nombre, const QString &variable, const QString &umbralTexto,
                                     const QString &accion, const QString &franjaInicio, const QString &franjaFin,
                                     int editarRow = -1) const;
    Q_INVOKABLE bool guardarRegla(int editarRow, const QString &nombre, const QString &invernadero,
                                  const QString &variable, const QString &operador, const QString &umbralTexto,
                                  const QString &accion, const QString &franjaInicio, const QString &franjaFin,
                                  bool soloSinViento, bool activa);
    Q_INVOKABLE void toggleReglaActiva(int row, bool activa);
    Q_INVOKABLE void eliminarRegla(int row);

    // Consignas
    Q_INVOKABLE QVariantMap obtenerConsigna(const QString &cultivo) const;
    Q_INVOKABLE QString validarConsigna(double tDiaMin, double tDiaMax, double tNocheMin, double tNocheMax,
                                        double dpvMin, double dpvMax, double ceMin, double ceMax,
                                        double phMin, double phMax) const;
    Q_INVOKABLE bool guardarConsigna(const QString &cultivo, double tDiaMin, double tDiaMax,
                                     double tNocheMin, double tNocheMax, double dpvMin, double dpvMax,
                                     double capCampo, double ptoMarchitez, double ceMin, double ceMax,
                                     double phMin, double phMax);

    // Tendencias
    Q_INVOKABLE QVariantList obtenerSerieTendencia(int invIndex, const QString &rango) const;
    Q_INVOKABLE QString exportarHistoricoCSV();

    // Utilidades
    Q_INVOKABLE double calcularDPV(double tempC, double hrPct) const;

signals:
    void vistaActivaCambiada();
    void modoTactilCambiado();
    void seleccionCambiada();
    void alertaGlobalCambiada();
    void toastCambiado();
    void horaCambiada();
    void consignasCambiadas();

private slots:
    void onInvernaderoActualizado(int invIndex);
    void onSectorActualizado(int sectorIndex);
    void onOrdenConfirmada(int invIndex, const QString &actuador, bool estadoFinal, bool ok, const QString &detalle);
    void onOrdenValvulaConfirmada(int sectorIndex, bool estadoFinal);
    void onCondicionCritica(const QString &idAlarma, const QString &gravedad,
                            int invIndex, const QString &elemento,
                            const QString &causa, const QString &consecuencia,
                            const QString &accionSugerida, bool requiereRearme);
    void onCondicionNormalizada(const QString &idAlarma, int invIndex);
    void onEventoAcceso(const QString &usuario, const QString &rol, const QString &accion);
    void onTickReloj();

private:
    void registrarEvento(const QString &tipo, const QString &descripcion, const QString &ubicacion, const QString &usuario = QString());
    void emitirPitidoAlarma();
    void generarSeriesIniciales();
    QString unidadPorVariable(const QString &variable) const;
    bool esFranjaValida(const QString &inicio, const QString &fin) const;

    SimuladorInvernadero *m_sim = nullptr;
    BaseDatos            *m_bd = nullptr;
    ControlAcceso        *m_acceso = nullptr;
    InvernaderoModel     *m_invModel = nullptr;
    SectorModel          *m_secModel = nullptr;
    AlarmaModel          *m_alModel = nullptr;
    ReglaModel           *m_regModel = nullptr;
    CosechaModel         *m_cosModel = nullptr;
    HistoricoTableModel  *m_histModel = nullptr;

    int     m_vistaActiva = 0;
    bool    m_esModoTactil = true;
    int     m_invSeleccionado = 0;
    int     m_sectorSeleccionado = 0;
    bool    m_alarmaSilenciada = false;
    QString m_toastMensaje;
    bool    m_toastEsError = false;
    QString m_horaActual;

    QTimer m_timerReloj;
    QTimer m_timerToast;
    QTimer m_timerBeep;

    QMap<QString, Dominio::ConsignaCultivo> m_consignas;
    QVector<Dominio::MuestraTendencia>      m_series24h;
};
