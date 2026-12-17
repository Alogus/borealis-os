# Borealis OS · Bienvenida (ficha os-bienvenida v2.1): el arranque de la app (la interfaz es QML)
cmake_minimum_required(VERSION 3.20)
project(borealis-bienvenida CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick)
find_package(KF6Config REQUIRED)

add_executable(borealis-bienvenida main.cpp)
target_include_directories(borealis-bienvenida PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../comun)
# Modo prueba (solo alfa; la beta y la estable se construyen con -DBOREALIS_MODO_PRUEBA=OFF)
option(BOREALIS_MODO_PRUEBA "Leer la interfaz de la carpeta de prueba con borealis-prueba" ON)
if(BOREALIS_MODO_PRUEBA)
    target_compile_definitions(borealis-bienvenida PRIVATE BOREALIS_MODO_PRUEBA)
endif()
target_link_libraries(borealis-bienvenida PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick KF6::ConfigCore)
