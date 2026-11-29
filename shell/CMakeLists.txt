# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later

# The Tick-Tock shell package, installed where plasmashell looks for shells.
kpackage_install_package(${TICKTOCK_SHELL_PACKAGE} ${TICKTOCK_SHELL_PACKAGE} shells plasma)

# A copy in the build tree, so tests and the nested session can load the package
# without installing it: XDG_DATA_DIRS=<build>/share:...
add_custom_target(ticktock_stage_shell_package ALL
    COMMAND ${CMAKE_COMMAND} -E rm -rf "${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}"
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/${TICKTOCK_SHELL_PACKAGE}"
        "${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}"
    COMMENT "Staging the shell package in ${TICKTOCK_STAGE_DIR}")
