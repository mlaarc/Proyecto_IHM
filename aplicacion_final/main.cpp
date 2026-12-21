#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QSortFilterProxyModel>
#include <QPalette>
#include <QColor>
#include <QStyleHints>

#include "simuladorinvernadero.h"
#include "basedatos.h"
#include "controlacceso.h"
#include "modelos.h"
#include "controladorapp.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("UPV_IHM"));
    app.setApplicationName(QStringLiteral("SupervisionInvernaderos"));

    // Forzar esquema claro para coherencia ISA-101 aunque el SO esté en modo oscuro
    app.styleHints()->setColorScheme(Qt::ColorScheme::Light);
    QPalette paletaClara;
    paletaClara.setColor(QPalette::Window,          QColor("#EEF2F0"));
    paletaClara.setColor(QPalette::WindowText,      QColor("#16221C"));
    paletaClara.setColor(QPalette::Base,            QColor("#FFFFFF"));
    paletaClara.setColor(QPalette::AlternateBase,   QColor("#F7FAF8"));
    paletaClara.setColor(QPalette::Text,            QColor("#16221C"));
    paletaClara.setColor(QPalette::Button,          QColor("#FFFFFF"));
    paletaClara.setColor(QPalette::ButtonText,      QColor("#16221C"));
    paletaClara.setColor(QPalette::Highlight,       QColor("#2D6A4F"));
    paletaClara.setColor(QPalette::HighlightedText, QColor("#FFFFFF"));
    paletaClara.setColor(QPalette::PlaceholderText, QColor("#6C7A73"));
    paletaClara.setColor(QPalette::Mid,             QColor("#CBD5D0"));
    paletaClara.setColor(QPalette::Dark,            QColor("#5C6F66"));
    app.setPalette(paletaClara);

    // Tema base limpio para que el Singleton Estilo.qml tenga control total (S8)
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    // Capas del backend C++
    SimuladorInvernadero simulador;
    BaseDatos            baseDatos;
    baseDatos.inicializar();
    ControlAcceso        controlAcceso;

    // Modelos Qt (S5/S6)
    InvernaderoModel     invModel;
    SectorModel          secModel;
    AlarmaModel          alModel;
    ReglaModel           regModel;
    CosechaModel         cosModel;
    HistoricoTableModel  histModel;

    // Proxy de filtrado y ordenación en tiempo real para Histórico (patrón S6)
    QSortFilterProxyModel histProxy;
    histProxy.setSourceModel(&histModel);
    histProxy.setFilterCaseSensitivity(Qt::CaseInsensitive);
    histProxy.setSortCaseSensitivity(Qt::CaseInsensitive);
    histProxy.setFilterKeyColumn(-1); // busca en todas las columnas

    ControladorApp controlador(&simulador, &baseDatos, &controlAcceso,
                               &invModel, &secModel, &alModel, &regModel, &cosModel, &histModel);
    controlador.inicializar();

    QQmlApplicationEngine engine;
    // Registrar path de importación para el Singleton estilo/Estilo.qml (S8 / P9)
    engine.addImportPath(QStringLiteral("qrc:/"));

    // Exponer lógica y modelos a QML (patrón setContextProperty de prácticas)
    auto *ctx = engine.rootContext();
    ctx->setContextProperty(QStringLiteral("simulador"),      &simulador);
    ctx->setContextProperty(QStringLiteral("baseDatos"),      &baseDatos);
    ctx->setContextProperty(QStringLiteral("controlAcceso"),  &controlAcceso);
    ctx->setContextProperty(QStringLiteral("appCtrl"),        &controlador);
    ctx->setContextProperty(QStringLiteral("invModel"),       &invModel);
    ctx->setContextProperty(QStringLiteral("sectorModel"),    &secModel);
    ctx->setContextProperty(QStringLiteral("alarmaModel"),    &alModel);
    ctx->setContextProperty(QStringLiteral("reglaModel"),     &regModel);
    ctx->setContextProperty(QStringLiteral("cosechaModel"),   &cosModel);
    ctx->setContextProperty(QStringLiteral("historicoModel"), &histProxy);

    const QUrl url(QStringLiteral("qrc:/Main.qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);

    return QGuiApplication::exec();
}
