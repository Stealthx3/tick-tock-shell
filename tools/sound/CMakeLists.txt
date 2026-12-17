# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The sound harness (README.md): the probe, which the shell's programs load as
# their sound backend, and the recorder. Standalone, not part of the shell's
# build. Needs Qt 6, libpipewire and tick-tock-themes' soundbackend.h.
cmake_minimum_required(VERSION 3.24)
project(TickTockSoundHarness LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_AUTOMOC ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()
set(TICKTOCK_THEMES_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../tick-tock-themes" CACHE PATH "A tick-tock-themes checkout")
find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick)
find_package(PkgConfig REQUIRED)
pkg_check_modules(PIPEWIRE REQUIRED IMPORTED_TARGET libpipewire-0.3)

add_library(ttsoundprobe MODULE probe.cpp)
set_target_properties(ttsoundprobe PROPERTIES PREFIX "")
target_include_directories(ttsoundprobe PRIVATE "${TICKTOCK_THEMES_SOURCE_DIR}/src/renderer")
target_link_libraries(ttsoundprobe PRIVATE Qt6::Core Qt6::Gui Qt6::Quick)

add_executable(ttsoundrecord record.cpp)
target_link_libraries(ttsoundrecord PRIVATE PkgConfig::PIPEWIRE)

# Shows one QML file, for a scenario that needs a part of the shell alone.
add_executable(ttsoundqml qmlfile.cpp)
target_link_libraries(ttsoundqml PRIVATE Qt6::Gui Qt6::Quick)
