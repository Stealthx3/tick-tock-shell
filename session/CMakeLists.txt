# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later

set(TICKTOCK_XDG_DIR "${KDE_INSTALL_FULL_DATADIR}/tick-tock/xdg")
set(TICKTOCK_SUPPORTED_PLASMA_FILE "${KDE_INSTALL_FULL_DATADIR}/tick-tock/supported-plasma.conf")
set(TICKTOCK_PLASMASHELL_DROPIN "${KDE_INSTALL_FULL_DATADIR}/tick-tock/systemd/plasma-plasmashell.conf")

# Plasma's own session runs startplasma-wayland through this helper, which starts
# a D-Bus session only when the login manager has not; do the same when found.
find_program(PLASMA_DBUS_RUN_SESSION_IF_NEEDED plasma-dbus-run-session-if-needed
    PATHS "${KDE_INSTALL_FULL_LIBEXECDIR}" /usr/libexec /usr/lib/libexec /usr/lib
          "/usr/lib/${CMAKE_LIBRARY_ARCHITECTURE}/libexec"
    NO_DEFAULT_PATH)
if(PLASMA_DBUS_RUN_SESSION_IF_NEEDED)
    set(TICKTOCK_SESSION_EXEC "${PLASMA_DBUS_RUN_SESSION_IF_NEEDED} ${KDE_INSTALL_FULL_BINDIR}/tick-tock-session")
else()
    message(STATUS "plasma-dbus-run-session-if-needed not found; the session file runs tick-tock-session directly")
    set(TICKTOCK_SESSION_EXEC "${KDE_INSTALL_FULL_BINDIR}/tick-tock-session")
endif()

configure_file(tick-tock-session.in "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-session" @ONLY
    FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
configure_file(tick-tock.desktop.in "${CMAKE_CURRENT_BINARY_DIR}/tick-tock.desktop" @ONLY)

install(PROGRAMS "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-session" DESTINATION "${KDE_INSTALL_BINDIR}")
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/tick-tock.desktop" DESTINATION "${KDE_INSTALL_DATADIR}/wayland-sessions")
install(FILES supported-plasma.conf DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock")
install(FILES systemd/plasma-plasmashell.conf DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock/systemd")
install(DIRECTORY xdg/ DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock/xdg" PATTERN autostart EXCLUDE)
# Plasma 6 starts autostart entries through systemd's xdg-autostart generator,
# which reads only the system autostart folder (/etc/xdg/autostart) and the
# user's, not the session's XDG_CONFIG_DIRS. So the entries go there, each with
# Exec through tick-tock-autostart, which runs them only in the Tick-Tock
# session (TICKTOCK_SESSION=1, set by tick-tock-session).
install(DIRECTORY xdg/autostart/ DESTINATION "${KDE_INSTALL_AUTOSTARTDIR}")
install(PROGRAMS tick-tock-autostart DESTINATION "${KDE_INSTALL_BINDIR}")
