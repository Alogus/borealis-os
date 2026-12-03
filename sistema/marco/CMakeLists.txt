# Borealis OS · Marco de las ventanas (ficha os-ventanas § 2)
# Se compila dentro de la misma base de Kinoite para que encaje con su KWin.
cmake_minimum_required(VERSION 3.20)
project(borealis-marco CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets DBus)
find_package(KDecoration3 REQUIRED)
find_package(KF6CoreAddons REQUIRED)

add_library(org.borealis.marco MODULE marco.cpp)
# La píldora compartida con nuestras apps (sistema/comun/pildora.h)
target_include_directories(org.borealis.marco PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../comun)
set_target_properties(org.borealis.marco PROPERTIES PREFIX "")
target_link_libraries(org.borealis.marco PRIVATE
    Qt6::Core Qt6::Gui Qt6::Widgets Qt6::DBus
    KDecoration3::KDecoration
    KF6::CoreAddons)
