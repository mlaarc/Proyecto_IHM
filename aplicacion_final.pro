QT += quick quickcontrols2 sql

CONFIG += c++17

TARGET = invernadero_ihm

SOURCES += \
    main.cpp \
    simuladorinvernadero.cpp \
    controlacceso.cpp \
    basedatos.cpp \
    modelos.cpp \
    controladorapp.cpp

HEADERS += \
    datos.h \
    simuladorinvernadero.h \
    controlacceso.h \
    basedatos.h \
    modelos.h \
    controladorapp.h

RESOURCES += qml.qrc

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
