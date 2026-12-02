# 🌱 Proyecto IHM — Interfaz de Supervisión de Invernadero Automatizado
# 🖥️ Sistema HMI Multiplataforma en Qt 6 (QML + C++)

![Qt](https://img.shields.io/badge/Qt-6.x%20(QML%20%7C%20C%2B%2B)-41CD52?logo=qt&logoColor=white)
![Tema](https://img.shields.io/badge/Tema%20A-Invernadero%20Automatizado-2E7D32)
![Plataformas](https://img.shields.io/badge/Resoluci%C3%B3n-1024x600%20%7C%201920x1080-blue)
![Persistencia](https://img.shields.io/badge/Hist%C3%B3ricos-SQLite%20%7C%20Qt%20Graphs-orange)
![UPV](https://img.shields.io/badge/UPV-ETSINF%20%7C%20GIIROB-red)

Proyecto de la asignatura **Interfaz Humano-Máquina (IHM)** del Grado en Informática Industrial y Robótica (**ETSINF - Universitat Politècnica de València**).

La aplicación implementa una interfaz de supervisión y control centrada en el usuario para la gestión integral de **3 invernaderos de tomate y pimiento**, diseñada para operar de forma adaptativa tanto en el **panel táctil de la caseta de riego ($1024 \times 600$)** como en el **ordenador de escritorio de la oficina ($1920 \times 1080$)**.

---

## 📋 Problema del Cliente y Objetivos

El sistema reemplaza el controlador actual basado en pantalla de texto (únicamente comprensible para el instalador) por una interfaz gráfica intuitiva para agricultores y técnicos agrícolas, evitando pérdidas de cosecha como las provocadas por heladas nocturnas no detectadas a tiempo:

* **Monitorización agronómica en tiempo real:** Temperatura y humedad (interior y exterior), humedad del suelo por sector de cultivo y radiación solar.
* **Control de actuadores:** Gestión visual en modo **Automático** y **Manual** de bombas de riego, electroválvulas, ventanas cenitales, calefacción y mallas de sombreo.
* **Gestión crítica de anomalías:** Detección inmediata y registro persistente de heladas, averías en bombas, pérdida de señal en sensores y cortes de suministro de agua.

---

## 🏗️ Arquitectura y Estructura del Repositorio

La aplicación sigue una separación estricta entre presentación (**QML**) y lógica (**C++**), comunicándose con el simulador del invernadero exclusivamente a través de su interfaz pública (propiedades y señales, sin modificar la clase base):

```text
proyecto_ihm/
├── CMakeLists.txt              # Configuración de compilación Qt 6 (QML, C++, Qt Graphs/Charts, SQLite)
├── main.cpp                    # Punto de entrada, exposición del simulador y arranque del motor QML
├── simulator/                  # Clase C++ del simulador del invernadero (interfaz pública sin modificar)
├── src/                        # Lógica de control en C++ y gestor de base de datos SQLite
├── qml/                        # Interfaz gráfica en Qt Quick (QML)
│   ├── Main.qml                # Layout principal adaptativo (caseta 1024x600 / oficina 1920x1080)
│   ├── supervision/            # Parte 1: Supervisión general de los 3 invernaderos y control manual/auto
│   ├── alarms/                 # Parte 2: Gestión de alarmas críticas, avisos y reconocimiento
│   ├── trends/                 # Parte 3: Tendencias climáticas/hídricas e históricos (Qt Graphs / Charts)
│   └── schedule/               # Parte 4: Programación de consignas de riego y control climático
└── docs/                       # Documentación DCU (Entregables 1–5, entrevistas, HTA y manual de usuario)
```

### Reparto de Módulos del Sistema

| Parte | Módulo Funcional | Descripción |
| :---: | :--- | :--- |
| **1** | **Supervisión general** | Estado global de los 3 invernaderos de tomate y pimiento, lectura de sensores y accionamiento manual/automático |
| **2** | **Alarmas** | Notificación prioritaria de fallos (helada, bomba averiada, sensor sin datos, corte de agua) y registro en SQLite |
| **3** | **Tendencias e históricos** | Gráficas temporales de clima y riego mediante `Qt Graphs` / `Qt Charts` y consulta de eventos pasados |
| **4** | **Programación del riego y del clima** | Configuración de ciclos de riego por sector y consignas de calefacción, ventanas y sombreo |

---

## 🛠️ Requisitos Técnicos

* **Framework:** **Qt 6** (versión instalada en los equipos de laboratorio de la ETSINF).
* **Lenguajes:** **Qt Quick (QML)** para la interfaz y **C++17** para la lógica y persistencia.
* **Módulos Qt autorizados:**
  * `QtQuick` / `QtQuick.Controls`
  * `QtGraphs` o `QtCharts` (gráficas de tendencias)
  * `QtSql` (almacenamiento del histórico de alarmas y eventos en **SQLite**)
* **Build System:** CMake `3.16+`.

---

## 🚀 Compilación y Ejecución (Laboratorio)

### Desde Qt Creator
1. Abre **Qt Creator** y selecciona **Abrir proyecto** (`Ctrl + O`) apuntando al archivo `CMakeLists.txt` raíz.
2. Selecciona el kit de **Qt 6** disponible en el equipo del laboratorio.
3. Compila con `Ctrl + B` y ejecuta con `Ctrl + R`.

### Desde Terminal
```bash
mkdir build && cd build
qt-cmake ..
cmake --build . --parallel
./proyecto_ihm
```

---

## 🧪 Fallos Simulables y Validación

Durante las pruebas de evaluación y defensa, el sistema responde ante los siguientes fallos inyectados desde el simulador del invernadero:

| Fallo en el Simulador | Consecuencia en el Invernadero | Comportamiento de la IHM |
| :--- | :--- | :--- |
| **❄️ Helada** | Caída térmica nocturna con riesgo de daño en tomate y pimiento | Alarma crítica inmediata, aviso de activación de calefacción y cierre de ventanas cenitales |
| **⚙️ Bomba averiada** | Fallo en el grupo de impulsión de riego | Señalización del actuador en estado de error, alerta al operario y registro en histórico |
| **📡 Sensor sin datos** | Pérdida de comunicación con sonda interior/exterior o de suelo | Indicador visual de dato no disponible (`N/A`) sin comprometer el resto de la supervisión |
| **🚰 Corte de agua** | Falta de suministro hídrico en la red de riego | Alarma de suministro interrumpido y bloqueo preventivo de ciclos de riego |

---

## 📅 Estado de Entregas (Proceso DCU)

* [x] **Entrega 1 (15%):** Especificación de requisitos (entrevistas con usuarios del dominio agrícola, personas, Volere reducida y análisis de competencia)
* [x] **Entrega 2 (15%):** Escenarios de tarea y uso, HTA, tabla de errores y casos de uso concretos
* [x] **Entrega 3 (15%):** Diseño conceptual, objetos de tarea, diagrama de contenidos, asignación de funciones y diseño de alarmas
* [ ] **Entrega 4 (15%):** Prototipo de baja fidelidad evaluado ($\ge 3$ usuarios) y prototipo navegable en QML (`tag: v0.4-prototipo`)
* [ ] **Entrega 5 (30%):** Aplicación conectada al simulador, manual de usuario breve y demostración con fallos provocados (`tag: v1.0-final`)
