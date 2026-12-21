#pragma once

#include <QObject>
#include <QString>

// Gestión de autenticación y permisos por rol
class ControlAcceso : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool sesionIniciada READ sesionIniciada NOTIFY sesionCambiada)
    Q_PROPERTY(QString usuarioActual READ usuarioActual NOTIFY sesionCambiada)
    Q_PROPERTY(QString rolActual READ rolActual NOTIFY sesionCambiada)
    Q_PROPERTY(bool esTecnico READ esTecnico NOTIFY sesionCambiada)
    Q_PROPERTY(QString mensajeError READ mensajeError NOTIFY mensajeErrorChanged)

public:
    explicit ControlAcceso(QObject *parent = nullptr);

    bool sesionIniciada() const { return m_sesionIniciada; }
    QString usuarioActual() const { return m_usuarioActual; }
    QString rolActual() const { return m_rolActual; }
    bool esTecnico() const { return m_rolActual == QStringLiteral("Técnico"); }
    QString mensajeError() const { return m_mensajeError; }

    Q_INVOKABLE bool iniciarSesion(const QString &usuario, const QString &password);
    Q_INVOKABLE void cerrarSesion();
    Q_INVOKABLE void limpiarError();
    // Cambio rápido de rol en demo
    Q_INVOKABLE bool cambiarRolConClave(const QString &rolDestino, const QString &password);

signals:
    void sesionCambiada();
    void mensajeErrorChanged();
    void eventoAcceso(const QString &usuario, const QString &rol, const QString &accion);

private:
    bool    m_sesionIniciada = false;
    QString m_usuarioActual;
    QString m_rolActual = QStringLiteral("Agricultor");
    QString m_mensajeError;
};
