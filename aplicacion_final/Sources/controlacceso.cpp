#include "controlacceso.h"

ControlAcceso::ControlAcceso(QObject *parent)
    : QObject(parent)
{
}

bool ControlAcceso::iniciarSesion(const QString &usuario, const QString &password)
{
    const QString u = usuario.trimmed().toLower();
    if (u.isEmpty() || password.isEmpty()) {
        m_mensajeError = QStringLiteral("Introduce usuario y contraseña para continuar.");
        emit mensajeErrorChanged();
        return false;
    }

    // Dos perfiles diferenciados (RF-05):
    // - Agricultor: caseta de riego, operación táctil rápida (no edita consignas avanzadas)
    // - Técnico: oficina, análisis de tendencias, históricos y programación
    if (u == QStringLiteral("agricultor") && password == QStringLiteral("campo2026")) {
        m_sesionIniciada = true;
        m_usuarioActual  = QStringLiteral("Agricultor");
        m_rolActual      = QStringLiteral("Agricultor");
        m_mensajeError.clear();
        emit mensajeErrorChanged();
        emit sesionCambiada();
        emit eventoAcceso(m_usuarioActual, m_rolActual, QStringLiteral("Inicio de sesión"));
        return true;
    }

    if ((u == QStringLiteral("tecnico") || u == QStringLiteral("marc")) &&
        (password == QStringLiteral("tecnico2026") || (u == QStringLiteral("marc") && password == QStringLiteral("1234")))) {
        m_sesionIniciada = true;
        m_usuarioActual  = (u == QStringLiteral("marc")) ? QStringLiteral("Marc (Técnico)") : QStringLiteral("Técnico Agrícola");
        m_rolActual      = QStringLiteral("Técnico");
        m_mensajeError.clear();
        emit mensajeErrorChanged();
        emit sesionCambiada();
        emit eventoAcceso(m_usuarioActual, m_rolActual, QStringLiteral("Inicio de sesión"));
        return true;
    }

    m_mensajeError = QStringLiteral("Credenciales incorrectas. Verifica el usuario y la contraseña.");
    emit mensajeErrorChanged();
    return false;
}

void ControlAcceso::cerrarSesion()
{
    if (!m_sesionIniciada)
        return;
    const QString prevUser = m_usuarioActual;
    const QString prevRol  = m_rolActual;
    m_sesionIniciada = false;
    m_usuarioActual.clear();
    m_mensajeError.clear();
    emit mensajeErrorChanged();
    emit sesionCambiada();
    emit eventoAcceso(prevUser, prevRol, QStringLiteral("Cierre de sesión"));
}

void ControlAcceso::limpiarError()
{
    if (!m_mensajeError.isEmpty()) {
        m_mensajeError.clear();
        emit mensajeErrorChanged();
    }
}

bool ControlAcceso::cambiarRolConClave(const QString &rolDestino, const QString &password)
{
    if (rolDestino == QStringLiteral("Agricultor")) {
        m_rolActual = QStringLiteral("Agricultor");
        if (m_usuarioActual.isEmpty())
            m_usuarioActual = QStringLiteral("Agricultor");
        m_mensajeError.clear();
        emit mensajeErrorChanged();
        emit sesionCambiada();
        emit eventoAcceso(m_usuarioActual, m_rolActual, QStringLiteral("Cambio a rol Agricultor"));
        return true;
    }
    if (rolDestino == QStringLiteral("Técnico")) {
        if (password == QStringLiteral("tecnico2026") || password == QStringLiteral("1234")) {
            m_rolActual = QStringLiteral("Técnico");
            m_mensajeError.clear();
            emit mensajeErrorChanged();
            emit sesionCambiada();
            emit eventoAcceso(m_usuarioActual, m_rolActual, QStringLiteral("Cambio a rol Técnico"));
            return true;
        }
        m_mensajeError = QStringLiteral("Contraseña incorrecta para acceder al rol Técnico.");
        emit mensajeErrorChanged();
        return false;
    }
    return false;
}
