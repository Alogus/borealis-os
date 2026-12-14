# Borealis OS · "Confirma que eres tú" (avisos y permisos § 5): nuestro agente de polkit, la misma
# ventana para todo el sistema. Reemplaza a polkit-kde-agent-1. La interfaz es QML.
cmake_minimum_required(VERSION 3.20)
project(borealis-confirma CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick DBus)
find_package(PolkitQt6-1 REQUIRED)

add_executable(borealis-confirma main.cpp)
target_link_libraries(borealis-confirma PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::DBus
    PolkitQt6-1::Core PolkitQt6-1::Agent)
