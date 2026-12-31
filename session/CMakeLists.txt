# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later

set(TICKTOCK_XDG_DIR "${KDE_INSTALL_FULL_DATADIR}/tick-tock/xdg")
set(TICKTOCK_SUPPORTED_PLASMA_FILE "${KDE_INSTALL_FULL_DATADIR}/tick-tock/supported-plasma.conf")
set(TICKTOCK_PLASMASHELL_DROPIN "${KDE_INSTALL_FULL_DATADIR}/tick-tock/systemd/plasma-plasmashell.conf")
set(TICKTOCK_GMENU_DROPIN "${KDE_INSTALL_FULL_DATADIR}/tick-tock/systemd/plasma-gmenudbusmenuproxy.conf")
set(TICKTOCK_KWIN_DROPIN "${KDE_INSTALL_FULL_DATADIR}/tick-tock/systemd/plasma-kwin_wayland.conf")
# tick-tock-input's keyboard watcher (its docs/onscreen-keyboard.md): in the
# library executables folder, /usr/libexec on Fedora and
# /usr/lib/<triplet>/libexec with KDE's defaults on Debian and Ubuntu.
set(TICKTOCK_KEYBOARD_WATCHER "${KDE_INSTALL_FULL_LIBEXECDIR}/tick-tock/keyboard-watcher")
set(TICKTOCK_GTK_MENUBAR "${KDE_INSTALL_FULL_BINDIR}/tick-tock-gtk-menubar")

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

# What the build was compiled against, for the session's start-up check
# (audit SH-02, SH-03): Qt (the platform theme bridge uses Qt's private API,
# so it must run on the exact Qt it was built with) and KWin (the title bar
# hook's plugin interface carries KWin's full version). qtcore is the shared
# library's soname link, whose target names the Qt that is installed now.
find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Core)
set(TICKTOCK_BUILT_QT "${Qt6Core_VERSION}")
get_target_property(_qtcore Qt6::Core LOCATION)
get_filename_component(_qtcore_dir "${_qtcore}" DIRECTORY)
set(TICKTOCK_BUILT_QTCORE "${_qtcore_dir}/libQt6Core.so.${Qt6Core_VERSION_MAJOR}")
set(TICKTOCK_BUILT_KWIN "")
if(TICKTOCK_BUILD_KWIN_HOOK)
    # KWin's plugin.h builds the plugin interface id from this string.
    find_file(TICKTOCK_KWIN_CONFIG_H config-kwin.h PATH_SUFFIXES kwin)
    if(TICKTOCK_KWIN_CONFIG_H)
        file(STRINGS "${TICKTOCK_KWIN_CONFIG_H}" _kwin_line REGEX "KWIN_PLUGIN_VERSION_STRING")
        string(REGEX MATCH "[0-9]+(\\.[0-9]+)+" TICKTOCK_BUILT_KWIN "${_kwin_line}")
    endif()
endif()
message(STATUS "Tick-Tock is built against Qt ${TICKTOCK_BUILT_QT} (${TICKTOCK_BUILT_QTCORE}) and KWin ${TICKTOCK_BUILT_KWIN}")
set(TICKTOCK_BUILT_WITH_FILE "${KDE_INSTALL_FULL_DATADIR}/tick-tock/built-with")
configure_file(built-with.in "${CMAKE_CURRENT_BINARY_DIR}/built-with" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/built-with" DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock")

configure_file(tick-tock-session.in "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-session" @ONLY
    FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
configure_file(tick-tock.desktop.in "${CMAKE_CURRENT_BINARY_DIR}/tick-tock.desktop" @ONLY)

install(PROGRAMS "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-session" DESTINATION "${KDE_INSTALL_BINDIR}")
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/tick-tock.desktop" DESTINATION "${KDE_INSTALL_DATADIR}/wayland-sessions")
install(FILES supported-plasma.conf DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock")
install(FILES systemd/plasma-plasmashell.conf systemd/plasma-gmenudbusmenuproxy.conf systemd/plasma-kwin_wayland.conf DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock/systemd")
# Every autostart component is started again after it ends abnormally: a
# drop-in for each unit systemd's xdg-autostart generator makes from an entry
# in xdg/autostart (systemd/autostart-restart.conf). The unit is
# app-<entry's file name without .desktop>@autostart.service.
set(TICKTOCK_RESTARTED_AUTOSTART org.ticktock.Notifications org.ticktock.Home org.ticktock.Timepiece org.ticktock.Windows org.ticktock.ContextPies org.ticktock.KeyboardWatcher)
foreach(_entry IN LISTS TICKTOCK_RESTARTED_AUTOSTART)
    install(FILES systemd/autostart-restart.conf
        DESTINATION "${KDE_INSTALL_SYSTEMDUSERUNITDIR}/app-${_entry}@autostart.service.d"
        RENAME 50-tick-tock-restart.conf)
endforeach()
# GTK menu bars in their windows (the maintainer's decision of 2026-12-17).
install(PROGRAMS tick-tock-gtk-menubar DESTINATION "${KDE_INSTALL_BINDIR}")
# Every Plasma login sources plasma-workspace/env/*.sh: in one that is not
# Tick-Tock's, it takes out what a crashed Tick-Tock session left in the user
# manager's environment.
configure_file(plasma-env/tick-tock-leftovers.sh.in "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-leftovers.sh" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/tick-tock-leftovers.sh" DESTINATION "${KDE_INSTALL_CONFDIR}/plasma-workspace/env")
install(DIRECTORY xdg/ DESTINATION "${KDE_INSTALL_DATADIR}/tick-tock/xdg" PATTERN autostart EXCLUDE)
# Plasma 6 starts autostart entries through systemd's xdg-autostart generator,
# which reads only the system autostart folder (/etc/xdg/autostart) and the
# user's, not the session's XDG_CONFIG_DIRS. So the entries go there, each with
# Exec through tick-tock-autostart, which runs them only in the Tick-Tock
# session (TICKTOCK_SESSION=1, set by tick-tock-session).
install(DIRECTORY xdg/autostart/ DESTINATION "${KDE_INSTALL_AUTOSTARTDIR}")
# Entries whose program is not on PATH, with its path written by the build.
configure_file(autostart/org.ticktock.KeyboardWatcher.desktop.in "${CMAKE_CURRENT_BINARY_DIR}/org.ticktock.KeyboardWatcher.desktop" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/org.ticktock.KeyboardWatcher.desktop" DESTINATION "${KDE_INSTALL_AUTOSTARTDIR}")
install(PROGRAMS tick-tock-autostart DESTINATION "${KDE_INSTALL_BINDIR}")
