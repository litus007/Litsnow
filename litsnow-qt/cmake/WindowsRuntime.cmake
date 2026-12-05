if(WIN32)
    target_link_libraries(litsnow-qt PRIVATE user32 dxgi d3d11 dwmapi)
    add_custom_command(TARGET litsnow-qt POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "$<TARGET_FILE:${LITSNOW_SDL3_RUNTIME_TARGET}>"
                "$<TARGET_FILE_DIR:litsnow-qt>"
        COMMENT "Copying SDL3 next to the Litsnow executable")
    get_filename_component(LITSNOW_QT_TARGET_BIN "${Qt6_DIR}/../../../bin" ABSOLUTE)
    set(LITSNOW_WINDEPLOYQT_ARGS
        --no-translations
        --compiler-runtime
        --qmldir "${CMAKE_CURRENT_SOURCE_DIR}/qml")
    # A narrow test build may never link Litsnow, so its POST_BUILD deployment
    # cannot be the owner of the shared compiler runtime.
    if(MINGW)
        get_filename_component(LITSNOW_COMPILER_BIN "${CMAKE_CXX_COMPILER}" DIRECTORY)
        set(LITSNOW_MINGW_RUNTIME_FILES)
        foreach(runtime_name libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll)
            find_file(LITSNOW_RUNTIME_${runtime_name} NAMES "${runtime_name}"
                PATHS "${LITSNOW_COMPILER_BIN}" "${LITSNOW_QT_TARGET_BIN}"
                NO_DEFAULT_PATH REQUIRED)
            list(APPEND LITSNOW_MINGW_RUNTIME_FILES "${LITSNOW_RUNTIME_${runtime_name}}")
        endforeach()
        add_custom_target(litsnow-compiler-runtime ALL
            COMMAND "${CMAKE_COMMAND}" -E make_directory "$<TARGET_FILE_DIR:litsnow-qt>"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                ${LITSNOW_MINGW_RUNTIME_FILES} "$<TARGET_FILE_DIR:litsnow-qt>"
            COMMENT "Deploying the MinGW runtime DLLs"
            COMMAND_EXPAND_LISTS)
        add_dependencies(litsnow-qt litsnow-compiler-runtime)
    endif()
    if(QT_HOST_PATH)
        find_program(WINDEPLOYQT_EXECUTABLE NAMES windeployqt
            HINTS "${QT_HOST_PATH}/bin"
            NO_DEFAULT_PATH
            REQUIRED)
        find_file(LITSNOW_TARGET_QTPATHS_EXECUTABLE
            NAMES qtpaths6.bat qtpaths.bat
            HINTS "${LITSNOW_QT_TARGET_BIN}"
            NO_DEFAULT_PATH
            REQUIRED)
        list(PREPEND LITSNOW_WINDEPLOYQT_ARGS
            --qtpaths "${LITSNOW_TARGET_QTPATHS_EXECUTABLE}")
        set(LITSNOW_QT_DEPLOY_TOOL_ARGS
            DEPLOY_TOOL_OPTIONS
            --qtpaths "${LITSNOW_TARGET_QTPATHS_EXECUTABLE}")
    else()
        find_program(WINDEPLOYQT_EXECUTABLE NAMES windeployqt
            HINTS "${LITSNOW_QT_TARGET_BIN}"
            NO_DEFAULT_PATH
            REQUIRED)
    endif()
    add_custom_command(TARGET litsnow-qt POST_BUILD
        COMMAND "${WINDEPLOYQT_EXECUTABLE}" ${LITSNOW_WINDEPLOYQT_ARGS}
                "$<TARGET_FILE:litsnow-qt>"
        COMMAND "${CMAKE_COMMAND}" -E rm -f
                "$<TARGET_FILE_DIR:litsnow-qt>/tls/qopensslbackend.dll"
                "$<TARGET_FILE_DIR:litsnow-qt>/plugins/tls/qopensslbackend.dll"
        COMMENT "Deploying Qt runtime plugins and preferring Windows Schannel TLS"
        COMMAND_EXPAND_LISTS)
    # windeployqt intentionally deploys only the production `windows` QPA
    # plugin. CTest runs the GUI/QML smoke suite with `QT_QPA_PLATFORM=offscreen`,
    # so keep that test-only plugin beside the deployed application as well.
    if(TARGET Qt6::QOffscreenIntegrationPlugin)
        add_custom_command(TARGET litsnow-qt POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E make_directory
                    "$<TARGET_FILE_DIR:litsnow-qt>/platforms"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                    "$<TARGET_FILE:Qt6::QOffscreenIntegrationPlugin>"
                    "$<TARGET_FILE_DIR:litsnow-qt>/platforms"
            COMMENT "Deploying the Qt offscreen platform plugin for CTest")
    endif()
endif()
