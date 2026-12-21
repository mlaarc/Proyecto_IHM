# 🌱 Proyecto IHM — Interfaz de Supervisión de Invernadero Automatizado
# 🖥️ Sistema HMI Multiplataforma en Qt 6 (QML + C++)

![Qt](https://img.shields.io/badge/Qt-6.x%20(QML%20%7C%20C%2B%2B)-41CD52?logo=qt&logoColor=white)
![Tema](https://img.shields.io/badge/Tema%20A-Invernadero%20Automatizado-2E7D32)
![Plataformas](https://img.shields.io/badge/Resoluci%C3%B3n-1024x600%20%7C%201920x1080-blue)
![Persistencia](https://img.shields.io/badge/Hist%C3%B3ricos-SQLite%20%7C%20CSV-orange)
![UPV](https://img.shields.io/badge/UPV-ETSINF%20%7C%20GIIROB-red)

Proyecto de la asignatura **Interfaz Humano-Máquina (IHM)** del Grado en Informática Industrial y Robótica (**ETSINF - Universitat Politècnica de València**).

La aplicación implementa una interfaz de supervisión y control centrada en el usuario para la gestión integral de **3 invernaderos** (**Tomate**, **Pimiento** y **Pepino**), con soporte de **Modo Día / Modo Noche** (`Estilo.qml`) y diseño adaptativo tanto para el **panel táctil de la caseta de riego ($1024 \times 600$)** como para el **monitor de escritorio de la oficina ($1920 \times 1080$)**.

---

## 📋 Problema del Cliente y Objetivos

El sistema reemplaza los controladores tradicionales basados en pantallas de texto por una interfaz gráfica intuitiva, evitando pérdidas de cosecha provocadas por heladas nocturnas, estrés hídrico o temporales no detectados a tiempo:

- **Control de acceso y seguridad operacional:** Pantalla de autenticación modal (`ViewLogin.qml` + `ControlAcceso` en C++) con dos perfiles diferenciados: **Técnico** (acceso completo, incluyendo Programación y Consignas) y **Agricultor** (operación diaria en caseta sin edición de consignas avanzadas).
- **Monitorización agronómica avanzada en tiempo real:** Temperatura y humedad relativa (interior y exterior), cálculo automático del **Déficit de Presión de Vapor (DPV en kPa)**, radiación solar ($W/m^2$) y parámetros de sustrato por sector (**potencial mátrico**, **CE** y **pH**).
- **Control dual de actuadores (Automático / Manual):** Gestión individual por invernadero de ventanas cenitales, calefacción, bomba de riego, malla de sombreo, nebulización (*fog*), recirculadores y electroválvulas de sector, con confirmación en dos pasos para equipos críticos e interbloqueos de seguridad frente a temporal.
- **Gestión prioritaria de alarmas (ISA-18.2 / ISA-101) y trazabilidad:** Banner superior dinámico para alarmas críticas (`P1`), silenciado acústico/visual, checklist físico previo al rearme de bomba (`AL-02`), registro de cosechas en SQLite e histórico completo filtrable y exportable a **CSV**.
- **Tema Día / Modo Noche adaptativo:** Sincronización global de la paleta ecológica oscura/clara desde `Main.qml` (`Binding` hacia `Estilo.oscuro`) que además ajusta la prioridad de determinadas alarmas (`AL-07`).

---

## 🏗️ Arquitectura y Estructura del Repositorio

El proyecto sigue una separación estricta entre la **capa lógica en C++** (`Q_PROPERTY`, *signals/slots*, modelos `QAbstractListModel` / `QAbstractTableModel` y **SQLite**) y la **interfaz declarativa en QML** empaquetada mediante `qml.qrc`:

    aplicacion_final/
    ├── aplicacion_final.pro          # Archivo de proyecto Qt (qmake)
    ├── Headers/
    │   ├── basedatos.h               # Persistencia local en SQLite
    │   ├── controlacceso.h           # Autenticación y gestión de roles (Técnico / Agricultor)
    │   ├── controladorapp.h          # Controlador principal expuesto a QML (appCtrl)
    │   ├── datos.h                   # Estructuras de datos agronómicos, alarmas y registros
    │   ├── modelos.h                 # Modelos Qt para vistas y tablas
    │   └── simuladorinvernadero.h    # Motor de simulación climática y fallos AL-01 a AL-07
    ├── Sources/
    │   ├── basedatos.cpp
    │   ├── controlacceso.cpp
    │   ├── controladorapp.cpp
    │   ├── main.cpp                  # Punto de entrada y arranque de QQmlApplicationEngine
    │   ├── modelos.cpp
    │   └── simuladorinvernadero.cpp
    └── Resources/
        └── qml.qrc
            └── /
                ├── estilo/
                │   ├── Estilo.qml                # Singleton con paleta Día/Noche, tipografía y helpers ISA-18.2
                │   └── qmldir
                ├── BarraGlobal.qml               # Navegación (5 vistas), clima exterior, reloj, Oficina/Caseta y banner P1
                ├── BotonAccion.qml               # Botón reutilizable con variantes semánticas y soporte Día/Noche
                ├── DialogoAlarmaBomba.qml        # Checklist físico previo al rearme de bomba (AL-02)
                ├── DialogoConfirmacion.qml       # Confirmación en dos pasos para acciones críticas
                ├── GraficaTendencia.qml          # Gráfica de curvas climáticas y banda de actuadores (24 h)
                ├── Main.qml                      # ApplicationWindow, MenuBar, tema Día/Noche y diálogo Acerca de
                ├── MapaSectores.qml              # Visualización interactiva de los 6 sectores (1A–3B)
                ├── TarjetaInvernadero.qml        # Tarjeta individual de invernadero con KPIs y actuadores
                ├── ViewAlarmas.qml               # Vista 3: Centro de alarmas priorizadas (P1 / P2 / P3)
                ├── ViewHistoricos.qml            # Vista 4: Tendencias, tabla SQLite filtrable y exportación CSV
                ├── ViewLogin.qml                 # Overlay modal de inicio de sesión adaptado a Día/Noche
                ├── ViewProgramacion.qml          # Vista 5: Reglas y consignas día/noche (solo perfil Técnico)
                ├── ViewSectores.qml              # Vista 2: Detalle de sustrato, válvulas y registro de cosecha
                └── ViewSupervision.qml           # Vista 1: Panel general de los 3 invernaderos

### Vistas y Módulos del Sistema

| Vista | Módulo Funcional | Descripción |
| :---: | :--- | :--- |
| **Login** | **Control de Acceso** | Ventana modal centrada validada en C++ (`ControlAcceso`) que bloquea el acceso no autorizado |
| **1** | **Supervisión General (`1. Clima`)** | Tarjetas de los 3 invernaderos (`INV-01` Norte, `INV-02` Central, `INV-03` Sur) con Tª, HR, DPV, radiación y actuadores |
| **2** | **Sectores y Cosecha (`2. Sectores`)** | Telemetría de sustrato de los 6 sectores (`1A`–`3B`), electroválvulas y registro de cosecha en SQLite |
| **3** | **Centro de Alarmas (`3. Alarmas`)** | Listado priorizado (`P1` Crítica / `P2` Aviso / `P3` Info), silenciado, reconocimiento y checklist de rearme |
| **4** | **Históricos (`4. Históricos`)** | Curvas de las últimas 24 h (Tª, HR, DPV y banda de actuadores), tabla SQLite filtrable y exportación CSV |
| **5** | **Programación (`5. Reglas`)** | Configuración de consignas día/noche por cultivo (restringida al perfil Técnico) |

---

## 🚀 Compilación y Ejecución

### Desde Qt Creator
1. Abre **Qt Creator** y selecciona **Abrir proyecto** (`Ctrl + O`) apuntando al archivo de proyecto (`.pro` o `CMakeLists.txt`).
2. Selecciona el kit de **Qt 6** instalado en el equipo.
3. Ejecuta **Build → Clean All** y después **Build → Rebuild All** para asegurar que se empaquetan todos los recursos QML.
4. Ejecuta con `Ctrl + R`. La aplicación arranca por defecto en **Modo Oficina (1920×1080)**.

### Credenciales de Acceso

| Perfil | Usuario | Contraseña | Permisos |
| :--- | :--- | :--- | :--- |
| **Técnico** | `marc` | `1234` | Acceso completo (incluye Programación y Consignas) |
| **Técnico** | `tecnico` | `tecnico2026` | Acceso completo (incluye Programación y Consignas) |
| **Agricultor** | `agricultor` | `campo2026` | Operación diaria en caseta (sin edición de consignas) |

---

## 🧪 Escenarios Simulables y Validación

Desde el menú superior **Simulación (Demo)** y el botón **Simular Fallos** de la vista de supervisión se pueden disparar escenarios críticos para validar la respuesta de la IHM:

| Escenario Simulado | Condición Provocada | Comportamiento de la IHM |
| :--- | :--- | :--- |
| **❄️ AL-01: Helada en INV-03 (P1)** | Caída térmica a `3.1 °C` (< `4.0 °C`) con fallo de arranque en calefacción | Alarma crítica `P1`, banner rojo parpadeante, aviso acústico y resolución al activar calefacción en Modo Manual |
| **💧 AL-02: Fallo bomba INV-01 (P1)** | Caída brusca de presión / nivel mínimo en balsa | Corte de seguridad de la bomba, alarma `P1` y exigencia de checklist físico previo al rearme |
| **⚙️ AL-03: Fallo actuador INV-02 (P2)** | Motor de malla de sombreo sin señal de final de carrera | Aviso `P2` por posible exceso de radiación y estrés térmico |
| **🌬️ AL-04: Viento / Lluvia (P2)** | Temporal exterior detectado (`54 km/h`, `14.5 mm`) | Cierre forzoso de cenitales, alerta naranja en píldora meteorológica de `BarraGlobal` y aviso `P2` |
| **🌡️ AL-05: DPV alto INV-02 (P2)** | Déficit de presión de vapor elevado (> `1.50 kPa`) | Resaltado preventivo y aviso `P2` por riesgo de cierre estomático en pimiento |
| **🧪 AL-06: Riego/CE/pH Sector 1A (P2)** | Desviación de parámetros de sustrato en Sector 1A | Aviso `P2` y normalización al abrir electroválvula de riego |
| **📡 AL-07: Fallo sensor INV-03** | Pérdida de lectura de sensor en INV-03 | Prioridad dinámica según **Modo Día** (`P3` info) o **Modo Noche** (`P1` crítica) |

---

## 📅 Estado de Entregas (Proceso DCU)

- [x] **Entrega 1 (15%):** Especificación de requisitos (entrevistas con usuarios del dominio agrícola, personas, Volere reducida y análisis de competencia)
- [x] **Entrega 2 (15%):** Escenarios de tarea y uso, HTA, tabla de errores y casos de uso concretos
- [x] **Entrega 3 (15%):** Diseño conceptual, objetos de tarea, diagrama de contenidos, asignación de funciones y diseño de alarmas
- [x] **Entrega 4 (15%):** Prototipo navegable completo en QML con estética ecológica, login modal, simulaciones de fallo y vista adaptativa Caseta/Oficina (`tag: v0.4-prototipo`)
- [x] **Entrega 5 (30%):** Conexión con el simulador C++, persistencia en SQLite, exportación CSV, gráficas históricas, Modo Día/Noche y versión final (`tag: v1.0-final`)
