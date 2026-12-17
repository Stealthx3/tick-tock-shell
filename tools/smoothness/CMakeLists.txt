# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The smoothness harness's probe (README.md). Not part of the shell's build or
# its package: it needs Qt's private headers and is only for measuring.
cmake_minimum_required(VERSION 3.24)
project(ttframes LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Quick)
find_package(Qt6QuickPrivate QUIET) # separate from Qt 6.9 on
add_library(ttframes MODULE ttframes.cpp)
set_target_properties(ttframes PROPERTIES PREFIX "" NO_SONAME ON)
target_link_libraries(ttframes PRIVATE Qt6::Quick Qt6::QuickPrivate ${CMAKE_DL_LIBS})
