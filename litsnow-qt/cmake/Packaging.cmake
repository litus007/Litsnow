if(UNIX AND NOT APPLE)
    file(RELATIVE_PATH LITSNOW_INSTALL_LIBRARY_RELATIVE_PATH
        "${CMAKE_INSTALL_FULL_BINDIR}" "${CMAKE_INSTALL_FULL_LIBDIR}")
    set_property(TARGET litsnow-qt APPEND PROPERTY INSTALL_RPATH
        "$ORIGIN/${LITSNOW_INSTALL_LIBRARY_RELATIVE_PATH}")
    if((IS_ABSOLUTE "${CMAKE_INSTALL_BINDIR}" AND NOT IS_ABSOLUTE "${CMAKE_INSTALL_LIBDIR}")
        OR (IS_ABSOLUTE "${CMAKE_INSTALL_LIBDIR}" AND NOT IS_ABSOLUTE "${CMAKE_INSTALL_BINDIR}"))
        get_filename_component(LITSNOW_CONFIGURED_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}" ABSOLUTE)
        install(CODE "
            get_filename_component(LITSNOW_ACTUAL_INSTALL_PREFIX \"\${CMAKE_INSTALL_PREFIX}\" ABSOLUTE)
            if(NOT LITSNOW_ACTUAL_INSTALL_PREFIX STREQUAL \"${LITSNOW_CONFIGURED_INSTALL_PREFIX}\")
                message(FATAL_ERROR \"Changing the install prefix with mixed absolute and relative CMAKE_INSTALL_BINDIR/CMAKE_INSTALL_LIBDIR would break the streamer RPATH. Configure with the intended prefix or use relative install directories.\")
            endif()
        ")
    endif()
endif()

install(TARGETS litsnow-qt
    BUNDLE DESTINATION .
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
)

if(WIN32)
    install(IMPORTED_RUNTIME_ARTIFACTS ${LITSNOW_SDL3_RUNTIME_TARGET}
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    )
elseif(APPLE)
    install(IMPORTED_RUNTIME_ARTIFACTS ${LITSNOW_SDL3_RUNTIME_TARGET}
        LIBRARY DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/Frameworks"
        FRAMEWORK DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/Frameworks"
    )
endif()

if(WIN32)
    include(packaging/WindowsReleaseBinaries.cmake)
elseif(NOT APPLE)
    install(PROGRAMS
        "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-core${LITSNOW_CORE_SUFFIX}"
        "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-acceptance-verify${LITSNOW_CORE_SUFFIX}"
        "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-update-helper${LITSNOW_CORE_SUFFIX}"
        DESTINATION "${CMAKE_INSTALL_BINDIR}"
    )
    install(FILES "${LITSNOW_STREAMER_FFI_RUNTIME}"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}")
    install(PROGRAMS "${LITSNOW_STREAMER_BIN_ARTIFACT}"
        DESTINATION "${CMAKE_INSTALL_BINDIR}")
else()
    install(PROGRAMS
        "${LITSNOW_CORE_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-core${LITSNOW_CORE_SUFFIX}"
        "${LITSNOW_CORE_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-acceptance-verify${LITSNOW_CORE_SUFFIX}"
        "${LITSNOW_CORE_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-update-helper${LITSNOW_CORE_SUFFIX}"
        DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS")
    install(FILES "${LITSNOW_STREAMER_FFI_RUNTIME}"
        DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS")
    install(PROGRAMS "${LITSNOW_STREAMER_BIN_ARTIFACT}"
        DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS")
    install(PROGRAMS "${LITSNOW_AWDL_HELPER_ARTIFACT}"
        DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/Helpers")
    install(FILES packaging/litsnow-awdl.plist
        DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/Resources")
endif()

if(APPLE)
    set(LITSNOW_LICENSE_DESTINATION "${LITSNOW_EXECUTABLE_NAME}.app/Contents/Resources/licenses")
else()
    set(LITSNOW_LICENSE_DESTINATION "${CMAKE_INSTALL_DATADIR}/doc/litsnow")
endif()
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/../LICENSE"
    DESTINATION "${LITSNOW_LICENSE_DESTINATION}"
)
install(FILES "${LITSNOW_GENERATED_NOTICES}"
    DESTINATION "${LITSNOW_LICENSE_DESTINATION}"
    RENAME THIRD_PARTY_NOTICES
)
install(DIRECTORY packaging/licenses/
    DESTINATION "${LITSNOW_LICENSE_DESTINATION}"
)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/res/fonts/NotoSansKR-OFL.txt"
    DESTINATION "${LITSNOW_LICENSE_DESTINATION}"
)

if(UNIX AND NOT APPLE)
    install(FILES packaging/io.github.litus007.Litsnow.desktop
        DESTINATION "${CMAKE_INSTALL_DATADIR}/applications")
    install(FILES packaging/io.github.litus007.Litsnow.metainfo.xml
        DESTINATION "${CMAKE_INSTALL_DATADIR}/metainfo")
    install(FILES packaging/io.github.litus007.Litsnow.svg
        DESTINATION "${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps")
    foreach(size IN LISTS LITSNOW_APPLICATION_ICON_SIZES)
        install(FILES "packaging/icons/litsnow-${size}.png"
            DESTINATION "${CMAKE_INSTALL_DATADIR}/icons/hicolor/${size}x${size}/apps"
            RENAME io.github.litus007.Litsnow.png)
    endforeach()
endif()

if(APPLE)
    option(LITSNOW_MACOS_ADHOC_SIGN "Ad-hoc seal deployed macOS bundles without a signing identity" OFF)
    set(LITSNOW_QT_DEPLOY_TOOL_ARGS DEPLOY_TOOL_OPTIONS
        "-executable=${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS/litsnow-core"
        "-executable=${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS/litsnow-acceptance-verify"
        "-executable=${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS/litsnow-update-helper"
        "-executable=${LITSNOW_EXECUTABLE_NAME}.app/Contents/MacOS/litsnow-streamer"
        "-executable=${LITSNOW_EXECUTABLE_NAME}.app/Contents/Helpers/litsnow-awdl-helper")
    if(LITSNOW_MACOS_ADHOC_SIGN)
        list(APPEND LITSNOW_QT_DEPLOY_TOOL_ARGS "-codesign=-")
    endif()
endif()

if(WIN32 OR APPLE)
    qt_generate_deploy_qml_app_script(
        TARGET litsnow-qt
        OUTPUT_SCRIPT litsnow_deploy_script
        NO_UNSUPPORTED_PLATFORM_ERROR
        ${LITSNOW_QT_DEPLOY_TOOL_ARGS}
    )
    install(SCRIPT "${litsnow_deploy_script}")
    if(APPLE AND LITSNOW_MACOS_ADHOC_SIGN)
        get_target_property(LITSNOW_MACOS_BUNDLE_IDENTIFIER litsnow-qt MACOSX_BUNDLE_GUI_IDENTIFIER)
        if(NOT LITSNOW_MACOS_BUNDLE_IDENTIFIER)
            message(FATAL_ERROR "Ad-hoc bundle signing requires a stable macOS bundle identifier")
        endif()
        configure_file("${CMAKE_CURRENT_LIST_DIR}/../packaging/macos-adhoc-seal.cmake.in"
            "${CMAKE_CURRENT_BINARY_DIR}/macos-adhoc-seal.cmake" @ONLY)
        install(SCRIPT "${CMAKE_CURRENT_BINARY_DIR}/macos-adhoc-seal.cmake")
    endif()
endif()

set(CPACK_PACKAGE_NAME "Litsnow")
set(CPACK_PACKAGE_VENDOR "litus007")
set(CPACK_PACKAGE_CONTACT "litus007 <litus007@users.noreply.github.com>")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Controller-first GeForce NOW client")
set(CPACK_PACKAGE_HOMEPAGE_URL "https://github.com/litus007/Litsnow")
set(CPACK_PACKAGE_VERSION "${LITSNOW_BUILD_VERSION}")
string(REPLACE "." ";" LITSNOW_BUILD_VERSION_PARTS "${LITSNOW_NUMERIC_VERSION}")
list(GET LITSNOW_BUILD_VERSION_PARTS 0 CPACK_PACKAGE_VERSION_MAJOR)
list(GET LITSNOW_BUILD_VERSION_PARTS 1 CPACK_PACKAGE_VERSION_MINOR)
list(GET LITSNOW_BUILD_VERSION_PARTS 2 CPACK_PACKAGE_VERSION_PATCH)
set(CPACK_PACKAGE_FILE_NAME "${LITSNOW_PACKAGE_FILE_NAME}")
set(CPACK_STRIP_FILES TRUE)
if(WIN32)
    set(CPACK_GENERATOR "ZIP")
    set(CPACK_STRIP_FILES FALSE)
elseif(APPLE)
    set(CPACK_GENERATOR "DragNDrop;ZIP")
    include("${CMAKE_CURRENT_LIST_DIR}/../packaging/macos-dmg.cmake")
else()
    # Linux packages intentionally use the distribution Qt runtime. AppImage
    # assembly uses linuxdeploy in release CI so plugin selection is explicit.
    set(CPACK_GENERATOR "DEB")
    set(CPACK_DEBIAN_PACKAGE_SECTION "games")
    set(CPACK_DEBIAN_FILE_NAME "${LITSNOW_PACKAGE_FILE_NAME}.deb")
    set(CPACK_DEBIAN_PACKAGE_VERSION "${LITSNOW_DEBIAN_VERSION}")
    set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS TRUE)
    get_target_property(LITSNOW_SDL3_RUNTIME_LOCATION
        ${LITSNOW_SDL3_RUNTIME_TARGET} IMPORTED_LOCATION_RELEASE)
    if(NOT LITSNOW_SDL3_RUNTIME_LOCATION)
        get_target_property(LITSNOW_SDL3_RUNTIME_LOCATION
            ${LITSNOW_SDL3_RUNTIME_TARGET} IMPORTED_LOCATION)
    endif()
    if(LITSNOW_SDL3_RUNTIME_LOCATION)
        get_filename_component(LITSNOW_SDL3_RUNTIME_DIRECTORY
            "${LITSNOW_SDL3_RUNTIME_LOCATION}" DIRECTORY)
        set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS_PRIVATE_DIRS
            "${LITSNOW_SDL3_RUNTIME_DIRECTORY}")
    endif()
    set(CPACK_DEBIAN_PACKAGE_DEPENDS
        "libqt6core6 (>= 6.8) | libqt6core6t64 (>= 6.8), libqt6gui6 (>= 6.8), libqt6network6 (>= 6.8), libqt6qml6 (>= 6.8), libqt6quick6 (>= 6.8), libqt6quickcontrols2-6 (>= 6.8), libqt6multimedia6 (>= 6.8), qt6-svg-plugins (>= 6.8), qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-dialogs, qml6-module-qtquick-effects, qml6-module-qtmultimedia, libsdl3-0 | libsdl3-0.0, libva2, libva-drm2, pkexec")
    set(CPACK_DEBIAN_PACKAGE_ARCHITECTURE "${LITSNOW_DEBIAN_ARCH}")
endif()
include(CPack)
