# Borealis OS · Ajustes (ficha os-ajustes v2): el arranque de la app (la interfaz es QML)
cmake_minimum_required(VERSION 3.20)
project(borealis-ajustes CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Network DBus)
find_package(KF6Config REQUIRED)
find_package(KF6WindowSystem REQUIRED)

add_executable(borealis-ajustes main.cpp ../comun/pildora_qml.h ../comun/ventana_qml.h)
# La píldora compartida con el marco del sistema (sistema/comun)
target_include_directories(borealis-ajustes PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../comun)
# Modo prueba (solo alfa; la beta y la estable se construyen con -DBOREALIS_MODO_PRUEBA=OFF)
option(BOREALIS_MODO_PRUEBA "Leer la interfaz de la carpeta de prueba con borealis-prueba" ON)
if(BOREALIS_MODO_PRUEBA)
    target_compile_definitions(borealis-ajustes PRIVATE BOREALIS_MODO_PRUEBA)
endif()
target_link_libraries(borealis-ajustes PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Network Qt6::DBus KF6::ConfigCore KF6::WindowSystem)

# Mide el icono de una app de terceros (brillo, aire, tamaño): ficha os-iconos-terceros
add_executable(borealis-medir-icono medir_icono.cpp)
target_link_libraries(borealis-medir-icono PRIVATE Qt6::Core Qt6::Gui)
