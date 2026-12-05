if(NOT DEFINED LITSNOW_APPDIR OR NOT IS_ABSOLUTE "${LITSNOW_APPDIR}")
    message(FATAL_ERROR "LITSNOW_APPDIR must be an absolute path")
endif()
if(NOT CPACK_DEBIAN_PACKAGE_ARCHITECTURE MATCHES "^(amd64|arm64)$")
    message(FATAL_ERROR "Bundled DEBs require an amd64 or arm64 Linux build")
endif()

foreach(required IN ITEMS
    AppRun AppRun.wrapped apprun-hooks/linuxdeploy-plugin-qt-hook.sh
    usr/bin/litsnow-qt usr/bin/litsnow-core usr/bin/litsnow-update-helper
    usr/bin/litsnow-acceptance-verify usr/bin/litsnow-streamer
    usr/lib/liblitsnow_streamer_ffi.so usr/bin/qt.conf
    usr/lib/libQt6Core.so.6 usr/lib/libSDL3.so.0
    usr/lib/libva-fallback/libva.so.2 usr/lib/libva-fallback/libva-drm.so.2
    usr/plugins/imageformats/libqsvg.so
    usr/plugins/platforms/libqxcb.so usr/plugins/platforms/libqoffscreen.so
    usr/plugins/platforms/libqwayland-egl.so usr/plugins/platforms/libqwayland-generic.so
    usr/plugins/wayland-shell-integration/libxdg-shell.so
    usr/qml/QtQuick/qmldir usr/qml/QtQuick/Controls/qmldir)
    if(NOT EXISTS "${LITSNOW_APPDIR}/${required}")
        message(FATAL_ERROR "The deployed Linux runtime is missing ${required}")
    endif()
endforeach()

set(integration "${LITSNOW_APPDIR}/../deb-integration")
file(REMOVE_RECURSE "${integration}")
file(MAKE_DIRECTORY "${integration}/usr/bin")
file(WRITE "${integration}/usr/bin/litsnow-qt"
    "#!/bin/sh\nexec /opt/litsnow/AppRun \"$@\"\n")
file(CHMOD "${integration}/usr/bin/litsnow-qt"
    PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
foreach(directory IN ITEMS applications metainfo icons)
    file(COPY "${LITSNOW_APPDIR}/usr/share/${directory}" DESTINATION "${integration}/usr/share")
endforeach()
file(COPY "${LITSNOW_APPDIR}/usr/share/doc/litsnow" DESTINATION "${integration}/usr/share/doc")

set(CPACK_GENERATOR DEB)
set(CPACK_INSTALL_CMAKE_PROJECTS "")
set(CPACK_INSTALLED_DIRECTORIES "${LITSNOW_APPDIR};/opt/litsnow;${integration};/")
set(CPACK_PACKAGING_INSTALL_PREFIX "/")
set(CPACK_SET_DESTDIR OFF)
set(CPACK_STRIP_FILES OFF)
set(CPACK_DEBIAN_PACKAGE_DEPENDS "ca-certificates, libssl3t64, libvulkan1, libasound2t64, libudev1, pkexec")
set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS TRUE)
set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS_PRIVATE_DIRS
    "${LITSNOW_APPDIR}/usr/lib;${LITSNOW_APPDIR}/usr/bin")
find_program(LITSNOW_DPKG_SHLIBDEPS dpkg-shlibdeps REQUIRED)
