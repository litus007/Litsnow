set(LITSNOW_APPLICATION_ICON_SIZES 16 24 32 48 64 128 256 512 1024)
set(LITSNOW_APPLICATION_ICON_FILES)
foreach(size IN LISTS LITSNOW_APPLICATION_ICON_SIZES)
    if(APPLE)
        list(APPEND LITSNOW_APPLICATION_ICON_FILES "packaging/icons/litsnow-macos-${size}.png")
    else()
        list(APPEND LITSNOW_APPLICATION_ICON_FILES "packaging/icons/litsnow-${size}.png")
    endif()
endforeach()

function(litsnow_add_application_icons target)
    target_sources(${target} PRIVATE src/app/ApplicationIcon.h)
    target_include_directories(${target} PRIVATE src)
    qt_add_resources(${target} "${target}-application-icons"
        PREFIX "/icons" BASE "packaging/icons"
        FILES ${LITSNOW_APPLICATION_ICON_FILES})
endfunction()

litsnow_add_application_icons(litsnow-qt)

if(WIN32)
    enable_language(RC)
    configure_file(packaging/Litsnow.rc.in "${CMAKE_CURRENT_BINARY_DIR}/Litsnow.rc" @ONLY)
    set_source_files_properties("${CMAKE_CURRENT_BINARY_DIR}/Litsnow.rc" PROPERTIES
        OBJECT_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/packaging/icons/Litsnow.ico")
    target_sources(litsnow-qt PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/Litsnow.rc")
elseif(APPLE)
    set(LITSNOW_MACOS_BUNDLE_ICONS packaging/icons/Assets.car packaging/icons/Litsnow.icns)
    set_source_files_properties(${LITSNOW_MACOS_BUNDLE_ICONS} PROPERTIES
        MACOSX_PACKAGE_LOCATION Resources)
    target_sources(litsnow-qt PRIVATE ${LITSNOW_MACOS_BUNDLE_ICONS})
    set_target_properties(litsnow-qt PROPERTIES MACOSX_BUNDLE_ICON_FILE Litsnow.icns)
endif()
