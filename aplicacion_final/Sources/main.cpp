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

    // Fuerza paleta clara por defecto al arrancar aunque el sistema use tema oscuro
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

    // Usa el estilo Basic para evitar variaciones nativas sobre el tema propio
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    // Instancias principales del backend
    SimuladorInvernadero simulador;
    BaseDatos            baseDatos;
    baseDatos.inicializar();
    ControlAcceso        controlAcceso;

    // Modelos expuestos a las vistas QML
    InvernaderoModel     invModel;
    SectorModel          secModel;
    AlarmaModel          alModel;
    ReglaModel           regModel;
    CosechaModel         cosModel;
    HistoricoTableModel  histModel;

    // Proxy para filtrar y ordenar el histórico desde QML
    QSortFilterProxyModel histProxy;
    histProxy.setSourceModel(&histModel);
    histProxy.setFilterCaseSensitivity(Qt::CaseInsensitive);
    histProxy.setSortCaseSensitivity(Qt::CaseInsensitive);
    histProxy.setFilterKeyColumn(-1); // busca en todas las columnas

    ControladorApp controlador(&simulador, &baseDatos, &controlAcceso,
                               &invModel, &secModel, &alModel, &regModel, &cosModel, &histModel);
    controlador.inicializar();

    QQmlApplicationEngine engine;
    // Permite importar el singleton estilo/Estilo.qml desde los recursos
    engine.addImportPath(QStringLiteral("qrc:/"));

    // Expone el controlador y los modelos al contexto raíz de QML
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
