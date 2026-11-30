# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Tick-Tock integration build: one build covers the whole shell. Every
# component project comes in at the commit pinned in version-pins.txt.

cmake_minimum_required(VERSION 3.24)

project(TickTockShell VERSION 0.1.0 LANGUAGES CXX)

set(QT_MIN_VERSION "6.8.0")
set(KF_MIN_VERSION "6.13.0")

find_package(ECM ${KF_MIN_VERSION} REQUIRED NO_MODULE)
list(APPEND CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs6)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(FeatureSummary)
include(FetchContent)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(TICKTOCK_BUILD_RENDERER "Build the renderer layer of every component" ON)
option(TICKTOCK_BUILD_HOST "Build the Plasma host: session, shell package and component host code" ON)
set(TICKTOCK_LOCAL_SOURCES "" CACHE PATH
    "Folder holding checkouts of the component projects (tick-tock-pie-engine, ...); each one found there replaces its pin")
set(TICKTOCK_GIT_BASE "https://github.com/Stealthx3" CACHE STRING "Where the component projects are cloned from")

set(TICKTOCK_SHELL_PACKAGE "org.ticktock.desktop")
set(TICKTOCK_STAGE_DIR "${CMAKE_BINARY_DIR}/share")

# ---- the component projects at their pinned commits ----------------------------
# version-pins.txt: one line per component, "<CMake package> <repository> <commit>".
file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/version-pins.txt" _pin_lines REGEX "^[A-Za-z]")
set(TICKTOCK_COMPONENTS "")
foreach(_line IN LISTS _pin_lines)
    string(REGEX REPLACE "[ \t]+" ";" _fields "${_line}")
    list(LENGTH _fields _n)
    if(NOT _n EQUAL 3)
        message(FATAL_ERROR "version-pins.txt: expected '<package> <repository> <commit>', got '${_line}'")
    endif()
    list(GET _fields 0 _pkg)
    list(GET _fields 1 _repo)
    list(GET _fields 2 _commit)
    if(NOT _commit MATCHES "^[0-9a-f]+$")
        message(FATAL_ERROR "version-pins.txt: ${_pkg} must be pinned to a commit id, got '${_commit}'")
    endif()
    if(_pkg IN_LIST TICKTOCK_COMPONENTS)
        message(FATAL_ERROR "version-pins.txt: ${_pkg} is pinned twice; keep one line per component")
    endif()
    string(TOUPPER "${_pkg}" _upper)
    if(TICKTOCK_LOCAL_SOURCES AND EXISTS "${TICKTOCK_LOCAL_SOURCES}/${_repo}/CMakeLists.txt")
        set(FETCHCONTENT_SOURCE_DIR_${_upper} "${TICKTOCK_LOCAL_SOURCES}/${_repo}")
        message(STATUS "${_pkg}: local checkout ${TICKTOCK_LOCAL_SOURCES}/${_repo} (pin ${_commit} not used)")
    else()
        message(STATUS "${_pkg}: ${_repo} at ${_commit}")
    endif()
    FetchContent_Declare(${_pkg}
        GIT_REPOSITORY "${TICKTOCK_GIT_BASE}/${_repo}.git"
        GIT_TAG "${_commit}"
    )
    list(APPEND TICKTOCK_COMPONENTS ${_pkg})
    set(TICKTOCK_REPO_${_pkg} ${_repo})
endforeach()
# The title bar hook (tick-tock-context-pies), the one compiled KWin exception,
# is built in the integration build only, with the Plasma host.
if(TICKTOCK_BUILD_HOST)
    set(TICKTOCK_BUILD_KWIN_HOOK ON CACHE BOOL "Build the title bar hook, the one compiled KWin exception")
endif()
FetchContent_MakeAvailable(${TICKTOCK_COMPONENTS})

# ---- the Plasma host owned by this project -----------------------------------
if(TICKTOCK_BUILD_HOST)
    find_package(KF6 ${KF_MIN_VERSION} REQUIRED COMPONENTS Package)
    add_subdirectory(session)
    add_subdirectory(shell)
endif()

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()

feature_summary(WHAT ALL INCLUDE_QUIET_PACKAGES FATAL_ON_MISSING_REQUIRED_PACKAGES)
