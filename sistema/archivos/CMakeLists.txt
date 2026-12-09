# Borealis OS · Archivos (fichas os-archivos v1 y os-archivos-velocidad): el motor en C++ y la
# interfaz en QML (/usr/share/borealis/archivos)
cmake_minimum_required(VERSION 3.20)
project(borealis-archivos CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick DBus)
find_package(KF6Config REQUIRED)
find_package(KF6WindowSystem REQUIRED)
find_package(KF6KIO REQUIRED)
find_package(KF6JobWidgets REQUIRED)
find_package(KF6Service REQUIRED)

add_executable(borealis-archivos main.cpp modelo.cpp lector.cpp miniaturas.cpp lugares.cpp acciones.cpp
    servicio.cpp conflictos.cpp ../comun/pildora_qml.h ../comun/ventana_qml.h)
# La píldora compartida con el marco del sistema (sistema/comun)
target_include_directories(borealis-archivos PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../comun)
# Modo prueba (solo alfa; la beta y la estable se construyen con -DBOREALIS_MODO_PRUEBA=OFF)
option(BOREALIS_MODO_PRUEBA "Leer la interfaz de la carpeta de prueba con borealis-prueba" ON)
if(BOREALIS_MODO_PRUEBA)
    target_compile_definitions(borealis-archivos PRIVATE BOREALIS_MODO_PRUEBA)
endif()
target_link_libraries(borealis-archivos PRIVATE
    Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::DBus
    KF6::ConfigCore KF6::WindowSystem KF6::KIOCore KF6::KIOGui KF6::JobWidgets KF6::Service)
