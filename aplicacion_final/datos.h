#pragma once

#include <QString>
#include <QDateTime>
#include <QVector>

// Tipos de datos
namespace Dominio {

struct Invernadero {
    QString id;
    QString nombre;
    QString cultivo;
    double  tempInterior = 22.0;
    double  humRelativa  = 60.0;
    double  radiacion    = 500.0;
    double  dpv          = 1.0;

    // Estado de la configuración del hibernadero
    bool cenitales       = false;
    bool calefaccion     = false;
    bool bombaRiego      = true;
    bool sombreo         = false;
    bool nebulizacion    = false;
    bool recirculadores  = false;
    bool cooling         = false;

    // Estado de órdenes pendientes (separación orden enviada vs. estado confirmado - Norman / E5)
    bool cenitalesPendiente    = false;
    bool calefaccionPendiente  = false;
    bool bombaPendiente        = false;
    bool sombreoPendiente      = false;
    bool nebulizacionPendiente = false;
    bool recircPendiente       = false;
    bool coolingPendiente      = false;

    // Modos y averías
    bool modoManual          = false;
    bool averiaCalefaccion   = false;
    bool averiaBomba         = false;
    bool averiaActuador      = false;
    bool sensorSinDatos      = false;
    int  segundosSinLectura  = 0;
};

struct Sector {
    int     idSector        = 0;
    int     invIndex        = 0;
    QString invId;
    QString nombre;         // "Sector 1A"
    QString cultivo;        // "Tomate Pera"
    QString sustrato;       // "Fibra de coco"
    double  potencialMatrico = -18.0; // kPa (centibares)
    double  ce              = 2.3;    // dS/m
    double  ph              = 5.9;
    bool    valvulaAbierta  = false;
    bool    valvulaPendiente = false;
    double  produccionAcum  = 0.0;    // kg/m2
    int     filaMapa        = 0;      // Posición espacial en mapa de cultivos (RF-02)
    int     colMapa         = 0;
};

struct Alarma {
    QString id;             // "AL-01" .. "AL-07"
    QString codigoUnico;    // Ej: "AL-01-INV-03"
    QString tipo;           // "Helada Crítica"
    QString gravedad;       // "P1", "P2", "P3"
    QString invernadero;    // "Invernadero 3 (Sur)"
    QString invId;          // "INV-03"
    QString elemento;       // "Calefacción", "Bomba riego", etc.
    QString hora;           // "09:12:04"
    QString fechaHora;      // "2026-12-21 09:12:04"
    QString estado;         // "Sin reconocer", "Reconocida"
    QString causa;          // Qué ocurrió (ISA-18.2)
    QString consecuencia;   // Riesgo asociado (ISA-18.2)
    QString accionSugerida; // Qué debe hacer el operador (ISA-18.2)
    int     destinoVista = 0; // 0: Supervisión, 1: Sectores
    int     invIndex     = 0;
    bool    requiereRearmeFisico = false; // True para AL-02
};

struct Regla {
    int     id = 0;
    QString codigo;         // "R-01"
    QString nombre;
    QString invernadero;    // "INV-01" | "INV-02" | "INV-03" | "Global"
    QString variable;       // "Tª Interior", "DPV", "Potencial Mátrico", "Radiación"
    QString operador;       // "<" | ">"
    double  umbral = 0.0;
    QString unidad;         // "°C" | "kPa" | "W/m²"
    QString accion;
    QString franjaInicio;   // "07:00"
    QString franjaFin;      // "19:00"
    bool    soloSinViento = false;
    bool    activa = true;
};

struct ConsignaCultivo {
    QString cultivo;        // "Tomate", "Pimiento", "Pepino"
    double  tempDiaMin = 18.0;
    double  tempDiaMax = 28.0;
    double  tempNocheMin = 12.0;
    double  tempNocheMax = 18.0;
    double  dpvMin = 0.4;
    double  dpvMax = 1.5;
    double  capacidadCampo = -10.0; // kPa
    double  puntoMarchitez = -40.0; // kPa
    double  ceMin = 1.8;
    double  ceMax = 3.0;
    double  phMin = 5.5;
    double  phMax = 6.5;
};

struct RegistroHistorico {
    int     id = 0;
    QString fechaHora;      // "2026-12-21 09:12"
    QString tipo;           // "Alarma P1", "Alarma P2", "Alarma P3", "Cosecha", "Control Manual", "Seguridad", "Programación", "Acceso"
    QString descripcion;
    QString usuario;
    QString ubicacion;      // "INV-01", "Sector 1A", "Global"
};

struct RegistroCosecha {
    int     id = 0;
    QString fecha;          // "2026-12-21"
    int     sectorIndex = 0;
    QString sectorNombre;
    QString cultivo;
    double  kgM2 = 0.0;
    QString calidad;        // "Calidad Extra", "Primera", "Segunda"
    double  destrioPct = 0.0;
    QString usuario;
};

struct MuestraTendencia {
    QString etiquetaHora;   // "08:00"
    int     invIndex = 0;
    double  temp = 0.0;
    double  hum  = 0.0;
    double  dpv  = 0.0;
    double  rad  = 0.0;
    bool    cenitalesAct = false;
    bool    calefaccionAct = false;
    bool    riegoAct = false;
};

} // namespace Dominio
