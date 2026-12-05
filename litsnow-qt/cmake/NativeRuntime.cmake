set(LITSNOW_CORE_TARGET_DIR "${CMAKE_BINARY_DIR}/rust-target")
set(LITSNOW_CORE_PROFILE "$<IF:$<CONFIG:Release>,release,debug>")
set(LITSNOW_CORE_SUFFIX "$<IF:$<PLATFORM_ID:Windows>,.exe,>")
if(APPLE)
    if(LITSNOW_PACKAGE_ARCH STREQUAL "arm64")
        set(LITSNOW_MACOS_RUST_TARGET "aarch64-apple-darwin")
    else()
        set(LITSNOW_MACOS_RUST_TARGET "x86_64-apple-darwin")
    endif()
    if(LITSNOW_RUST_TARGET AND NOT LITSNOW_RUST_TARGET STREQUAL LITSNOW_MACOS_RUST_TARGET)
        message(FATAL_ERROR "LITSNOW_RUST_TARGET must match the macOS Qt architecture: ${LITSNOW_MACOS_RUST_TARGET}")
    endif()
    set(LITSNOW_RUST_TARGET "${LITSNOW_MACOS_RUST_TARGET}")
endif()
set(LITSNOW_RUST_TARGET_ARGS)
set(LITSNOW_CORE_ARTIFACT_ROOT "${LITSNOW_CORE_TARGET_DIR}")
if(LITSNOW_RUST_TARGET)
    list(APPEND LITSNOW_RUST_TARGET_ARGS --target "${LITSNOW_RUST_TARGET}")
    set(LITSNOW_CORE_ARTIFACT_ROOT
        "${LITSNOW_CORE_TARGET_DIR}/${LITSNOW_RUST_TARGET}")
endif()
add_custom_target(litsnow-core ALL
    COMMAND "${CMAKE_COMMAND}" -E env
            "LITSNOW_UPDATE_ED25519_PUBLIC_KEY=${LITSNOW_UPDATE_ED25519_PUBLIC_KEY}"
            "LITSNOW_BUILD_VERSION=${LITSNOW_BUILD_VERSION}"
            "${CARGO_EXECUTABLE}" build
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core/Cargo.toml"
            --target-dir "${LITSNOW_CORE_TARGET_DIR}"
            --bin litsnow-core
            --bin litsnow-acceptance-verify
            ${LITSNOW_RUST_TARGET_ARGS}
            $<$<CONFIG:Release>:--release>
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_CORE_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-core${LITSNOW_CORE_SUFFIX}"
            "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-core${LITSNOW_CORE_SUFFIX}"
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_CORE_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-acceptance-verify${LITSNOW_CORE_SUFFIX}"
            "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-acceptance-verify${LITSNOW_CORE_SUFFIX}"
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core"
    COMMENT "Building and bundling the Litsnow Rust application core"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
add_dependencies(litsnow-qt litsnow-core)

find_program(LITSNOW_LICENSE_RUSTC_EXECUTABLE rustc REQUIRED)
execute_process(COMMAND "${LITSNOW_LICENSE_RUSTC_EXECUTABLE}" -vV
    OUTPUT_VARIABLE LITSNOW_LICENSE_RUSTC_VERSION
    RESULT_VARIABLE LITSNOW_LICENSE_RUSTC_RESULT)
if(NOT LITSNOW_LICENSE_RUSTC_RESULT EQUAL 0)
    message(FATAL_ERROR "Could not determine the license generator Rust host target")
endif()
string(REGEX MATCH "host: ([^\r\n]+)" LITSNOW_LICENSE_RUST_HOST_MATCH "${LITSNOW_LICENSE_RUSTC_VERSION}")
set(LITSNOW_LICENSE_RUST_HOST "${CMAKE_MATCH_1}")
if(NOT LITSNOW_LICENSE_RUST_HOST)
    message(FATAL_ERROR "Could not parse the license generator Rust host target")
endif()
set(LITSNOW_LICENSE_HOST_SUFFIX "")
if(CMAKE_HOST_WIN32)
    set(LITSNOW_LICENSE_HOST_SUFFIX ".exe")
endif()
set(LITSNOW_GENERATED_NOTICES "${CMAKE_BINARY_DIR}/THIRD_PARTY_NOTICES.generated")
add_custom_target(litsnow-license-notices ALL
    COMMAND "${CARGO_EXECUTABLE}" build
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core/Cargo.toml"
            --target-dir "${LITSNOW_CORE_TARGET_DIR}"
            --target "${LITSNOW_LICENSE_RUST_HOST}"
            --bin litsnow-license-report
            $<$<CONFIG:Release>:--release>
    COMMAND
        "${LITSNOW_CORE_TARGET_DIR}/${LITSNOW_LICENSE_RUST_HOST}/${LITSNOW_CORE_PROFILE}/litsnow-license-report${LITSNOW_LICENSE_HOST_SUFFIX}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../THIRD_PARTY_NOTICES"
        "${LITSNOW_GENERATED_NOTICES}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core/Cargo.toml"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
    DEPENDS litsnow-core
    BYPRODUCTS "${LITSNOW_GENERATED_NOTICES}"
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/.."
    COMMENT "Generating exact Rust dependency license notices"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
add_dependencies(litsnow-qt litsnow-license-notices)

option(NO_SOFT_RENDERING "Forbid software video decoding and graphics composition on Linux" OFF)
if(NO_SOFT_RENDERING)
    if(NOT CMAKE_SYSTEM_NAME STREQUAL "Linux")
        message(FATAL_ERROR "NO_SOFT_RENDERING is supported only on Linux")
    endif()
    add_compile_definitions(NO_SOFT_RENDERING)
endif()
set(LITSNOW_STREAMER_TARGET_DIR "${CMAKE_BINARY_DIR}/streamer-rust-target" CACHE PATH
    "Streamer Cargo artifacts; use a shorter path if Windows MSBuild exceeds MAX_PATH")
if(NO_SOFT_RENDERING)
    set(LITSNOW_STREAMER_TARGET_DIR "${LITSNOW_STREAMER_TARGET_DIR}/hardware-only")
endif()
set(LITSNOW_STREAMER_ARTIFACT_ROOT "${LITSNOW_STREAMER_TARGET_DIR}")
if(LITSNOW_RUST_TARGET)
    set(LITSNOW_STREAMER_ARTIFACT_ROOT
        "${LITSNOW_STREAMER_TARGET_DIR}/${LITSNOW_RUST_TARGET}")
endif()
if(APPLE)
    set(LITSNOW_AWDL_HELPER_ARTIFACT
        "${LITSNOW_STREAMER_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-awdl-helper")
    add_custom_target(litsnow-awdl-helper-build ALL
        COMMAND "${CMAKE_COMMAND}" -E env --unset=MAKEFLAGS --unset=MFLAGS
                "${CARGO_EXECUTABLE}" build
                --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
                --target-dir "${LITSNOW_STREAMER_TARGET_DIR}"
                --package litsnow-awdl-helper
                --bin litsnow-awdl-helper
                ${LITSNOW_RUST_TARGET_ARGS}
                $<$<CONFIG:Release>:--release>
        COMMAND "${CMAKE_COMMAND}" -E make_directory
                "$<TARGET_FILE_DIR:litsnow-qt>/../Helpers"
                "$<TARGET_FILE_DIR:litsnow-qt>/../Resources"
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "${LITSNOW_AWDL_HELPER_ARTIFACT}"
                "$<TARGET_FILE_DIR:litsnow-qt>/../Helpers/litsnow-awdl-helper"
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "${CMAKE_CURRENT_SOURCE_DIR}/packaging/litsnow-awdl.plist"
                "$<TARGET_FILE_DIR:litsnow-qt>/../Resources/litsnow-awdl.plist"
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer"
        COMMENT "Building and bundling the macOS AWDL helper"
        COMMAND_EXPAND_LISTS
        VERBATIM
    )
    add_dependencies(litsnow-qt litsnow-awdl-helper-build)
endif()
# The embedded streamer decodes and publishes GPU frames in process. A debug
# Rust build is too slow for real-time playback, so link its release library
# into every Qt configuration.
set(LITSNOW_STREAMER_PROFILE "release")
set(LITSNOW_STREAMER_CARGO_FEATURE_ARGS)
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    # Distributable Linux builds carry FFmpeg's H.264/HEVC/AV1 software
    # fallback and native H.264 VAAPI with host-provided GPU drivers. Every Qt
    # configuration now shares one cargo profile directory, so this feature has
    # to stay unconditional: gating it on Release would make each Debug/Release
    # switch rebuild the vendored FFmpeg instead of paying for it once.
    list(APPEND LITSNOW_STREAMER_CARGO_FEATURE_ARGS
        --features linux-ffmpeg-bundled,linux-vaapi)
    if(NO_SOFT_RENDERING)
        list(APPEND LITSNOW_STREAMER_CARGO_FEATURE_ARGS --features hardware-only)
    endif()
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(LITSNOW_VAAPI REQUIRED libva libva-drm libdrm)
    if(LITSNOW_RUST_TARGET MATCHES "^aarch64-.*-linux-"
        OR (NOT LITSNOW_RUST_TARGET AND CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$"))
        pkg_check_modules(LITSNOW_V4L2_REQUEST REQUIRED libdrm libudev)
    endif()
endif()
set(LITSNOW_STREAMER_FEATURE_STAMP "${CMAKE_BINARY_DIR}/streamer-build-features.txt")
file(GENERATE OUTPUT "${LITSNOW_STREAMER_FEATURE_STAMP}"
    CONTENT "${LITSNOW_STREAMER_CARGO_FEATURE_ARGS}\n")
set(LITSNOW_RUST_EFFECTIVE_TARGET "${LITSNOW_RUST_TARGET}")
if(WIN32 AND NOT LITSNOW_RUST_EFFECTIVE_TARGET)
    find_program(LITSNOW_RUSTC_EXECUTABLE rustc REQUIRED)
    execute_process(COMMAND "${LITSNOW_RUSTC_EXECUTABLE}" -vV
        OUTPUT_VARIABLE LITSNOW_RUSTC_VERSION
        RESULT_VARIABLE LITSNOW_RUSTC_RESULT)
    if(NOT LITSNOW_RUSTC_RESULT EQUAL 0)
        message(FATAL_ERROR "Could not determine the Rust host target")
    endif()
    string(REGEX MATCH "host: ([^\r\n]+)" LITSNOW_RUST_HOST_MATCH "${LITSNOW_RUSTC_VERSION}")
    set(LITSNOW_RUST_EFFECTIVE_TARGET "${CMAKE_MATCH_1}")
endif()

set(LITSNOW_UPDATE_HELPER_TARGET_DIR "${LITSNOW_CORE_TARGET_DIR}")
set(LITSNOW_UPDATE_HELPER_ARTIFACT_ROOT "${LITSNOW_CORE_ARTIFACT_ROOT}")
set(LITSNOW_UPDATE_HELPER_TARGET_ARGS ${LITSNOW_RUST_TARGET_ARGS})
set(LITSNOW_UPDATE_HELPER_ENV)
if(WIN32)
    set(LITSNOW_UPDATE_HELPER_TARGET_DIR "${CMAKE_BINARY_DIR}/update-helper-rust-target")
    set(LITSNOW_UPDATE_HELPER_ARTIFACT_ROOT
        "${LITSNOW_UPDATE_HELPER_TARGET_DIR}/${LITSNOW_RUST_EFFECTIVE_TARGET}")
    set(LITSNOW_UPDATE_HELPER_TARGET_ARGS --target "${LITSNOW_RUST_EFFECTIVE_TARGET}")
    set(LITSNOW_UPDATE_HELPER_ENV --unset=CARGO_ENCODED_RUSTFLAGS
        "RUSTFLAGS=-C target-feature=+crt-static")
endif()
add_custom_target(litsnow-update-helper-build ALL
    COMMAND "${CMAKE_COMMAND}" -E env ${LITSNOW_UPDATE_HELPER_ENV}
            "LITSNOW_UPDATE_ED25519_PUBLIC_KEY=${LITSNOW_UPDATE_ED25519_PUBLIC_KEY}"
            "LITSNOW_BUILD_VERSION=${LITSNOW_BUILD_VERSION}"
            "${CARGO_EXECUTABLE}" build
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core/Cargo.toml"
            --target-dir "${LITSNOW_UPDATE_HELPER_TARGET_DIR}"
            --bin litsnow-update-helper
            ${LITSNOW_UPDATE_HELPER_TARGET_ARGS}
            $<$<CONFIG:Release>:--release>
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_UPDATE_HELPER_ARTIFACT_ROOT}/${LITSNOW_CORE_PROFILE}/litsnow-update-helper${LITSNOW_CORE_SUFFIX}"
            "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-update-helper${LITSNOW_CORE_SUFFIX}"
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-core"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
if(NOT WIN32)
    add_dependencies(litsnow-update-helper-build litsnow-core)
endif()
add_dependencies(litsnow-qt litsnow-update-helper-build)

# The Rust target determines its import-library format, not the Qt compiler.
# MinGW can consume the MSVC COFF import library for our C-only FFI.
if(WIN32 AND MINGW AND LITSNOW_RUST_EFFECTIVE_TARGET MATCHES "-msvc$")
    # windeployqt sees the MinGW Qt toolchain, not the MSVC Rust toolchain.
    # Bundle the redistributable CRT as well; a developer's System32 can mask
    # this missing dependency until the package reaches a clean machine.
    set(LITSNOW_MSVC_REDIST_DIR "" CACHE PATH "MSVC CRT redistributable directory for the Rust target")
    if(NOT LITSNOW_MSVC_REDIST_DIR)
        find_program(LITSNOW_VSWHERE_EXECUTABLE NAMES vswhere
            HINTS "$ENV{ProgramFiles\(x86\)}/Microsoft Visual Studio/Installer")
        if(LITSNOW_VSWHERE_EXECUTABLE)
            execute_process(COMMAND "${LITSNOW_VSWHERE_EXECUTABLE}" -latest -products * -property installationPath
                OUTPUT_VARIABLE LITSNOW_VS_INSTALL OUTPUT_STRIP_TRAILING_WHITESPACE)
            file(TO_CMAKE_PATH "${LITSNOW_VS_INSTALL}" LITSNOW_VS_INSTALL)
            if(LITSNOW_RUST_EFFECTIVE_TARGET MATCHES "^aarch64")
                set(LITSNOW_CRT_ARCH arm64)
            elseif(LITSNOW_RUST_EFFECTIVE_TARGET MATCHES "^i686")
                set(LITSNOW_CRT_ARCH x86)
            else()
                set(LITSNOW_CRT_ARCH x64)
            endif()
            file(GLOB LITSNOW_CRT_DIRECTORIES "${LITSNOW_VS_INSTALL}/VC/Redist/MSVC/*/${LITSNOW_CRT_ARCH}/Microsoft.VC*.CRT")
            list(SORT LITSNOW_CRT_DIRECTORIES COMPARE NATURAL ORDER DESCENDING)
            if(LITSNOW_CRT_DIRECTORIES)
                list(GET LITSNOW_CRT_DIRECTORIES 0 LITSNOW_MSVC_REDIST_DIR)
            endif()
        endif()
    endif()
    # Install scripts require CMake-style paths, including user-supplied paths.
    file(TO_CMAKE_PATH "${LITSNOW_MSVC_REDIST_DIR}" LITSNOW_MSVC_REDIST_DIR)
    if(NOT EXISTS "${LITSNOW_MSVC_REDIST_DIR}/vcruntime140.dll")
        message(FATAL_ERROR "Set LITSNOW_MSVC_REDIST_DIR to the Visual C++ CRT redistributable directory matching the Rust target")
    endif()
    file(GLOB LITSNOW_MSVC_RUNTIME_FILES "${LITSNOW_MSVC_REDIST_DIR}/*.dll")
    add_custom_target(litsnow-msvc-runtime ALL
        COMMAND "${CMAKE_COMMAND}" -E make_directory "$<TARGET_FILE_DIR:litsnow-qt>"
        COMMAND "${CMAKE_COMMAND}" -E copy_if_different ${LITSNOW_MSVC_RUNTIME_FILES} "$<TARGET_FILE_DIR:litsnow-qt>"
        COMMENT "Deploying the MSVC runtime required by the Rust core and streamer"
        COMMAND_EXPAND_LISTS)
    add_dependencies(litsnow-qt litsnow-msvc-runtime)
    install(FILES ${LITSNOW_MSVC_RUNTIME_FILES} DESTINATION "${CMAKE_INSTALL_BINDIR}")
endif()
if(WIN32 AND LITSNOW_RUST_EFFECTIVE_TARGET MATCHES "-msvc$")
    set(LITSNOW_STREAMER_FFI_RUNTIME_NAME "litsnow_streamer_ffi.dll")
    set(LITSNOW_STREAMER_FFI_LINK_NAME "litsnow_streamer_ffi.dll.lib")
elseif(WIN32)
    # MinGW ld links directly against the DLL; current rustc no longer emits
    # a separate GNU import library for cdylib targets.
    set(LITSNOW_STREAMER_FFI_RUNTIME_NAME "litsnow_streamer_ffi.dll")
    set(LITSNOW_STREAMER_FFI_LINK_NAME "${LITSNOW_STREAMER_FFI_RUNTIME_NAME}")
elseif(APPLE)
    set(LITSNOW_STREAMER_FFI_RUNTIME_NAME "liblitsnow_streamer_ffi.dylib")
    set(LITSNOW_STREAMER_FFI_LINK_NAME "${LITSNOW_STREAMER_FFI_RUNTIME_NAME}")
else()
    set(LITSNOW_STREAMER_FFI_RUNTIME_NAME "liblitsnow_streamer_ffi.so")
    set(LITSNOW_STREAMER_FFI_LINK_NAME "${LITSNOW_STREAMER_FFI_RUNTIME_NAME}")
endif()
set(LITSNOW_STREAMER_FFI_RUNTIME
    "${LITSNOW_STREAMER_ARTIFACT_ROOT}/${LITSNOW_STREAMER_PROFILE}/${LITSNOW_STREAMER_FFI_RUNTIME_NAME}")
set(LITSNOW_STREAMER_FFI_LINK_LIBRARY
    "${LITSNOW_STREAMER_ARTIFACT_ROOT}/${LITSNOW_STREAMER_PROFILE}/${LITSNOW_STREAMER_FFI_LINK_NAME}")
set(LITSNOW_STREAMER_FFI_ARTIFACTS
    "${LITSNOW_STREAMER_FFI_RUNTIME}" "${LITSNOW_STREAMER_FFI_LINK_LIBRARY}")
list(REMOVE_DUPLICATES LITSNOW_STREAMER_FFI_ARTIFACTS)
set(LITSNOW_STREAMER_FFI_CARGO_COMMAND build)
set(LITSNOW_STREAMER_FFI_RUSTC_ARGS)
if(APPLE)
    set(LITSNOW_STREAMER_FFI_CARGO_COMMAND rustc)
    set(LITSNOW_STREAMER_FFI_RUSTC_ARGS -- -C rpath=yes)
endif()
file(GLOB_RECURSE LITSNOW_STREAMER_RUST_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/crates/*.rs"
    "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/crates/*/Cargo.toml")
add_custom_command(
    OUTPUT ${LITSNOW_STREAMER_FFI_ARTIFACTS}
    COMMAND "${CMAKE_COMMAND}" -E env --unset=MAKEFLAGS --unset=MFLAGS
            "CMAKE=${CMAKE_COMMAND}"
            "${CARGO_EXECUTABLE}" ${LITSNOW_STREAMER_FFI_CARGO_COMMAND}
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
            --target-dir "${LITSNOW_STREAMER_TARGET_DIR}"
            --package litsnow-streamer-ffi
            --lib
            ${LITSNOW_RUST_TARGET_ARGS}
            ${LITSNOW_STREAMER_CARGO_FEATURE_ARGS}
            --release
            ${LITSNOW_STREAMER_FFI_RUSTC_ARGS}
    DEPENDS
        "${LITSNOW_STREAMER_FEATURE_STAMP}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.lock"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/crates/litsnow-streamer-ffi/include/litsnow_streamer_ffi.h"
        ${LITSNOW_STREAMER_RUST_SOURCES}
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer"
    COMMENT "Building the embedded Litsnow streamer library"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
add_custom_target(litsnow-streamer-ffi-build
    DEPENDS ${LITSNOW_STREAMER_FFI_ARTIFACTS})

set(LITSNOW_STREAMER_PEER_PROBE_NAME "nvst-peer-probe")
set(LITSNOW_STREAMER_PEER_PROBE_TARGET_DIR "${CMAKE_BINARY_DIR}/peer-probe-rust-target")
set(LITSNOW_STREAMER_PEER_PROBE_ARTIFACT_ROOT "${LITSNOW_STREAMER_PEER_PROBE_TARGET_DIR}")
if(LITSNOW_RUST_TARGET)
    set(LITSNOW_STREAMER_PEER_PROBE_ARTIFACT_ROOT
        "${LITSNOW_STREAMER_PEER_PROBE_TARGET_DIR}/${LITSNOW_RUST_TARGET}")
endif()
set(LITSNOW_STREAMER_PEER_PROBE
    "${LITSNOW_STREAMER_PEER_PROBE_ARTIFACT_ROOT}/release/${LITSNOW_STREAMER_PEER_PROBE_NAME}")
add_custom_command(
    OUTPUT "${LITSNOW_STREAMER_PEER_PROBE}"
    COMMAND "${CMAKE_COMMAND}" -E env --unset=MAKEFLAGS --unset=MFLAGS
            "CMAKE=${CMAKE_COMMAND}"
            "${CARGO_EXECUTABLE}" build
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
            --target-dir "${LITSNOW_STREAMER_PEER_PROBE_TARGET_DIR}"
            --package litsnow-streamer-transport
            --features sony-peer-probe
            --bin nvst-peer-probe
            ${LITSNOW_RUST_TARGET_ARGS}
            --release
    DEPENDS
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.lock"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
        ${LITSNOW_STREAMER_RUST_SOURCES}
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer"
    COMMENT "Building the Sony chain RTC peer probe"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
add_custom_target(litsnow-streamer-peer-probe
    DEPENDS "${LITSNOW_STREAMER_PEER_PROBE}")

# The Rust core still probes streamer capabilities through the standalone
# streamer executable next to litsnow-core, so build and ship it alongside
# the in-process FFI library. Always release: a debug streamer is too slow
# for real-time use and would only bloat dev trees and packages.
if(WIN32)
    set(LITSNOW_STREAMER_BIN_NAME "litsnow-streamer.exe")
else()
    set(LITSNOW_STREAMER_BIN_NAME "litsnow-streamer")
endif()
set(LITSNOW_STREAMER_BIN_ARTIFACT
    "${LITSNOW_STREAMER_ARTIFACT_ROOT}/${LITSNOW_STREAMER_PROFILE}/${LITSNOW_STREAMER_BIN_NAME}")
add_custom_command(
    OUTPUT "${LITSNOW_STREAMER_BIN_ARTIFACT}"
    COMMAND "${CMAKE_COMMAND}" -E env --unset=MAKEFLAGS --unset=MFLAGS
            "CMAKE=${CMAKE_COMMAND}"
            "${CARGO_EXECUTABLE}" build
            --manifest-path "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
            --target-dir "${LITSNOW_STREAMER_TARGET_DIR}"
            --package litsnow-streamer
            --bin litsnow-streamer
            ${LITSNOW_RUST_TARGET_ARGS}
            ${LITSNOW_STREAMER_CARGO_FEATURE_ARGS}
            --release
    DEPENDS
        "${LITSNOW_STREAMER_FEATURE_STAMP}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.lock"
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/Cargo.toml"
        ${LITSNOW_STREAMER_RUST_SOURCES}
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer"
    COMMENT "Building the standalone Litsnow streamer executable"
    COMMAND_EXPAND_LISTS
    VERBATIM
)
add_custom_target(litsnow-streamer-bin-build ALL
    DEPENDS "${LITSNOW_STREAMER_BIN_ARTIFACT}")
add_dependencies(litsnow-qt litsnow-streamer-bin-build)
add_custom_command(TARGET litsnow-qt POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_STREAMER_BIN_ARTIFACT}"
            "$<TARGET_FILE_DIR:litsnow-qt>/${LITSNOW_STREAMER_BIN_NAME}")
add_library(litsnow-streamer-ffi SHARED IMPORTED GLOBAL)
if(WIN32)
    set_target_properties(litsnow-streamer-ffi PROPERTIES
        IMPORTED_IMPLIB "${LITSNOW_STREAMER_FFI_LINK_LIBRARY}"
        IMPORTED_LOCATION "${LITSNOW_STREAMER_FFI_RUNTIME}")
else()
    set_target_properties(litsnow-streamer-ffi PROPERTIES
        IMPORTED_LOCATION "${LITSNOW_STREAMER_FFI_LINK_LIBRARY}")
endif()
set_target_properties(litsnow-streamer-ffi PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES
        "${CMAKE_CURRENT_SOURCE_DIR}/../native/litsnow-streamer/crates/litsnow-streamer-ffi/include")
add_dependencies(litsnow-streamer-ffi litsnow-streamer-ffi-build)
target_link_libraries(litsnow-qt PRIVATE litsnow-streamer-ffi)
add_dependencies(litsnow-qt litsnow-streamer-ffi-build)
add_custom_command(TARGET litsnow-qt POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_STREAMER_FFI_RUNTIME}"
            "$<TARGET_FILE_DIR:litsnow-qt>/${LITSNOW_STREAMER_FFI_RUNTIME_NAME}"
    VERBATIM)
# POST_BUILD only runs when the C++ executable itself relinks. Rust-only edits rebuild the FFI
# artifact without relinking Litsnow, which previously left a stale streamer DLL beside the app.
# Keep the post-build hook for target-specific builds and add an always-considered deployment
# target for normal/default builds; copy_if_different makes the up-to-date case inexpensive.
add_custom_target(litsnow-streamer-ffi-deploy ALL
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "${LITSNOW_STREAMER_FFI_RUNTIME}"
            "$<TARGET_FILE_DIR:litsnow-qt>/${LITSNOW_STREAMER_FFI_RUNTIME_NAME}"
    COMMENT "Deploying the embedded Litsnow streamer runtime"
    VERBATIM)
add_dependencies(litsnow-streamer-ffi-deploy litsnow-streamer-ffi-build litsnow-qt)
if(APPLE)
    set_property(TARGET litsnow-qt APPEND PROPERTY BUILD_RPATH "@loader_path")
    set_property(TARGET litsnow-qt APPEND PROPERTY INSTALL_RPATH "@loader_path")
elseif(UNIX)
    set_property(TARGET litsnow-qt APPEND PROPERTY BUILD_RPATH "$ORIGIN")
endif()
