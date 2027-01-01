# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later

# ---- one build covers the whole shell: link every component's core ------------
set(_includes "")
set(_calls "")
set(_libs "")
foreach(_pkg IN LISTS TICKTOCK_COMPONENTS)
    string(REGEX REPLACE "^TickTock" "" _short "${_pkg}")
    string(TOLOWER "${_short}" _ns)
    string(APPEND _includes "#include <ticktock_${_ns}.h>\n")
    string(APPEND _calls "    report(\"${TICKTOCK_REPO_${_pkg}}\", ticktock::${_ns}::version());\n")
    list(APPEND _libs TickTock::${_short}Core)
endforeach()
configure_file(integration_test.cpp.in "${CMAKE_CURRENT_BINARY_DIR}/integration_test.cpp" @ONLY)
add_executable(ticktock_integration_test "${CMAKE_CURRENT_BINARY_DIR}/integration_test.cpp")
target_link_libraries(ticktock_integration_test PRIVATE ${_libs})
list(LENGTH TICKTOCK_COMPONENTS _count)
target_compile_definitions(ticktock_integration_test PRIVATE EXPECTED_COMPONENTS=${_count})
add_test(NAME tick-tock-shell.integration.cores COMMAND ticktock_integration_test)

# ---- the CI and lint scripts -----------------------------------------------------
# Every tests/ci/test-*.sh: <test> <source dir>.
file(GLOB _ci_tests CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/ci/test-*.sh")
foreach(_test IN LISTS _ci_tests)
    get_filename_component(_name "${_test}" NAME_WE)
    string(REGEX REPLACE "^test-" "" _name "${_name}")
    add_test(NAME tick-tock-shell.ci.${_name} COMMAND sh "${_test}" "${CMAKE_SOURCE_DIR}")
endforeach()

# ---- every icon the components name is one Ember draws ----------------------------
find_package(Python3 COMPONENTS Interpreter)
if(Python3_FOUND)
    set(_sources "")
    foreach(_pkg IN LISTS TICKTOCK_COMPONENTS)
        string(TOLOWER "${_pkg}" _lower)
        list(APPEND _sources "${${_lower}_SOURCE_DIR}")
    endforeach()
    add_test(NAME tick-tock-shell.integration.icon-names
        COMMAND Python3::Interpreter "${CMAKE_CURRENT_SOURCE_DIR}/icons/check_icon_names.py" "${ticktockthemes_SOURCE_DIR}" ${_sources})
endif()

# ---- every renderer QML module loads -------------------------------------------
if(TICKTOCK_BUILD_RENDERER)
    find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Qml)
    set(_uris "")
    foreach(_pkg IN LISTS TICKTOCK_COMPONENTS)
        string(REGEX REPLACE "^TickTock" "" _short "${_pkg}")
        string(TOLOWER "${_short}" _ns)
        list(APPEND _uris "org.ticktock.${_ns}")
    endforeach()
    add_executable(ticktock_qml_modules_test qml_modules_test.cpp)
    target_link_libraries(ticktock_qml_modules_test PRIVATE Qt6::Qml)
    add_test(NAME tick-tock-shell.integration.qml-modules
        COMMAND ticktock_qml_modules_test "${CMAKE_BINARY_DIR}/bin" ${_uris})
    set_tests_properties(tick-tock-shell.integration.qml-modules PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

    # ---- animations move what is drawn, and build nothing again per frame --------
    # On Qt's null graphics backend: the real scene graph, no GPU and no clock.
    find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Quick)
    add_executable(ticktock_steady_motion_test steady_motion_test.cpp rebuildwatch.h)
    target_link_libraries(ticktock_steady_motion_test PRIVATE Qt6::Quick)
    add_test(NAME tick-tock-shell.integration.steady-motion
        COMMAND ticktock_steady_motion_test "${CMAKE_BINARY_DIR}/bin" "${CMAKE_CURRENT_SOURCE_DIR}/qml/SteadyMotion.qml")
    set_tests_properties(tick-tock-shell.integration.steady-motion PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=rhi;QSG_RHI_BACKEND=null")
endif()

# ---- the lock screen ---------------------------------------------------------------
# The staged shell package's, with stand-ins for kscreenlocker's greeter: Ember's,
# and Plasma's where Ember's does not load or is not the global theme.
if(TICKTOCK_BUILD_HOST)
    find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Quick Test)
    find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS DBus)
    find_package(KF6 ${KF_MIN_VERSION} REQUIRED COMPONENTS I18n)
    add_executable(ticktock_lock_screen_test lock_screen_test.cpp)
    set_source_files_properties(qml/FallbackLockScreen.qml PROPERTIES QT_RESOURCE_ALIAS LockScreen.qml)
    qt_add_resources(ticktock_lock_screen_test lock_screen_fallback PREFIX /fallbacktheme FILES qml/FallbackLockScreen.qml)
    target_link_libraries(ticktock_lock_screen_test PRIVATE Qt6::DBus Qt6::Quick Qt6::Test KF6::I18nQml)
    target_compile_definitions(ticktock_lock_screen_test PRIVATE
        QML_IMPORT_DIR="${CMAKE_BINARY_DIR}/bin"
        LOCK_SCREEN="${TICKTOCK_STAGE_DIR}/plasma/shells/${TICKTOCK_SHELL_PACKAGE}/contents/lockscreen")
    # On a session bus of its own, with a stand-in for The Timepiece; the system
    # bus is cut off in main(), so nothing here can reach a real logind.
    add_test(NAME tick-tock-shell.host.lock-screen COMMAND dbus-run-session -- $<TARGET_FILE:ticktock_lock_screen_test>)
    set_tests_properties(tick-tock-shell.host.lock-screen PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;XDG_DATA_DIRS=${TICKTOCK_STAGE_DIR}:/usr/local/share:/usr/share" TIMEOUT 450)
    # By a finger on a PC handheld (the input matrix's rows for it).
    add_test(NAME tick-tock-shell.host.lock-screen-handheld
        COMMAND dbus-run-session -- $<TARGET_FILE:ticktock_lock_screen_test> theLockPiesMode thePictureHeld thePie withoutTheInputModule)
    set_tests_properties(tick-tock-shell.host.lock-screen-handheld PROPERTIES
        ENVIRONMENT "TICKTOCK_HANDHELD=1;TICKTOCK_INPUT_DEVICE=auto;QT_QPA_PLATFORM=offscreen;XDG_DATA_DIRS=${TICKTOCK_STAGE_DIR}:/usr/local/share:/usr/share" TIMEOUT 200)
endif()

# ---- the session script ----------------------------------------------------------
if(TICKTOCK_BUILD_HOST)
    add_test(NAME tick-tock-shell.session.version-check
        COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/session/test-version-check.sh"
                "${CMAKE_BINARY_DIR}/session/tick-tock-session"
                "${CMAKE_SOURCE_DIR}/session/supported-plasma.conf")

    # Every tests/session/test-session-*.sh, on the shared harness session-lib.sh:
    # <test> <built tick-tock-session> <source dir>; exit 77 is a skip.
    file(GLOB _session_tests CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/session/test-session-*.sh")
    foreach(_test IN LISTS _session_tests)
        get_filename_component(_name "${_test}" NAME_WE)
        string(REGEX REPLACE "^test-session-" "" _name "${_name}")
        add_test(NAME tick-tock-shell.session.${_name}
            COMMAND sh "${_test}" "${CMAKE_BINARY_DIR}/session/tick-tock-session" "${CMAKE_SOURCE_DIR}")
        set_tests_properties(tick-tock-shell.session.${_name} PROPERTIES SKIP_RETURN_CODE 77)
    endforeach()

    # The installed Plasma of this machine, read for real. TICKTOCK_EXPECT_PLASMA
    # (in-range or out-of-range) makes it a pass/fail check; CI sets it.
    add_test(NAME tick-tock-shell.session.installed-plasma
        COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/session/test-installed-plasma.sh"
                "${CMAKE_BINARY_DIR}/session/tick-tock-session"
                "${CMAKE_SOURCE_DIR}/session/supported-plasma.conf")

    # The empty shell package loads in a headless nested KWin (kwin_wayland --virtual).
    find_program(KWIN_WAYLAND_EXECUTABLE kwin_wayland)
    if(KWIN_WAYLAND_EXECUTABLE)
        add_test(NAME tick-tock-shell.e2e.nested-shell-package
            COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/e2e/test-nested-shell-package.sh"
                    "${CMAKE_SOURCE_DIR}/scripts/nested-session.sh"
                    "${TICKTOCK_STAGE_DIR}"
                    "${TICKTOCK_SHELL_PACKAGE}")
        set_tests_properties(tick-tock-shell.e2e.nested-shell-package PROPERTIES
            LABELS e2e TIMEOUT 180)
        add_test(NAME tick-tock-shell.e2e.crash-recovery
            COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/e2e/test-nested-crash-recovery.sh"
                    "${CMAKE_SOURCE_DIR}/scripts/nested-session.sh"
                    "${TICKTOCK_STAGE_DIR}"
                    "${TICKTOCK_SHELL_PACKAGE}"
                    "${CMAKE_SOURCE_DIR}/session/systemd/plasma-plasmashell.conf")
        set_tests_properties(tick-tock-shell.e2e.crash-recovery PROPERTIES
            LABELS e2e TIMEOUT 240 SKIP_RETURN_CODE 77)
        add_test(NAME tick-tock-shell.e2e.lock-screen
            COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/e2e/test-nested-lock-screen.sh"
                    "${CMAKE_SOURCE_DIR}/scripts/nested-session.sh"
                    "${TICKTOCK_STAGE_DIR}"
                    "${CMAKE_BINARY_DIR}/bin"
                    "${TICKTOCK_SHELL_PACKAGE}")
        set_tests_properties(tick-tock-shell.e2e.lock-screen PROPERTIES
            LABELS e2e TIMEOUT 200 SKIP_RETURN_CODE 77)
        # GTK menu bars stay in their windows (the maintainer's decision of
        # 2026-12-17): real kded appmenu, kde-gtk-config and appmenu-gtk-module.
        add_test(NAME tick-tock-shell.e2e.gtk-menubar
            COMMAND sh "${CMAKE_CURRENT_SOURCE_DIR}/e2e/test-nested-gtk-menubar.sh"
                    "${CMAKE_SOURCE_DIR}/session/tick-tock-gtk-menubar"
                    "${CMAKE_CURRENT_SOURCE_DIR}/e2e/gtk-menubar-app.py")
        set_tests_properties(tick-tock-shell.e2e.gtk-menubar PROPERTIES
            LABELS e2e TIMEOUT 240 SKIP_RETURN_CODE 77)
    else()
        message(STATUS "kwin_wayland not found: the nested-session test is skipped")
    endif()
endif()
