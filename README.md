# 🌱 Proyecto IHM — Interfaz de Supervisión de Invernadero Automatizado
# 🖥️ Sistema HMI Multiplataforma en Qt 6 (QML + C++)

![Qt](https://img.shields.io/badge/Qt-6.x%20(QML%20%7C%20C%2B%2B)-41CD52?logo=qt&logoColor=white)
![Tema](https://img.shields.io/badge/Tema%20A-Invernadero%20Automatizado-2E7D32)
![Plataformas](https://img.shields.io/badge/Resoluci%C3%B3n-1024x600%20%7C%201440x850-blue)
![Persistencia](https://img.shields.io/badge/Hist%C3%B3ricos-SQLite%20%7C%20Qt%20Graphs-orange)
![UPV](https://img.shields.io/badge/UPV-ETSINF%20%7C%20GIIROB-red)

Proyecto de la asignatura **Interfaz Humano-Máquina (IHM)** del Grado en Informática Industrial y Robótica (**ETSINF - Universitat Politècnica de València**).

La aplicación implementa una interfaz de supervisión y control centrada en el usuario para la gestión integral de **3 invernaderos** (**Tomate Pera**, **Pimiento California** y **Pepino Holandés**), diseñada con una paleta ecológica adaptativa tanto para el **panel táctil de la caseta de riego ($1024 \times 600$)** como para el **monitor de escritorio de la oficina ($1440 \times 850$)**.

---

## 📋 Problema del Cliente y Objetivos

El sistema reemplaza los controladores tradicionales basados en pantallas de texto por una interfaz gráfica intuitiva, evitando pérdidas de cosecha provocadas por heladas nocturnas, estrés hídrico o temporales no detectados a tiempo:

- **Control de acceso y seguridad operacional:** Pantalla de autenticación modal (`ViewContrasenya.qml`) que bloquea la manipulación de actuadores y parámetros críticos hasta validar credenciales.
- **Monitorización agronómica avanzada en tiempo real:** Temperatura y humedad relativa (interior y exterior), cálculo automático del **Déficit de Presión de Vapor (DPV en kPa)**, radiación solar ($W/m^2$) y parámetros de sustrato por sector (**potencial mátrico**, **CE** y **pH**).
- **Control dual de actuadores (Automático / Manual):** Gestión individual por invernadero de ventanas cenitales, calefacción, bomba de riego, malla de sombreo, nebulización (*fog*) y electroválvulas de sector, con interbloqueos de seguridad frente a temporal.
- **Gestión prioritaria de alarmas (P1 / P2) y trazabilidad:** Banner superior persistente para alarmas críticas (P1), reconocimiento de incidencias, registro de cosechas ($kg/m^2$ y % de destrío) e histórico completo de eventos.

---

## 🏗️ Arquitectura y Estructura del Repositorio

El prototipo QML se empaqueta mediante el sistema de recursos de Qt (`qml.qrc`) bajo un proyecto **qmake** (`prototipo.pro`), separando el modelo de datos, la navegación y las vistas operativas:

```text
prototipo/
├── prototipo.pro               # Archivo de proyecto Qt (qmake) y configuración de recursos
├── main.cpp                    # Punto de entrada y arranque del motor QQmlApplicationEngine
└── qml.qrc                     # Recursos QML empaquetados en el ejecutable (/)
    ├── main.qml                # Ventana raíz, modelo de datos reactivo, lógica DPV y cambio de resolución
    ├── ModeloDatos.qml         # Estructura base de datos agronómicos, sectores y estado inicial
    ├── ViewContrasenya.qml     # Overlay modal de inicio de sesión y bloqueo de seguridad
    ├── BarraGlobal.qml         # Navegación (5 vistas), telemetría exterior, modo Caseta/Oficina y banner P1
    ├── ViewPrincipales.qml     # Vistas 1 y 2: Supervisión de 3 invernaderos, actuadores, sectores y cosecha
    └── ViewGestion.qml         # Vistas 3, 4 y 5: Centro de alarmas (P1/P2), históricos y programación de reglas
```

### Vistas y Módulos del Sistema

| Vista | Módulo Funcional | Descripción |
| :---: | :--- | :--- |
| **Login** | **Control de Acceso** | Ventana modal centrada (`marc` / `contraseña`) que impide el acceso no autorizado a los actuadores |
| **1** | **Supervisión General** | Tarjetas de los 3 invernaderos con Tª, HR, DPV calculado, radiación y conmutador Automático / Manual |
| **2** | **Sectores y Cosecha** | Telemetría de sustrato (potencial mátrico, CE, pH), electroválvulas y formulario de registro de cosecha |
| **3** | **Centro de Alarmas** | Listado priorizado por gravedad (`P1` Crítica / `P2` Aviso), reconocimiento y acceso directo al fallo |
| **4** | **Históricos** | Registro cronológico unificado de alarmas, acciones manuales, cosechas y reglas ejecutadas |
| **5** | **Programación** | Consulta y creación de reglas automatizadas por variable agronómica, acción y franja horaria |

---

## 🛠️ Requisitos Técnicos

- **Framework:** **Qt 6** (`QtQuick`, `QtQuick.Controls.Basic`, `QtQuick.Layouts`).
- **Lenguajes:** **QML** para la interfaz declarativa y lógica de prototipado; **C++17** para el arranque y futura integración con el simulador.
- **Módulos adicionales (Entrega 5):** `QtGraphs` / `QtCharts` (curvas climáticas e hídricas) y `QtSql` (**SQLite**).
- **Build System:** **qmake** (`prototipo.pro`).

---

## 🚀 Compilación y Ejecución

### Desde Qt Creator
1. Abre **Qt Creator** y selecciona **Abrir proyecto** (`Ctrl + O`) apuntando al archivo `prototipo.pro`.
2. Selecciona el kit de **Qt 6** instalado en el equipo.
3. Compila con `Ctrl + B` y ejecuta con `Ctrl + R`.
4. **Credenciales del prototipo:** Usuario `marc` · Contraseña `contraseña` (pre-rellenadas por defecto para agilizar pruebas).

### Desde Terminal
```bash
mkdir build && cd build
qmake ../prototipo.pro
make -j$(nproc)
./prototipo
```

---

## 🧪 Escenarios Simulables y Validación en el Prototipo

La vista de **Supervisión General** incluye disparadores interactivos para validar la respuesta de la interfaz ante situaciones críticas:

| Escenario Simulado | Condición Provocada | Comportamiento de la IHM |
| :--- | :--- | :--- |
| **❄️ Helada en INV-03 (UC-02)** | Caída térmica a `3.1 °C` (< `4.0 °C`) con fallo de arranque automático en calefacción | Alarma crítica `P1`, banner rojo persistente superior, borde de alerta en tarjeta y resolución al activar calefacción en Modo Manual |
| **🌬️ Viento Fuerte / Lluvia (AL-04)** | Temporal exterior detectado a nivel global | Cierre forzoso de ventanas cenitales en los 3 invernaderos, alarma `P2` y bloqueo de seguridad (`BLOQ. VIENTO`) en control manual |
| **🌡️ DPV Fuera de Rango (AL-05)** | Déficit de presión de vapor en `1.83 kPa` (> `1.5 kPa`) en INV-02 | Resaltado preventivo en naranja del indicador DPV y aviso `P2` por riesgo de cierre estomático |

---

## 📅 Estado de Entregas (Proceso DCU)

- [x] **Entrega 1 (15%):** Especificación de requisitos (entrevistas con usuarios del dominio agrícola, personas, Volere reducida y análisis de competencia)
- [x] **Entrega 2 (15%):** Escenarios de tarea y uso, HTA, tabla de errores y casos de uso concretos
- [x] **Entrega 3 (15%):** Diseño conceptual, objetos de tarea, diagrama de contenidos, asignación de funciones y diseño de alarmas
- [ ] **Entrega 4 (15%):** Prototipo navegable completo en QML con estética ecológica, login modal, simulaciones de fallo y vista adaptativa Caseta/Oficina (`tag: v0.4-prototipo`)
- [ ] **Entrega 5 (30%):** Conexión con el simulador C++, gráficas históricas en SQLite/Qt Graphs, manual de usuario y defensa final (`tag: v1.0-final`)
