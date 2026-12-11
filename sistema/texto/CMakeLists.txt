# Borealis OS · Grosor del texto (os-parche-grosor-texto): módulo QML "Borealis.Texto" con el singleton
# Grosor. Lo usan todas nuestras piezas (Barra, Aura, Centro rápido, Todas las apps, Ajustes, Archivos…).
cmake_minimum_required(VERSION 3.20)
project(borealis-texto CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml)
qt_standard_project_setup()

qt_add_qml_module(borealistexto
    URI Borealis.Texto
    VERSION 1.0
    PLUGIN_TARGET borealistexto
    OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/Borealis/Texto
    SOURCES grosor.h grosor.cpp tema.h tema.cpp
)
target_link_libraries(borealistexto PRIVATE Qt6::Core Qt6::Gui Qt6::Qml)
