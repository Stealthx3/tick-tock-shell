# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later

# The Tick-Tock shell package, installed where plasmashell looks for shells.
kpackage_install_package(${TICKTOCK_SHELL_PACKAGE} ${TICKTOCK_SHELL_PACKAGE} shells plasma)

# Ember's lock screen is drawn with the login screen's dial, field, picture and
# pills. They are tick-tock-themes', at its pin like the rest of it, and go
# beside contents/lockscreen/ember in the package (docs/lock-screen.md).
set(_lock_parts "${CMAKE_CURRENT_BINARY_DIR}/lockscreen-ember")
set(_lock_parts_list "${ticktockthemes_SOURCE_DIR}/cmake/EmberLockScreen.cmake")
if(NOT EXISTS "${_lock_parts_list}")
    message(FATAL_ERROR "tick-tock-themes at its pin has no cmake/EmberLockScreen.cmake: Ember's lock screen needs a newer one")
endif()
include("${_lock_parts_list}")
ticktock_ember_lock_screen_parts("${_lock_parts}")
install(DIRECTORY "${_lock_parts}/"
    DESTINATION "${KDE_INSTALL_DATADIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}/contents/lockscreen/ember")

# A copy in the build tree, so tests and the nested session can load the package
# without installing it: XDG_DATA_DIRS=<build>/share:...
add_custom_target(ticktock_stage_shell_package ALL
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/${TICKTOCK_SHELL_PACKAGE}"
        "${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${_lock_parts}"
        "${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}/contents/lockscreen/ember"
    # The input rows, without which the lock pie does not open; installed they
    # are tick-tock-input's.
    COMMAND ${CMAKE_COMMAND} -E make_directory "${TICKTOCK_STAGE_DIR}/tick-tock/input"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${ticktockinput_SOURCE_DIR}/data/desktop-release1.json"
        "${TICKTOCK_STAGE_DIR}/tick-tock/input/desktop-release1.json"
    COMMENT "Staging the shell package in ${TICKTOCK_STAGE_DIR}")
