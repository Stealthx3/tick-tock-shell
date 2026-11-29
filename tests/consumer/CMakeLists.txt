# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Checks the installed packages from outside the build: every component's
# versioned CMake package is found. Run by CI after `cmake --install`:
#   cmake -S tests/consumer -B build-consumer -DCMAKE_PREFIX_PATH=<prefix> \
#         -DTICKTOCK_PACKAGES="TickTockPieEngine;TickTockInput;..."
cmake_minimum_required(VERSION 3.24)
project(TickTockConsumer LANGUAGES CXX)
if(NOT TICKTOCK_PACKAGES)
    message(FATAL_ERROR "set TICKTOCK_PACKAGES to the packages in version-pins.txt")
endif()
foreach(_pkg IN LISTS TICKTOCK_PACKAGES)
    find_package(${_pkg} 0.1 REQUIRED)
    message(STATUS "found ${_pkg} ${${_pkg}_VERSION} (QML module ${${_pkg}_QML_URI})")
endforeach()
