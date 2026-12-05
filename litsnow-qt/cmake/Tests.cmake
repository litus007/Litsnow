include(CTest)
if(BUILD_TESTING)
    qt_add_executable(litsnow-windowtheme-tests tests/tst_windowtheme.cpp
        src/app/platform/WindowTheme.cpp src/app/platform/WindowTheme.h)
    target_include_directories(litsnow-windowtheme-tests PRIVATE src)
    target_compile_definitions(litsnow-windowtheme-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    target_link_libraries(litsnow-windowtheme-tests PRIVATE Qt6::Test Qt6::Quick)
    if(WIN32)
        target_link_libraries(litsnow-windowtheme-tests PRIVATE dwmapi)
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        find_package(Qt6WaylandCompositor QUIET)
        if(TARGET Qt6::WaylandCompositor)
            qt_add_executable(litsnow-windowtheme-compositor tests/windowtheme_compositor.cpp)
            target_link_libraries(litsnow-windowtheme-compositor PRIVATE Qt6::WaylandCompositor)
            add_dependencies(litsnow-windowtheme-tests litsnow-windowtheme-compositor)
            target_compile_definitions(litsnow-windowtheme-tests PRIVATE
                LITSNOW_WINDOWTHEME_COMPOSITOR="$<TARGET_FILE:litsnow-windowtheme-compositor>")
        endif()
    endif()
    add_test(NAME litsnow-windowtheme-tests COMMAND litsnow-windowtheme-tests -o -,txt)
    set_tests_properties(litsnow-windowtheme-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    qt_add_executable(litsnow-applicationicons-tests tests/tst_applicationicons.cpp)
    target_link_libraries(litsnow-applicationicons-tests PRIVATE Qt6::Test Qt6::Gui)
    litsnow_add_application_icons(litsnow-applicationicons-tests)
    add_test(NAME litsnow-applicationicons-tests COMMAND litsnow-applicationicons-tests -o -,txt)
    set_tests_properties(litsnow-applicationicons-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    qt_add_executable(litsnow-graphicsdevices-tests tests/tst_graphicsdeviceselection.cpp
        src/app/platform/GraphicsDeviceSelection.cpp src/app/platform/GraphicsDeviceSelection.h)
    target_include_directories(litsnow-graphicsdevices-tests PRIVATE src)
    target_link_libraries(litsnow-graphicsdevices-tests PRIVATE Qt6::Test Qt6::Quick)
    if(WIN32)
        target_link_libraries(litsnow-graphicsdevices-tests PRIVATE user32 dxgi d3d11)
    endif()
    add_test(NAME litsnow-graphicsdevices-tests COMMAND litsnow-graphicsdevices-tests -o -,txt
        -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/graphics-device-results.xml,junitxml")
    set_tests_properties(litsnow-graphicsdevices-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    qt_add_executable(litsnow-macawdl-tests tests/tst_macawdlcontroller.cpp
        src/app/platform/MacAwdlController.cpp src/app/platform/MacAwdlController.h)
    target_include_directories(litsnow-macawdl-tests PRIVATE src)
    target_link_libraries(litsnow-macawdl-tests PRIVATE Qt6::Core Qt6::Network Qt6::Test)
    add_test(NAME litsnow-macawdl-tests COMMAND litsnow-macawdl-tests -o -,txt)
    set_tests_properties(litsnow-macawdl-tests PROPERTIES TIMEOUT 20)
    qt_add_executable(litsnow-waylandhdroutput-tests tests/tst_waylandhdroutput.cpp)
    target_link_libraries(litsnow-waylandhdroutput-tests PRIVATE Qt6::Test litsnow-platform-hdr)
    add_test(NAME litsnow-waylandhdroutput-tests COMMAND litsnow-waylandhdroutput-tests -o -,txt)
    set_tests_properties(litsnow-waylandhdroutput-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    qt_add_executable(litsnow-windowshdrdisplay-tests
        tests/tst_windowshdrdisplay.cpp
        src/streaming/rendering/WindowsHdrDisplay.cpp)
    target_include_directories(litsnow-windowshdrdisplay-tests PRIVATE src)
    target_link_libraries(litsnow-windowshdrdisplay-tests PRIVATE Qt6::Test Qt6::Gui)
    if(WIN32)
        target_link_libraries(litsnow-windowshdrdisplay-tests PRIVATE dxgi user32)
    endif()
    add_test(NAME litsnow-windowshdrdisplay-tests COMMAND litsnow-windowshdrdisplay-tests -o -,txt)
    set_tests_properties(litsnow-windowshdrdisplay-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    qt_add_executable(litsnow-hdrcolor-tests tests/tst_hdrcolor.cpp
        src/streaming/rendering/HdrChromeEffect.cpp src/streaming/rendering/HdrOutput.cpp)
    target_include_directories(litsnow-hdrcolor-tests PRIVATE src)
    target_link_libraries(litsnow-hdrcolor-tests PRIVATE Qt6::Test Qt6::GuiPrivate Qt6::Quick Qt6::QuickPrivate litsnow-platform-hdr)
    if(APPLE)
        target_sources(litsnow-hdrcolor-tests PRIVATE tests/MetalHdrOutputChecks.mm)
        set_property(TARGET litsnow-hdrcolor-tests PROPERTY OBJCXX_STANDARD 20)
        set_property(TARGET litsnow-hdrcolor-tests PROPERTY OBJCXX_STANDARD_REQUIRED ON)
        target_link_libraries(litsnow-hdrcolor-tests PRIVATE "-framework QuartzCore")
    endif()
    if(MSVC)
        if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.25)
            set_property(TARGET litsnow-hdrcolor-tests PROPERTY MSVC_DEBUG_INFORMATION_FORMAT Embedded)
        else()
            target_compile_options(litsnow-hdrcolor-tests PRIVATE /Zi)
        endif()
        target_link_options(litsnow-hdrcolor-tests PRIVATE /DEBUG)
    endif()
    qt_add_shaders(litsnow-hdrcolor-tests "litsnow-hdrcolor-test-shaders"
        PREFIX "/hdr-test" BASE "tests" FILES tests/hdrcolor_test.vert tests/hdrcolor_test.frag)
    qt_add_shaders(litsnow-hdrcolor-tests "litsnow-hdroutput-test-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders" FILES shaders/framegen.vert shaders/hdroutput.frag)
    qt_add_shaders(litsnow-hdrcolor-tests "litsnow-hdrchrome-test-shaders"
        BATCHABLE PREFIX "/litsnow/shaders" BASE "shaders" FILES ${LITSNOW_CHROME_SHADERS})
    find_package(Qt6 6.8 REQUIRED COMPONENTS QuickTest)
    qt_add_executable(litsnow-updatefailure-tests tests/tst_updatefailure.cpp)
    target_link_libraries(litsnow-updatefailure-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    add_test(NAME litsnow-updatefailure-tests COMMAND litsnow-updatefailure-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/qml-updater")
    set_tests_properties(litsnow-updatefailure-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software" TIMEOUT 30)
    qt_add_executable(litsnow-queueselector-tests tests/tst_queueselector.cpp
        src/input/WindowWheelRegion.cpp src/input/WindowWheelRegion.h)
    target_include_directories(litsnow-queueselector-tests PRIVATE src)
    target_link_libraries(litsnow-queueselector-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-queueselector-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    add_test(NAME litsnow-queueselector-tests COMMAND litsnow-queueselector-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/queueselector")
    set_tests_properties(litsnow-queueselector-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_resources(litsnow-qt "queue-selector-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/QueueSelectorAcceptance.qml)
    add_test(NAME qml-queue-selector COMMAND litsnow-qt
        --smoke-test --allow-multiple-instances --desktop --route home
        --smoke-queue-selector --reduced-motion)
    set_tests_properties(qml-queue-selector PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    qt_add_executable(litsnow-hevchelp-tests tests/tst_hevchelp.cpp)
    target_link_libraries(litsnow-hevchelp-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-hevchelp-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    add_test(NAME litsnow-hevchelp-tests COMMAND litsnow-hevchelp-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/hevchelp")
    set_tests_properties(litsnow-hevchelp-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_executable(litsnow-tenbitwarning-tests tests/tst_tenbitwarning.cpp)
    target_link_libraries(litsnow-tenbitwarning-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-tenbitwarning-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    add_test(NAME litsnow-tenbitwarning-tests COMMAND litsnow-tenbitwarning-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/tenbitwarning")
    set_tests_properties(litsnow-tenbitwarning-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_resources(litsnow-qt "ten-bit-warning-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/TenBitWarningAcceptance.qml)
    foreach(surface desktop console)
        add_test(NAME qml-ten-bit-warning-${surface} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --${surface} --route settings-streaming
            --smoke-ten-bit-warning --reduced-motion)
        set_tests_properties(qml-ten-bit-warning-${surface} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    endforeach()
    qt_add_executable(litsnow-consolelayout-tests tests/tst_consolelayout.cpp)
    target_link_libraries(litsnow-consolelayout-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-consolelayout-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-consolelayout-tests "console-layout-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_CONTROLLER_ICON_FILES}
        res/fonts/Nunito-Variable.ttf
        res/fonts/IBMPlexMono-Regular.ttf res/fonts/IBMPlexMono-Medium.ttf res/fonts/IBMPlexMono-Bold.ttf
        res/icons/nav-home.svg res/icons/nav-library.svg res/icons/nav-friends.svg
        res/icons/nav-settings.svg res/icons/nav-computer.svg
        res/icons/desktop-nav-home.svg res/icons/desktop-nav-home-on-light.svg
        res/icons/desktop-nav-library.svg res/icons/desktop-nav-library-on-light.svg
        res/icons/desktop-nav-store.svg res/icons/desktop-nav-store-on-light.svg
        res/icons/desktop-nav-friends.svg res/icons/desktop-nav-friends-on-light.svg
        res/icons/desktop-nav-settings.svg res/icons/desktop-nav-settings-on-light.svg)
    add_test(NAME litsnow-consolelayout-tests COMMAND litsnow-consolelayout-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/consolelayout")
    set_tests_properties(litsnow-consolelayout-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Basic" TIMEOUT 30)
    qt_add_executable(litsnow-consolecontrols-tests tests/tst_consolecontrols.cpp)
    target_link_libraries(litsnow-consolecontrols-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-consolecontrols-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-consolecontrols-tests "console-controls-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_CONTROLLER_ICON_FILES})
    add_test(NAME litsnow-consolecontrols-tests COMMAND litsnow-consolecontrols-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/consolecontrols")
    set_tests_properties(litsnow-consolecontrols-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Basic" TIMEOUT 45)
    qt_add_executable(litsnow-consolelaunch-tests tests/tst_consolelaunch.cpp)
    target_link_libraries(litsnow-consolelaunch-tests PRIVATE Qt6::QuickTest Qt6::Quick Qt6::Multimedia)
    target_compile_definitions(litsnow-consolelaunch-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-consolelaunch-tests "console-launch-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES res/sounds/launch-air.wav res/sounds/launch-open.wav)
    add_test(NAME litsnow-consolelaunch-tests COMMAND litsnow-consolelaunch-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/consolelaunch")
    set_tests_properties(litsnow-consolelaunch-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Basic" TIMEOUT 45)
    qt_add_executable(litsnow-consolelaunchinput-tests tests/tst_consolelaunchinput.cpp
        src/app/AppController.cpp src/app/AppController.h
        src/input/InputModeTracker.cpp src/input/InputModeTracker.h
        src/input/ControllerInput.cpp src/input/ControllerInput.h)
    target_include_directories(litsnow-consolelaunchinput-tests PRIVATE src)
    target_link_libraries(litsnow-consolelaunchinput-tests PRIVATE Qt6::Test Qt6::Gui SDL3::SDL3)
    add_test(NAME litsnow-consolelaunchinput-tests COMMAND litsnow-consolelaunchinput-tests -o -,txt)
    set_tests_properties(litsnow-consolelaunchinput-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_resources(litsnow-qt "console-launch-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ConsoleLaunchAcceptance.qml)
    qt_add_resources(litsnow-qt "console-spacing-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ConsoleSpacingAcceptance.qml)
    foreach(spacing_route home library settings-account settings-streaming settings-video
            settings-input settings-network settings-themes settings-advanced settings-recording)
        set(spacing_start_route "${spacing_route}")
        set(spacing_args)
        if(spacing_route STREQUAL "settings-recording")
            set(spacing_start_route settings)
            list(APPEND spacing_args --smoke-spacing-recording)
        endif()
        foreach(size "1920x1080" "2560x1440" "1280x800" "960x540")
            string(REPLACE "x" ";" dimensions "${size}")
            list(GET dimensions 0 spacing_width)
            list(GET dimensions 1 spacing_height)
            add_test(NAME qml-console-spacing-${spacing_route}-${size} COMMAND litsnow-qt
                --smoke-test --allow-multiple-instances --console --smoke-console-design
                --route ${spacing_start_route} --smoke-console-spacing --reduced-motion ${spacing_args}
                --smoke-width ${spacing_width} --smoke-height ${spacing_height})
            set_tests_properties(qml-console-spacing-${spacing_route}-${size} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    foreach(motion normal reduced)
        set(console_launch_args)
        if(motion STREQUAL "reduced")
            list(APPEND console_launch_args --reduced-motion)
        endif()
        add_test(NAME qml-console-launch-${motion} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --console --route home
            --smoke-console-launch ${console_launch_args})
        set_tests_properties(qml-console-launch-${motion} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    qt_add_executable(litsnow-onboarding-tests tests/tst_onboarding.cpp)
    target_link_libraries(litsnow-onboarding-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-onboarding-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    add_test(NAME litsnow-onboarding-tests COMMAND litsnow-onboarding-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/onboarding")
    set_tests_properties(litsnow-onboarding-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_resources(litsnow-qt "onboarding-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/OnboardingAcceptance.qml tests/OnboardingScrollAcceptance.qml tests/OnboardingAwdlAcceptance.qml tests/OnboardingReplayAcceptance.qml tests/OnboardingUiAcceptance.qml)
    foreach(width 960 1440)
        add_test(NAME "qml-onboarding-replay-${width}" COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route settings
            --smoke-onboarding --onboarding-replay-check --smoke-width ${width} --reduced-motion)
        set_tests_properties("qml-onboarding-replay-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    foreach(width 960 1440)
        foreach(step 0 1 3)
            add_test(NAME "qml-onboarding-layout-${width}-${step}" COMMAND litsnow-qt
                --smoke-test --allow-multiple-instances --desktop --route home
                --smoke-onboarding --onboarding-ui-check --onboarding-step ${step}
                --smoke-width ${width} --smoke-height 900 --onboarding-ui-scale 1.25 --reduced-motion)
            set_tests_properties("qml-onboarding-layout-${width}-${step}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
        endforeach()
        add_test(NAME "qml-onboarding-resolution-${width}" COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-onboarding --onboarding-ui-check --onboarding-step 1 --onboarding-resolution-expanded
            --smoke-width ${width} --smoke-height 540 --onboarding-ui-scale 1.25 --reduced-motion)
        set_tests_properties("qml-onboarding-resolution-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    foreach(width 960 1440)
        if(width EQUAL 960)
            set(awdl_height 540)
            set(awdl_scale 1.25)
        else()
            set(awdl_height 900)
            set(awdl_scale 1)
        endif()
        add_test(NAME "qml-onboarding-awdl-${width}" COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-onboarding --onboarding-awdl-check --onboarding-step 2
            --smoke-width ${width} --smoke-height ${awdl_height}
            --onboarding-ui-scale ${awdl_scale} --reduced-motion)
        set_tests_properties("qml-onboarding-awdl-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    add_test(NAME qml-onboarding-awdl-fullscreen COMMAND litsnow-qt
        --smoke-test --allow-multiple-instances --desktop --route home
        --smoke-onboarding --onboarding-awdl-check --onboarding-step 2
        --onboarding-awdl-fullscreen --reduced-motion)
    set_tests_properties(qml-onboarding-awdl-fullscreen PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    add_test(NAME qml-onboarding-login-scroll COMMAND litsnow-qt
        --smoke-test --allow-multiple-instances --desktop --route home
        --smoke-onboarding --onboarding-scroll-check --onboarding-login
        --smoke-width 960 --smoke-height 540 --reduced-motion)
    set_tests_properties(qml-onboarding-login-scroll PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    foreach(step RANGE 0 3)
        add_test(NAME "qml-onboarding-scroll-${step}" COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-onboarding --onboarding-scroll-check --onboarding-step ${step}
            --smoke-width 960 --smoke-height 540 --onboarding-ui-scale 1.25 --reduced-motion)
        set_tests_properties("qml-onboarding-scroll-${step}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    foreach(width 960 1440)
        add_test(NAME "qml-onboarding-${width}" COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-onboarding --smoke-width ${width} --reduced-motion)
        set_tests_properties("qml-onboarding-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        foreach(step RANGE 0 3)
            add_test(NAME "qml-onboarding-render-${width}-${step}" COMMAND litsnow-qt
                --smoke-test --allow-multiple-instances --desktop --route home
                --smoke-onboarding --onboarding-step ${step} --smoke-width ${width} --reduced-motion)
            set_tests_properties("qml-onboarding-render-${width}-${step}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    qt_add_executable(litsnow-streamtoasts-tests tests/tst_streamtoasts.cpp)
    target_link_libraries(litsnow-streamtoasts-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-streamtoasts-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-streamtoasts-tests "stream-toast-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_CONTROLLER_ICON_FILES})
    add_test(NAME litsnow-streamtoasts-tests COMMAND litsnow-streamtoasts-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/streamtoasts")
    set_tests_properties(litsnow-streamtoasts-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_executable(litsnow-controllericons-tests tests/tst_controllericons.cpp)
    target_link_libraries(litsnow-controllericons-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-controllericons-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-controllericons-tests "controller-icon-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_CONTROLLER_ICON_FILES} ${LITSNOW_KEYBOARD_ICON_FILES})
    add_test(NAME litsnow-controllericons-tests COMMAND litsnow-controllericons-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/controllericons")
    set_tests_properties(litsnow-controllericons-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_executable(litsnow-consoleactions-tests
        tests/tst_consoleactions.cpp src/app/AppController.cpp src/app/AppController.h)
    target_include_directories(litsnow-consoleactions-tests PRIVATE src)
    target_link_libraries(litsnow-consoleactions-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-consoleactions-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml"
        LITSNOW_CONSOLE_ACTION_TEST_DIR="${CMAKE_CURRENT_SOURCE_DIR}/tests/consoleactions")
    qt_add_resources(litsnow-consoleactions-tests "console-action-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_CONTROLLER_ICON_FILES} ${LITSNOW_KEYBOARD_ICON_FILES}
        res/fonts/Nunito-Variable.ttf res/icons/nav-home.svg res/icons/nav-library.svg
        res/icons/nav-friends.svg res/icons/nav-settings.svg res/icons/nav-computer.svg
        res/icons/store-steam.svg)
    add_test(NAME litsnow-consoleactions-tests COMMAND litsnow-consoleactions-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/consoleactions")
    set_tests_properties(litsnow-consoleactions-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QSG_RHI_BACKEND=software;QT_QUICK_CONTROLS_STYLE=Basic" TIMEOUT 30)
    qt_add_executable(litsnow-theme-tests tests/tst_theme.cpp)
    target_link_libraries(litsnow-theme-tests PRIVATE Qt6::QuickTest Qt6::Quick)
    target_compile_definitions(litsnow-theme-tests PRIVATE
        LITSNOW_QML_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml")
    qt_add_resources(litsnow-theme-tests "theme-test-assets"
        PREFIX "/qt/qml/Litsnow" FILES ${LITSNOW_KEYBOARD_ICON_FILES}
        res/brand/litsnow-mark.png res/icons/desktop-play.svg
        res/icons/store-steam.svg res/icons/store-epic.svg res/icons/store-xbox.svg)
    add_test(NAME litsnow-theme-tests COMMAND litsnow-theme-tests
        -input "${CMAKE_CURRENT_SOURCE_DIR}/tests/theme")
    set_tests_properties(litsnow-theme-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_resources(litsnow-qt "theme-settings-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ThemeSettingsAcceptance.qml)
    qt_add_resources(litsnow-qt "pending-settings-client"
        PREFIX "/acceptance" BASE tests FILES tests/PendingSettingsClient.qml)
    qt_add_resources(litsnow-qt "gpu-settings-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/GpuSettingsAcceptance.qml)
    foreach(surface desktop console)
        foreach(count 0 1 2 3)
            add_test(NAME "qml-gpu-settings-${surface}-${count}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                    --route settings-video --smoke-gpu-count ${count} --reduced-motion)
            set_tests_properties("qml-gpu-settings-${surface}-${count}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    qt_add_resources(litsnow-qt "upscaling-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/UpscalingAcceptance.qml)
    add_test(NAME qml-upscaling
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-upscaling --reduced-motion)
    set_tests_properties(qml-upscaling PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(width 960 1440)
        foreach(mode dark light)
            set(theme_mode_args)
            if(mode STREQUAL "light")
                list(APPEND theme_mode_args --smoke-light-theme)
            endif()
            add_test(NAME "qml-theme-settings-${width}-${mode}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route settings-themes --smoke-theme-settings --reduced-motion
                    --smoke-width ${width} ${theme_mode_args})
            set_tests_properties("qml-theme-settings-${width}-${mode}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        endforeach()
    endforeach()
    qt_add_executable(litsnow-framepacer-tests tests/tst_framepacer.cpp)
    target_include_directories(litsnow-framepacer-tests PRIVATE src)
    target_link_libraries(litsnow-framepacer-tests PRIVATE Qt6::Test)
    add_test(NAME litsnow-framepacer-tests COMMAND litsnow-framepacer-tests -o -,txt)
    qt_add_executable(litsnow-streampresenttimings-tests tests/tst_streampresenttimings.cpp)
    target_include_directories(litsnow-streampresenttimings-tests PRIVATE src)
    target_link_libraries(litsnow-streampresenttimings-tests PRIVATE Qt6::Test)
    add_test(NAME litsnow-streampresenttimings-tests COMMAND litsnow-streampresenttimings-tests -o -,txt)
    qt_add_executable(litsnow-streampresentation-tests tests/tst_streampresentation.cpp)
    target_include_directories(litsnow-streampresentation-tests PRIVATE src)
    target_link_libraries(litsnow-streampresentation-tests PRIVATE Qt6::Test)
    add_test(NAME litsnow-streampresentation-tests COMMAND litsnow-streampresentation-tests -o -,txt)
    qt_add_executable(litsnow-streampresentationfeedback-tests tests/tst_streampresentationfeedback.cpp)
    target_include_directories(litsnow-streampresentationfeedback-tests PRIVATE src)
    target_link_libraries(litsnow-streampresentationfeedback-tests PRIVATE Qt6::Test)
    add_test(NAME litsnow-streampresentationfeedback-tests
        COMMAND litsnow-streampresentationfeedback-tests -o -,txt)
    qt_add_executable(litsnow-senderpacing-tests tests/tst_senderpacing.cpp)
    target_include_directories(litsnow-senderpacing-tests PRIVATE src)
    target_link_libraries(litsnow-senderpacing-tests PRIVATE Qt6::Test)
    add_test(NAME litsnow-senderpacing-tests COMMAND litsnow-senderpacing-tests -o -,txt)
    qt_add_executable(litsnow-fsrupscaler-tests tests/tst_fsrupscaler.cpp)
    target_include_directories(litsnow-fsrupscaler-tests PRIVATE src)
    target_link_libraries(litsnow-fsrupscaler-tests PRIVATE Qt6::Test Qt6::Gui Qt6::GuiPrivate)
    qt_add_shaders(litsnow-fsrupscaler-tests "litsnow-fsr-composition-test-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders"
        FILES shaders/framegen.vert shaders/streamvideo.vert shaders/streamvideo.frag)
    litsnow_add_fsr_shaders(litsnow-fsrupscaler-tests)
    qt_add_executable(litsnow-flyhighpolicy-tests
        tests/tst_flyhighpolicy.cpp src/streaming/rendering/FlyHighNetwork.cpp
        src/streaming/rendering/StreamFrameInterpolator.cpp)
    target_include_directories(litsnow-flyhighpolicy-tests PRIVATE src)
    target_link_libraries(litsnow-flyhighpolicy-tests PRIVATE Qt6::Test Qt6::GuiPrivate)
    target_compile_definitions(litsnow-flyhighpolicy-tests PRIVATE
        LITSNOW_QT_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
    add_test(NAME litsnow-flyhighpolicy-tests COMMAND litsnow-flyhighpolicy-tests -o -,txt)
    set_tests_properties(litsnow-flyhighpolicy-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    qt_add_executable(litsnow-frameinterpolator-tests
        tests/tst_frameinterpolator.cpp
        src/streaming/rendering/StreamFrameInterpolator.cpp
        src/streaming/rendering/FlyHighNetwork.cpp)
    target_include_directories(litsnow-frameinterpolator-tests PRIVATE src)
    target_link_libraries(litsnow-frameinterpolator-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui Qt6::GuiPrivate)
    qt_add_shaders(litsnow-frameinterpolator-tests "litsnow-framegen-test-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders" FILES ${LITSNOW_STREAM_SHADERS})
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        find_program(LITSNOW_XVFB_RUN xvfb-run)
    endif()
    if(LITSNOW_XVFB_RUN)
        add_test(NAME litsnow-fsrupscaler-tests
            COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-fsrupscaler-tests>" -o -,txt)
        set_tests_properties(litsnow-fsrupscaler-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
        add_test(NAME litsnow-hdrcolor-tests
            COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-hdrcolor-tests>" -o -,txt)
        set_tests_properties(litsnow-hdrcolor-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
        add_test(NAME litsnow-frameinterpolator-tests
            COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-frameinterpolator-tests>" -o -,txt)
        set_tests_properties(litsnow-frameinterpolator-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
    else()
        add_test(NAME litsnow-fsrupscaler-tests COMMAND litsnow-fsrupscaler-tests -o -,txt)
        add_test(NAME litsnow-hdrcolor-tests COMMAND litsnow-hdrcolor-tests -o -,txt)
        add_test(NAME litsnow-frameinterpolator-tests COMMAND litsnow-frameinterpolator-tests -o -,txt)
        if(WIN32 OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
            set_tests_properties(litsnow-frameinterpolator-tests litsnow-fsrupscaler-tests
                PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
        endif()
    endif()
    if(WIN32)
        set_tests_properties(litsnow-hdrcolor-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=windows;QT_FORCE_STDERR_LOGGING=1")
    endif()
    set_tests_properties(litsnow-hdrcolor-tests PROPERTIES TIMEOUT 60)
    set_tests_properties(litsnow-frameinterpolator-tests PROPERTIES TIMEOUT 60)
    set_tests_properties(litsnow-fsrupscaler-tests PROPERTIES TIMEOUT 60)
    if(WIN32)
        set_tests_properties(litsnow-frameinterpolator-tests PROPERTIES
            RUN_SERIAL TRUE TIMEOUT 180)
    endif()
    qt_add_executable(litsnow-framegenerationbenchmark-tests
        tests/tst_framegenerationbenchmark.cpp
        src/streaming/rendering/FrameGenerationBenchmark.cpp
        src/streaming/rendering/StreamFrameInterpolator.cpp
        src/streaming/rendering/FlyHighNetwork.cpp)
    target_include_directories(litsnow-framegenerationbenchmark-tests PRIVATE src)
    target_link_libraries(litsnow-framegenerationbenchmark-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui Qt6::GuiPrivate)
    qt_add_shaders(litsnow-framegenerationbenchmark-tests "litsnow-framegen-benchmark-test-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders" FILES ${LITSNOW_STREAM_SHADERS})
    if(LITSNOW_XVFB_RUN)
        add_test(NAME litsnow-framegenerationbenchmark-tests
            COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-framegenerationbenchmark-tests>" -o -,txt
                -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/frame-generation-benchmark-results.xml,junitxml")
        set_tests_properties(litsnow-framegenerationbenchmark-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
    else()
        add_test(NAME litsnow-framegenerationbenchmark-tests
            COMMAND litsnow-framegenerationbenchmark-tests -o -,txt
                -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/frame-generation-benchmark-results.xml,junitxml")
        if(WIN32 OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
            set_tests_properties(litsnow-framegenerationbenchmark-tests
                PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
        endif()
    endif()
    set_tests_properties(litsnow-framegenerationbenchmark-tests PROPERTIES TIMEOUT 120)
    if(WIN32)
        set_tests_properties(litsnow-framegenerationbenchmark-tests PROPERTIES RUN_SERIAL TRUE)
    endif()
    qt_add_executable(litsnow-streamcolor-tests tests/tst_streamcolor.cpp)
    target_include_directories(litsnow-streamcolor-tests PRIVATE src)
    target_link_libraries(litsnow-streamcolor-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui Qt6::GuiPrivate)
    qt_add_shaders(litsnow-streamcolor-tests "litsnow-streamcolor-test-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders"
        FILES shaders/streamvideo.vert shaders/streamvideo.frag)
    if(LITSNOW_XVFB_RUN)
        add_test(NAME litsnow-streamcolor-tests
            COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-streamcolor-tests>" -o -,txt)
        set_tests_properties(litsnow-streamcolor-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
    else()
        add_test(NAME litsnow-streamcolor-tests COMMAND litsnow-streamcolor-tests -o -,txt)
        if(WIN32 OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
            set_tests_properties(litsnow-streamcolor-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
        endif()
    endif()
    set_tests_properties(litsnow-streamcolor-tests PROPERTIES TIMEOUT 60)
    qt_add_resources(litsnow-qt "region-ping-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/CatalogSyncAcceptance.qml tests/LibraryErrorAcceptance.qml tests/OwnershipAcceptance.qml tests/CommandSearchAcceptance.qml tests/GameDetailsLayoutAcceptance.qml tests/PushInvalidationAcceptance.qml
        tests/GameLabelsAcceptance.qml)
    foreach(details_size normal short)
        if(details_size STREQUAL "normal")
            set(details_width 1440)
            set(details_height 900)
        else()
            set(details_width 960)
            set(details_height 540)
        endif()
        foreach(details_scale 1 1.25 1.5)
            foreach(details_state owned unowned)
                add_test(NAME qml-game-details-${details_size}-${details_scale}-${details_state} COMMAND litsnow-qt
                    --smoke-test --allow-multiple-instances --desktop --route home --reduced-motion
                    --smoke-game-details-layout --details-${details_state} --details-scale ${details_scale}
                    --smoke-width ${details_width} --smoke-height ${details_height})
                set_tests_properties(qml-game-details-${details_size}-${details_scale}-${details_state} PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
            endforeach()
        endforeach()
    endforeach()
    foreach(report_motion normal reduced)
        set(report_motion_args)
        if(report_motion STREQUAL "reduced")
            list(APPEND report_motion_args --reduced-motion)
        endif()
        add_test(NAME qml-desktop-session-report-focus-${report_motion} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-game-details-layout --details-owned --details-session-report
            --smoke-width 1280 --smoke-height 800 ${report_motion_args})
        set_tests_properties(qml-desktop-session-report-focus-${report_motion} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    add_test(NAME qml-desktop-session-report-compact COMMAND litsnow-qt
        --smoke-test --allow-multiple-instances --desktop --route home --reduced-motion
        --smoke-game-details-layout --details-owned --details-session-report
        --smoke-width 960 --smoke-height 540)
    set_tests_properties(qml-desktop-session-report-compact PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    foreach(labels_width 960 1600)
        if(labels_width EQUAL 960)
            set(labels_height 600)
        else()
            set(labels_height 900)
        endif()
        add_test(NAME qml-game-labels-${labels_width} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route library --smoke-game-labels
            --smoke-width ${labels_width} --smoke-height ${labels_height} --reduced-motion)
        set_tests_properties(qml-game-labels-${labels_width} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    foreach(search_case compact normal scaled-light)
        if(search_case STREQUAL "normal")
            set(search_width 1440)
            set(search_height 900)
        else()
            set(search_width 960)
            set(search_height 720)
        endif()
        add_test(NAME qml-command-search-${search_case} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route home --smoke-command-search
            --search-${search_case} --smoke-width ${search_width} --smoke-height ${search_height} --reduced-motion)
        set_tests_properties(qml-command-search-${search_case} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    foreach(surface desktop console)
        foreach(width 960 1440)
            if(width EQUAL 960)
                set(ownership_height 720)
            else()
                set(ownership_height 900)
            endif()
            foreach(state confirmation error)
                add_test(NAME qml-ownership-${surface}-${width}-${state} COMMAND litsnow-qt
                    --smoke-test --allow-multiple-instances --${surface} --route game-detail
                    --smoke-ownership --ownership-${state} --smoke-width ${width} --smoke-height ${ownership_height} --reduced-motion)
                set_tests_properties(qml-ownership-${surface}-${width}-${state} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
            endforeach()
        endforeach()
    endforeach()
    foreach(width 960 1600)
        if(width EQUAL 960)
            set(library_error_height 540)
        else()
            set(library_error_height 900)
        endif()
        foreach(scale 1 1.5)
            add_test(NAME qml-library-error-${width}-${scale} COMMAND litsnow-qt
                --smoke-test --allow-multiple-instances --console --route library
                --smoke-library-error --smoke-width ${width} --smoke-height ${library_error_height} --reduced-motion)
            set_tests_properties(qml-library-error-${width}-${scale} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_SCALE_FACTOR=${scale}" TIMEOUT 15)
        endforeach()
    endforeach()
    foreach(width 960 1440)
        add_test(NAME qml-catalog-sync-${width} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route library
            --smoke-catalog-sync --smoke-width ${width} --smoke-height 900 --reduced-motion)
        set_tests_properties(qml-catalog-sync-${width} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
        foreach(route settings-account game-detail)
            add_test(NAME qml-catalog-notice-${route}-${width} COMMAND litsnow-qt
                --smoke-test --allow-multiple-instances --desktop --route ${route}
                --smoke-catalog-sync --smoke-width ${width} --smoke-height 900 --reduced-motion)
            set_tests_properties(qml-catalog-notice-${route}-${width} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
        endforeach()
        add_test(NAME qml-push-invalidation-${width} COMMAND litsnow-qt
            --smoke-test --allow-multiple-instances --desktop --route library
            --smoke-push-invalidation --smoke-width ${width} --smoke-height 900 --reduced-motion)
        set_tests_properties(qml-push-invalidation-${width} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    qt_add_resources(litsnow-qt "store-paging-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/RegionPingAcceptance.qml tests/RegionChoicesAcceptance.qml tests/RegionDisplayAcceptance.qml tests/StorePagingAcceptance.qml tests/BackendAvailabilityAcceptance.qml tests/StreamRecoveryAcceptance.qml tests/IdleModeAcceptance.qml tests/FrameGenerationAcceptance.qml tests/AudioOutputAcceptance.qml tests/CollectionsAcceptance.qml tests/SteamBigPictureAcceptance.qml tests/PersistentInGameSettingsAcceptance.qml tests/NetworkTestAcceptance.qml tests/SaveBandwidthAcceptance.qml tests/StoreLaunchAcceptance.qml tests/ControllerMetadataAcceptance.qml tests/MicrophoneAcceptance.qml tests/DesktopAntiAfkAcceptance.qml tests/DesktopStreamControllersAcceptance.qml tests/RecordingAcceptance.qml tests/ShortcutsAcceptance.qml tests/ConsoleSettingsAcceptance.qml)
    add_test(NAME qml-account-shortcuts
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-paper-design --smoke-accounts 4 --smoke-account-shortcuts --reduced-motion)
    set_tests_properties(qml-account-shortcuts PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    foreach(account_state IN ITEMS launch expired switching pin manage remove many console)
        if(account_state STREQUAL "many")
            set(account_args --desktop --smoke-accounts 8)
        elseif(account_state STREQUAL "console")
            set(account_args --console --smoke-accounts 4)
        else()
            set(account_args --desktop --smoke-accounts 4 --smoke-account-state ${account_state})
        endif()
        add_test(NAME qml-account-picker-${account_state}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --route accounts
                --smoke-paper-design ${account_args} --reduced-motion
                --screenshot ${CMAKE_CURRENT_BINARY_DIR}/account-picker-${account_state}.png)
        set_tests_properties(qml-account-picker-${account_state} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    endforeach()
    add_test(NAME qml-account-switch-confirm-light
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-accounts 2 --smoke-account-state switch-confirm --smoke-light-theme
            --smoke-account-chrome-check --smoke-width 1440 --smoke-height 900 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/account-switch-confirm-light.png)
    add_test(NAME qml-account-picker-fit-960
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route accounts
            --smoke-accounts 8 --smoke-settings-scale 1.25 --smoke-account-chrome-check
            --smoke-width 960 --smoke-height 540 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/account-picker-fit-960.png)
    add_test(NAME qml-account-switcher-fit-960
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route home
            --smoke-accounts 8 --smoke-account-state switcher --smoke-settings-scale 1.25
            --smoke-account-chrome-check --smoke-width 960 --smoke-height 540 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/account-switcher-fit-960.png)
    add_test(NAME qml-account-picker-error-960
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route accounts
            --smoke-accounts 8 --smoke-account-state switch-error --smoke-settings-scale 1.25
            --smoke-account-chrome-check --smoke-width 960 --smoke-height 540 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/account-picker-error-960.png)
    add_test(NAME qml-settings-rail-fit-1440
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route settings
            --smoke-paper-design --smoke-settings-scale 1.25 --smoke-settings-rail-check
            --smoke-width 1440 --smoke-height 900 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/settings-rail-fit-1440.png)
    add_test(NAME qml-settings-rail-fit-1920
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route settings
            --smoke-paper-design --smoke-settings-scale 1.25 --smoke-settings-rail-check
            --smoke-width 1920 --smoke-height 1080 --reduced-motion
            --screenshot ${CMAKE_CURRENT_BINARY_DIR}/settings-rail-fit-1920.png)
    set_tests_properties(qml-account-switch-confirm-light qml-account-picker-fit-960 qml-account-switcher-fit-960
        qml-account-picker-error-960 qml-settings-rail-fit-1440 qml-settings-rail-fit-1920
        PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    add_test(NAME qml-console-settings
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --console
            --route settings-video --smoke-console-settings --reduced-motion)
    set_tests_properties(qml-console-settings PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    add_test(NAME qml-recording
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings --smoke-recording --reduced-motion)
    set_tests_properties(qml-recording PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-shortcuts
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings --smoke-shortcuts --reduced-motion)
    set_tests_properties(qml-shortcuts PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-microphone
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-audio --smoke-microphone --reduced-motion)
    set_tests_properties(qml-microphone PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-desktop-anti-afk
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route stream --smoke-desktop-anti-afk --reduced-motion)
    set_tests_properties(qml-desktop-anti-afk PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    qt_add_resources(litsnow-qt flight_controls_acceptance
        PREFIX "/acceptance" BASE tests FILES tests/FlightControlsAcceptance.qml)
    foreach(flight_state connected light-ready empty supported-expanded forwarding-off badges drawer-home drawer-controllers stats-expanded stream-clear)
        set(flight_route settings-input)
        if(flight_state MATCHES "^(drawer-|stats-expanded|stream-clear|badges)")
            set(flight_route stream)
        endif()
        foreach(flight_mode windowed fullscreen)
            set(flight_args --smoke-test --allow-multiple-instances --desktop
                --route ${flight_route} --smoke-flight-controls --flight-state ${flight_state} --reduced-motion)
            if(flight_mode STREQUAL "fullscreen")
                list(APPEND flight_args --flight-fullscreen)
            endif()
            add_test(NAME "qml-flight-controls-${flight_state}-${flight_mode}"
                COMMAND litsnow-qt ${flight_args})
            set_tests_properties("qml-flight-controls-${flight_state}-${flight_mode}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    add_test(NAME qml-desktop-stream-controllers
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route stream --smoke-stream-controllers --reduced-motion)
    set_tests_properties(qml-desktop-stream-controllers PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    foreach(window_mode windowed fullscreen)
        set(menu_args --smoke-test --allow-multiple-instances --desktop --route stream
            --smoke-stream-controllers --controller-scene main-generation-pointer --reduced-motion)
        if(window_mode STREQUAL "fullscreen")
            list(APPEND menu_args --fullscreen)
        endif()
        add_test(NAME qml-desktop-stream-menu-navigation-${window_mode} COMMAND litsnow-qt ${menu_args})
        set_tests_properties(qml-desktop-stream-menu-navigation-${window_mode} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    foreach(surface desktop console)
        set(microphone_settings_route settings-audio)
        set(microphone_overlay desktop-stream-menu)
        if(surface STREQUAL "console")
            set(microphone_settings_route settings-input)
            set(microphone_overlay guide-session)
        endif()
        add_test(NAME qml-microphone-settings-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                --route ${microphone_settings_route} --smoke-microphone-supported --reduced-motion)
        add_test(NAME qml-microphone-muted-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                --route stream --overlay ${microphone_overlay} --smoke-microphone-muted --reduced-motion)
        set_tests_properties(qml-microphone-settings-${surface} qml-microphone-muted-${surface}
            PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    add_test(NAME qml-audio-output
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-audio --smoke-audio-output --reduced-motion)
    set_tests_properties(qml-audio-output PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    qt_add_resources(litsnow-qt "background-stream-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/BackgroundStreamAcceptance.qml)
    add_test(NAME qml-background-stream
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-audio --smoke-background-stream --reduced-motion)
    set_tests_properties(qml-background-stream PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(width 960 1440)
        add_test(NAME "qml-collections-${width}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route library --smoke-collections --smoke-width ${width} --reduced-motion)
        set_tests_properties("qml-collections-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        add_test(NAME "qml-collections-light-${width}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route library --smoke-collections --smoke-light-theme --smoke-width ${width} --reduced-motion)
        set_tests_properties("qml-collections-light-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    endforeach()
    add_test(NAME qml-controller-metadata
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-input --smoke-controller-metadata --reduced-motion)
    set_tests_properties(qml-controller-metadata PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    qt_add_resources(litsnow-qt "language-settings-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/LanguageSettingsAcceptance.qml)
    foreach(surface desktop console)
        foreach(width 900 1400)
            add_test(NAME qml-language-settings-${surface}-${width}
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                    --route settings-input --smoke-language-settings --smoke-width ${width} --reduced-motion)
            set_tests_properties(qml-language-settings-${surface}-${width} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        endforeach()
        add_test(NAME qml-language-colors-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                --route settings-streaming --smoke-language-settings --language-colors --reduced-motion)
        set_tests_properties(qml-language-colors-${surface} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        add_test(NAME qml-language-hdr-invalidation-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                --route settings-input --smoke-language-settings --language-hdr-invalidation --reduced-motion)
        set_tests_properties(qml-language-hdr-invalidation-${surface} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    endforeach()
    add_test(NAME qml-language-settings-scaled-light
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-input --smoke-language-settings --smoke-light-theme --smoke-width 1400 --reduced-motion)
    set_tests_properties(qml-language-settings-scaled-light PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    add_test(NAME qml-language-keyboard-selection
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-input --smoke-language-settings --language-keyboard-selection --reduced-motion)
    set_tests_properties(qml-language-keyboard-selection PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    qt_add_resources(litsnow-qt "frame-rate-settings-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/FrameRateSettingsAcceptance.qml)
    foreach(surface desktop console)
        if(surface STREQUAL "desktop")
            set(frame_rate_route settings-streaming)
        else()
            set(frame_rate_route settings-video)
        endif()
        foreach(width 900 1400)
            add_test(NAME qml-frame-rate-settings-${surface}-${width}
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                    --route ${frame_rate_route} --smoke-frame-rate-settings --smoke-width ${width} --reduced-motion)
            set_tests_properties(qml-frame-rate-settings-${surface}-${width} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        endforeach()
    endforeach()
    qt_add_resources(litsnow-qt "custom-background-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/CustomBackgroundAcceptance.qml)
    qt_add_resources(litsnow-qt "stream-stats-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamStatsAcceptance.qml)
    qt_add_resources(litsnow-qt "stream-stats-v2-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamStatsV2Acceptance.qml)
    qt_add_resources(litsnow-qt "flight-stats-status-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/FlightStatsStatusAcceptance.qml)
    foreach(mode compact expanded)
        foreach(window_mode windowed fullscreen)
            set(flight_stats_args --smoke-test --allow-multiple-instances --desktop --route stream
                --smoke-flight-stats-status --smoke-stats-${mode} --reduced-motion)
            if(window_mode STREQUAL "fullscreen")
                list(APPEND flight_stats_args --fullscreen)
            endif()
            add_test(NAME qml-flight-stats-status-${mode}-${window_mode}
                COMMAND litsnow-qt ${flight_stats_args})
            set_tests_properties(qml-flight-stats-status-${mode}-${window_mode} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
        endforeach()
    endforeach()
    foreach(mode compact expanded degraded scaled)
        add_test(NAME qml-stream-stats-v2-${mode}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-stream-stats-v2 --smoke-stats-${mode} --reduced-motion)
        set_tests_properties(qml-stream-stats-v2-${mode} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    foreach(mode compact expanded)
        add_test(NAME qml-stream-stats-${mode}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-stream-stats --smoke-stats-${mode} --reduced-motion)
        set_tests_properties(qml-stream-stats-${mode} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    foreach(width 960 1600)
        add_test(NAME qml-custom-background-${width}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route settings-themes --smoke-custom-background --smoke-width ${width} --reduced-motion)
        set_tests_properties(qml-custom-background-${width} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    add_test(NAME qml-steam-big-picture
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-steam-big-picture --reduced-motion)
    set_tests_properties(qml-steam-big-picture PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-persistent-in-game-settings
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-persistent-in-game-settings --reduced-motion)
    set_tests_properties(qml-persistent-in-game-settings PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-network-test
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-network --smoke-network-test --reduced-motion)
    set_tests_properties(qml-network-test PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-save-bandwidth
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-save-bandwidth --reduced-motion)
    set_tests_properties(qml-save-bandwidth PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(width 960 1600)
        foreach(mode windowed fullscreen)
            set(store_launch_args)
            if(mode STREQUAL "fullscreen")
                list(APPEND store_launch_args --smoke-store-launch-fullscreen)
            endif()
            add_test(NAME qml-store-launch-${width}-${mode}
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route settings-account --smoke-store-launch --smoke-width ${width}
                    --reduced-motion ${store_launch_args})
            set_tests_properties(qml-store-launch-${width}-${mode} PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
        endforeach()
    endforeach()
    add_test(NAME qml-frame-generation
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-frame-generation --reduced-motion)
    set_tests_properties(qml-frame-generation PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(surface desktop console)
        add_test(NAME qml-frame-generation-stats-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                --route stream --smoke-frame-generation-stats --reduced-motion)
        set_tests_properties(qml-frame-generation-stats-${surface} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
    endforeach()
    add_test(NAME qml-idle-mode
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-idle-mode --reduced-motion)
    set_tests_properties(qml-idle-mode PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-stream-recovery
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-stream-recovery --reduced-motion)
    set_tests_properties(qml-stream-recovery PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    qt_add_resources(litsnow-qt "stream-transition-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamTransitionAcceptance.qml)
    qt_add_resources(litsnow-qt "pointer-lock-hint-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/PointerLockHintAcceptance.qml)
    foreach(surface desktop console)
        set(pointer_lock_surface_args)
        if(surface STREQUAL "desktop")
            list(APPEND pointer_lock_surface_args --desktop)
        endif()
        add_test(NAME qml-pointer-lock-hint-${surface}
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances ${pointer_lock_surface_args}
                --route stream --smoke-pointer-lock --reduced-motion)
        set_tests_properties(qml-pointer-lock-hint-${surface} PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    add_test(NAME qml-stream-recovery-fullscreen
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-stream-recovery --smoke-stream-recovery-fullscreen --reduced-motion)
    set_tests_properties(qml-stream-recovery-fullscreen PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    qt_add_resources(litsnow-qt "bug-report-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/BugReportAcceptance.qml)
    add_test(NAME qml-bug-reports
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route home --smoke-bug-reports --reduced-motion)
    set_tests_properties(qml-bug-reports PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    foreach(width 960 1600)
        foreach(scale 1 1.25)
            add_test(NAME "qml-bug-report-notice-${width}-${scale}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route home --smoke-bug-reports --bug-report-notice-check
                    --bug-report-scale ${scale} --smoke-width ${width} --smoke-height 540 --reduced-motion)
            set_tests_properties("qml-bug-report-notice-${width}-${scale}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    qt_add_resources(litsnow-qt "stream-end-notice-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamEndNoticeAcceptance.qml)
    foreach(size_pair "960;540" "1600;900")
        list(GET size_pair 0 stream_end_width)
        list(GET size_pair 1 stream_end_height)
        add_test(NAME "qml-stream-end-notice-${stream_end_width}x${stream_end_height}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route home --smoke-stream-end-notice-check --reduced-motion
                --smoke-width ${stream_end_width} --smoke-height ${stream_end_height})
        set_tests_properties("qml-stream-end-notice-${stream_end_width}x${stream_end_height}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    qt_add_resources(litsnow-qt "console-stream-end-notice-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ConsoleStreamEndNoticeAcceptance.qml)
    qt_add_resources(litsnow-qt "clock-skew-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ClockSkewAcceptance.qml)
    qt_add_resources(litsnow-qt "clock-skew-overlap-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ClockSkewOverlapAcceptance.qml)
    foreach(order update-first clock-first)
        foreach(mode windowed fullscreen)
            set(clock_overlap_args --smoke-test --allow-multiple-instances --console --route home
                --smoke-clock-skew-overlap-check ${order} --reduced-motion)
            if(mode STREQUAL "fullscreen")
                list(APPEND clock_overlap_args --clock-overlap-fullscreen)
            endif()
            add_test(NAME "qml-clock-skew-overlap-${order}-${mode}" COMMAND litsnow-qt ${clock_overlap_args})
            set_tests_properties("qml-clock-skew-overlap-${order}-${mode}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 25)
        endforeach()
    endforeach()
    qt_add_resources(litsnow-qt "titlebar-keyboard-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/WindowTitleBarAcceptance.qml)
    qt_add_resources(litsnow-qt "literal-game-title-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/LiteralGameTitleAcceptance.qml)
    foreach(sink game-detail console-choice console-choice-description desktop-exit desktop-menu desktop-starting)
        set(title_surface --desktop)
        if(sink MATCHES "^(game-detail|console-choice|console-choice-description)$")
            set(title_surface --console)
        endif()
        add_test(NAME "qml-literal-game-title-${sink}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances ${title_surface}
                --route home --smoke-literal-game-title-check ${sink} --reduced-motion)
        set_tests_properties("qml-literal-game-title-${sink}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    foreach(surface desktop console)
        foreach(check clock-skew titlebar-keyboard)
            add_test(NAME "qml-${check}-${surface}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                    --route home --smoke-${check}-check --reduced-motion)
            set_tests_properties("qml-${check}-${surface}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
        endforeach()
    endforeach()
    foreach(size_pair "1280;720" "1920;1080")
        list(GET size_pair 0 console_end_width)
        list(GET size_pair 1 console_end_height)
        add_test(NAME "qml-console-stream-end-notice-${console_end_width}x${console_end_height}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --console
                --route game-detail --smoke-console-stream-end-notice-check --reduced-motion
                --smoke-width ${console_end_width} --smoke-height ${console_end_height})
        set_tests_properties("qml-console-stream-end-notice-${console_end_width}x${console_end_height}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endforeach()
    qt_add_resources(litsnow-qt "queue-drop-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/QueueDropsAcceptance.qml)
    qt_add_resources(litsnow-qt "color-format-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/ColorFormatAcceptance.qml)
    set(color_format_environment "QT_QPA_PLATFORM=offscreen")
    if(WIN32)
        set(color_format_environment "QT_QPA_PLATFORM=windows;QT_FORCE_STDERR_LOGGING=1")
    endif()
    foreach(surface desktop console)
        foreach(source decoder server)
            foreach(mode windowed fullscreen)
                set(color_format_args)
                if(source STREQUAL "server")
                    list(APPEND color_format_args --smoke-color-format-server)
                endif()
                if(mode STREQUAL "fullscreen")
                    list(APPEND color_format_args --smoke-color-format-fullscreen)
                endif()
                add_test(NAME "qml-color-format-${surface}-${source}-${mode}"
                    COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface}
                        --route stream --smoke-color-format --reduced-motion ${color_format_args})
                set_tests_properties("qml-color-format-${surface}-${source}-${mode}" PROPERTIES
                    ENVIRONMENT "${color_format_environment}" TIMEOUT 15)
            endforeach()
        endforeach()
    endforeach()
    foreach(mode windowed fullscreen)
        set(color_format_args)
        if(mode STREQUAL "fullscreen")
            list(APPEND color_format_args --smoke-color-format-fullscreen)
        endif()
        add_test(NAME "qml-color-format-menu-${mode}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-color-format --smoke-color-format-overlay
                --reduced-motion ${color_format_args})
        set_tests_properties("qml-color-format-menu-${mode}" PROPERTIES
            ENVIRONMENT "${color_format_environment}" TIMEOUT 15)
    endforeach()
    qt_add_resources(litsnow-qt "stream-toast-pending-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamToastPendingAcceptance.qml)
    qt_add_resources(litsnow-qt "hdr-downgrade-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/HdrDowngradeAcceptance.qml)
    foreach(mode windowed fullscreen)
        set(hdr_downgrade_args)
        if(mode STREQUAL "fullscreen")
            list(APPEND hdr_downgrade_args --smoke-hdr-downgrade-fullscreen)
        endif()
        add_test(NAME "qml-hdr-downgrade-${mode}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-hdr-downgrade --reduced-motion ${hdr_downgrade_args})
        set_tests_properties("qml-hdr-downgrade-${mode}" PROPERTIES
            ENVIRONMENT "${color_format_environment}" TIMEOUT 15)
    endforeach()
    # The toast column only raises a notice while no blocking stream overlay is open, so the
    # decoder notice is pinned on the bare stream route at the three audited sizes: the wrapped
    # instruction must fit the column and stay inside the window.
    qt_add_resources(litsnow-qt "decoder-notice-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/StreamDecoderNoticeAcceptance.qml)
    foreach(size_pair "960;540" "1440;900" "1920;1080")
        list(GET size_pair 0 decoder_notice_width)
        list(GET size_pair 1 decoder_notice_height)
        add_test(NAME "qml-decoder-notice-${decoder_notice_width}x${decoder_notice_height}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-decoder-notice --reduced-motion
                --smoke-width ${decoder_notice_width} --smoke-height ${decoder_notice_height}
                --screenshot ${CMAKE_CURRENT_BINARY_DIR}/decoder-notice-${decoder_notice_width}x${decoder_notice_height}.png)
        set_tests_properties("qml-decoder-notice-${decoder_notice_width}x${decoder_notice_height}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
    endforeach()
    add_test(NAME "qml-stream-toast-pending-stats-overlay"
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route stream --smoke-stream-toast-pending
            --overlay desktop-stream-stats-expanded
            --smoke-width 960 --smoke-height 540 --reduced-motion)
    set_tests_properties("qml-stream-toast-pending-stats-overlay" PROPERTIES
        ENVIRONMENT "${color_format_environment}" TIMEOUT 30)
    add_test(NAME "qml-stream-toast-overflow-queue"
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route stream --smoke-stream-toast-pending --toast-overflow-queue
            --overlay desktop-stream-stats-expanded
            --smoke-width 960 --smoke-height 540 --reduced-motion)
    set_tests_properties("qml-stream-toast-overflow-queue" PROPERTIES
        ENVIRONMENT "${color_format_environment}" TIMEOUT 30)
    foreach(minimum_fixture color-format hdr-downgrade)
        add_test(NAME "qml-${minimum_fixture}-minimum-stats-overlay"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route stream --smoke-${minimum_fixture}
                --overlay desktop-stream-stats-expanded
                --smoke-width 960 --smoke-height 540 --reduced-motion)
        set_tests_properties("qml-${minimum_fixture}-minimum-stats-overlay" PROPERTIES
            ENVIRONMENT "${color_format_environment}" TIMEOUT 15)
    endforeach()
    foreach(width 960 1440)
        foreach(view stats report)
            set(queue_drop_args)
            if(view STREQUAL "report")
                list(APPEND queue_drop_args --smoke-queue-report)
            endif()
            add_test(NAME "qml-queue-drops-${width}-${view}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route settings-streaming --smoke-queue-drops --reduced-motion
                    --smoke-width ${width} ${queue_drop_args})
            set_tests_properties("qml-queue-drops-${width}-${view}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        endforeach()
    endforeach()
    add_test(NAME qml-backend-availability
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-backend-availability --reduced-motion)
    set_tests_properties(qml-backend-availability PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    add_test(NAME qml-store-paging
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route store --smoke-store-paging --reduced-motion)
    set_tests_properties(qml-store-paging PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(width 960 1440)
        foreach(motion normal reduced)
            set(store_motion_args)
            if(motion STREQUAL "reduced")
                list(APPEND store_motion_args --reduced-motion)
            endif()
            add_test(NAME "qml-store-navigation-${width}-${motion}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route store --smoke-store-paging --smoke-store-navigation
                    --smoke-width ${width} --smoke-height 900 ${store_motion_args})
            set_tests_properties("qml-store-navigation-${width}-${motion}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
        endforeach()
    endforeach()
    foreach(width 960 1440)
        add_test(NAME "qml-region-ping-${width}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route settings-network --smoke-region-ping --smoke-width ${width} --reduced-motion)
        set_tests_properties("qml-region-ping-${width}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    set(LITSNOW_QT_SMOKE_TIMEOUT 5)
    if(APPLE AND "x86_64" IN_LIST CMAKE_OSX_ARCHITECTURES)
        set(LITSNOW_QT_SMOKE_TIMEOUT 15)
    endif()

    add_executable(litsnow-fake-core tests/fake_core.cpp)

    qt_add_executable(litsnow-localization-tests
        tests/tst_localization.cpp
        src/localization/Localization.cpp
        src/localization/Localization.h
    )
    target_include_directories(litsnow-localization-tests PRIVATE src)
    target_link_libraries(litsnow-localization-tests PRIVATE Qt6::Test Qt6::Core)
    target_compile_definitions(litsnow-localization-tests PRIVATE
        LITSNOW_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/..")
    qt_add_resources(litsnow-localization-tests "litsnow-test-locales"
        PREFIX "/locales"
        FILES ${LITSNOW_LOCALE_FILES}
    )
    add_test(NAME litsnow-localization-tests
             COMMAND litsnow-localization-tests -o -,txt)

    qt_add_executable(litsnow-qt-tests
        tests/tst_appcontroller.cpp
        src/app/AppController.cpp
        src/app/AppController.h
    )
    target_include_directories(litsnow-qt-tests PRIVATE src)
    target_link_libraries(litsnow-qt-tests PRIVATE Qt6::Test Qt6::Core Qt6::Gui)
    add_test(NAME litsnow-qt-tests COMMAND litsnow-qt-tests -o -,txt)
    set_tests_properties(litsnow-qt-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

    qt_add_executable(litsnow-coreclient-tests
        tests/tst_coreclient.cpp
        src/core/CoreClient.cpp
        src/core/CoreClient.h
    )
    target_include_directories(litsnow-coreclient-tests PRIVATE src)
    target_link_libraries(litsnow-coreclient-tests PRIVATE Qt6::Test Qt6::Core)
    target_compile_definitions(litsnow-coreclient-tests PRIVATE
        LITSNOW_TEST_CORE_PATH="$<TARGET_FILE_DIR:litsnow-qt>/litsnow-core${CMAKE_EXECUTABLE_SUFFIX}")
    add_dependencies(litsnow-coreclient-tests litsnow-fake-core litsnow-core)
    add_test(NAME litsnow-coreclient-tests COMMAND litsnow-coreclient-tests -o -,txt)

    qt_add_executable(litsnow-streamvideo-tests
        tests/tst_streamvideoitem.cpp
        ${LITSNOW_STREAM_RUNTIME_SOURCES}
        ${LITSNOW_STREAM_PRESENTATION_SOURCES}
    )
    target_include_directories(litsnow-streamvideo-tests PRIVATE src)
    litsnow_add_fsr_shaders(litsnow-streamvideo-tests)
    qt_add_shaders(litsnow-streamvideo-tests "litsnow-stream-test-shaders"
        PREFIX "/litsnow/shaders"
        BASE "shaders"
        FILES ${LITSNOW_STREAM_SHADERS}
    )
    target_link_libraries(litsnow-streamvideo-tests PRIVATE
        litsnow-platform-input
        litsnow-platform-hdr
        Qt6::Test Qt6::Core Qt6::Gui Qt6::GuiPrivate Qt6::Qml Qt6::Quick Qt6::QuickPrivate
        litsnow-streamer-ffi)
    if(WIN32)
        target_link_libraries(litsnow-streamvideo-tests PRIVATE user32)
    endif()
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        target_link_libraries(litsnow-streamvideo-tests PRIVATE Vulkan::Vulkan)
    endif()
    add_dependencies(litsnow-streamvideo-tests litsnow-streamer-ffi-build)
    if(WIN32 OR CMAKE_SYSTEM_NAME STREQUAL "Linux")
        qt_add_executable(litsnow-nativeframegeneration-tests
            tests/tst_nativeframegeneration.cpp
            ${LITSNOW_STREAM_RUNTIME_SOURCES}
            src/streaming/rendering/NativeStreamRenderCallback.cpp
            src/streaming/rendering/HdrOutput.cpp
            src/streaming/rendering/StreamFrameInterpolator.cpp
            src/streaming/rendering/FlyHighNetwork.cpp
            src/streaming/rendering/LinuxVulkanGraphics.cpp)
        target_include_directories(litsnow-nativeframegeneration-tests PRIVATE src)
        litsnow_add_fsr_shaders(litsnow-nativeframegeneration-tests)
        target_link_libraries(litsnow-nativeframegeneration-tests PRIVATE
            Qt6::Test Qt6::GuiPrivate Qt6::Quick Qt6::QuickPrivate litsnow-streamer-ffi litsnow-platform-hdr)
        if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
            target_link_libraries(litsnow-nativeframegeneration-tests PRIVATE Vulkan::Vulkan)
        endif()
        add_dependencies(litsnow-nativeframegeneration-tests litsnow-streamer-ffi-build)
        qt_add_shaders(litsnow-nativeframegeneration-tests "litsnow-native-framegen-test-shaders"
            PREFIX "/litsnow/shaders" BASE "shaders" FILES ${LITSNOW_STREAM_SHADERS})
        if(LITSNOW_XVFB_RUN)
            add_test(NAME litsnow-nativeframegeneration-tests
                COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-nativeframegeneration-tests>" -o -,txt
                    -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/native-frame-generation-results.xml,junitxml")
            set_tests_properties(litsnow-nativeframegeneration-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=xcb")
        else()
            add_test(NAME litsnow-nativeframegeneration-tests COMMAND litsnow-nativeframegeneration-tests -o -,txt
                -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/native-frame-generation-results.xml,junitxml")
            set_tests_properties(litsnow-nativeframegeneration-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
        endif()
        set_tests_properties(litsnow-nativeframegeneration-tests PROPERTIES TIMEOUT 60)
    endif()
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        qt_add_executable(litsnow-linuxvulkangraphics-tests
            tests/tst_linuxvulkangraphics.cpp
            src/streaming/rendering/LinuxVulkanGraphics.cpp
            src/streaming/rendering/LinuxVulkanGraphics.h)
        target_include_directories(litsnow-linuxvulkangraphics-tests PRIVATE src)
        target_link_libraries(litsnow-linuxvulkangraphics-tests PRIVATE
            Qt6::Test Qt6::GuiPrivate Qt6::QuickPrivate litsnow-streamer-ffi Vulkan::Vulkan)
        add_dependencies(litsnow-linuxvulkangraphics-tests litsnow-streamer-ffi-build)
        if(TARGET litsnow-windowtheme-compositor)
            add_dependencies(litsnow-linuxvulkangraphics-tests litsnow-windowtheme-compositor)
            target_compile_definitions(litsnow-linuxvulkangraphics-tests PRIVATE
                LITSNOW_WINDOWTHEME_COMPOSITOR="$<TARGET_FILE:litsnow-windowtheme-compositor>")
        endif()
        add_test(NAME litsnow-linuxvulkangraphics-tests
            COMMAND litsnow-linuxvulkangraphics-tests -o -,txt)
        set_tests_properties(litsnow-linuxvulkangraphics-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endif()
    add_test(NAME litsnow-streamvideo-tests
             COMMAND litsnow-streamvideo-tests -o -,txt)
    set_tests_properties(litsnow-streamvideo-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
    qt_add_executable(litsnow-windowsmoveloop-tests tests/tst_windowswindowmoveloop.cpp)
    target_link_libraries(litsnow-windowsmoveloop-tests PRIVATE litsnow-platform-input Qt6::Test)
    add_test(NAME litsnow-windowsmoveloop-tests COMMAND litsnow-windowsmoveloop-tests -o -,txt
        -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/windows-move-loop-results.xml,junitxml")
    if(WIN32)
        add_test(NAME litsnow-windowsmoveloop-native-tests
            COMMAND litsnow-streamvideo-tests nativeWindowMoveLoopOwnsTheCursorUntilItExits -o -,txt
            -o "${CMAKE_CURRENT_BINARY_DIR}/Testing/Temporary/native-stream-item-move-loop-results.xml,junitxml")
        set_tests_properties(litsnow-windowsmoveloop-native-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=windows;QT_QUICK_BACKEND=software"
            RUN_SERIAL TRUE TIMEOUT 30 LABELS "ci-unit")
        set_tests_properties(litsnow-windowsmoveloop-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=windows" RUN_SERIAL TRUE TIMEOUT 30)
    else()
        set_tests_properties(litsnow-windowsmoveloop-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    endif()

    qt_add_executable(litsnow-waylandpointer-tests tests/tst_waylandpointercapture.cpp)
    target_link_libraries(litsnow-waylandpointer-tests PRIVATE litsnow-platform-input Qt6::Test)
    add_test(NAME litsnow-waylandpointer-tests COMMAND litsnow-waylandpointer-tests -o -,txt)
    set_tests_properties(litsnow-waylandpointer-tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")

    qt_add_executable(litsnow-macpointer-tests tests/tst_macpointercapture.cpp)
    target_link_libraries(litsnow-macpointer-tests PRIVATE litsnow-platform-input Qt6::Test)
    add_test(NAME litsnow-macpointer-tests COMMAND litsnow-macpointer-tests -o -,txt)
    set_tests_properties(litsnow-macpointer-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)
    if(APPLE)
        add_test(NAME litsnow-macpointer-native-tests
            COMMAND litsnow-macpointer-tests nativeCocoaCaptureRestoresCursor -o -,txt)
        set_tests_properties(litsnow-macpointer-native-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=cocoa" RUN_SERIAL TRUE TIMEOUT 30 LABELS "interactive-desktop")
    endif()

    qt_add_executable(litsnow-nativestreamruntime-tests
        tests/tst_nativestreamruntime.cpp
        ${LITSNOW_STREAM_RUNTIME_SOURCES}
    )
    target_include_directories(litsnow-nativestreamruntime-tests PRIVATE src)
    target_link_libraries(litsnow-nativestreamruntime-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui litsnow-streamer-ffi)
    add_dependencies(litsnow-nativestreamruntime-tests litsnow-streamer-ffi-build)
    add_test(NAME litsnow-nativestreamruntime-tests
             COMMAND litsnow-nativestreamruntime-tests -o -,txt)
    set_tests_properties(litsnow-nativestreamruntime-tests PROPERTIES TIMEOUT 15)
    qt_add_executable(litsnow-nativepresentation-tests
        tests/tst_nativepresentation.cpp ${LITSNOW_STREAM_RUNTIME_SOURCES})
    target_include_directories(litsnow-nativepresentation-tests PRIVATE src)
    target_link_libraries(litsnow-nativepresentation-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui litsnow-streamer-ffi)
    add_dependencies(litsnow-nativepresentation-tests litsnow-streamer-ffi-build)
    add_test(NAME litsnow-nativepresentation-tests COMMAND litsnow-nativepresentation-tests -o -,txt)
    set_tests_properties(litsnow-nativepresentation-tests PROPERTIES TIMEOUT 8)

    if(UNIX AND NOT APPLE)
        qt_add_executable(litsnow-sonychain-tests
            tests/tst_sonychain.cpp
            src/input/ControllerInput.cpp
            src/input/ControllerInput.h
            src/input/SdlDeviceClaim.h
            src/input/SonySnapshotWire.h
            ${LITSNOW_STREAM_RUNTIME_SOURCES}
        )
        target_include_directories(litsnow-sonychain-tests PRIVATE src)
        target_link_libraries(litsnow-sonychain-tests PRIVATE
            Qt6::Test Qt6::Core Qt6::Gui Qt6::Network SDL3::SDL3 litsnow-streamer-ffi)
        target_compile_definitions(litsnow-sonychain-tests PRIVATE
            LITSNOW_QT_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
        add_dependencies(litsnow-sonychain-tests
            litsnow-streamer-ffi-build litsnow-streamer-peer-probe)
        add_custom_target(litsnow-streamer-peer-probe-deploy ALL
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${LITSNOW_STREAMER_PEER_PROBE}"
                "$<TARGET_FILE_DIR:litsnow-sonychain-tests>/${LITSNOW_STREAMER_PEER_PROBE_NAME}"
            DEPENDS litsnow-streamer-peer-probe
            COMMENT "Deploying the Sony chain RTC peer probe"
            VERBATIM)
        add_dependencies(litsnow-sonychain-tests litsnow-streamer-peer-probe-deploy)
        add_test(NAME litsnow-sonychain-tests
                 COMMAND litsnow-sonychain-tests -o -,txt)
        set_tests_properties(litsnow-sonychain-tests PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
            TIMEOUT 180
        )
    endif()

    if(APPLE OR WIN32)
        add_custom_target(litsnow-streamer-ffi-test-runtime ALL
            COMMAND ${CMAKE_COMMAND} -E make_directory
                "$<TARGET_FILE_DIR:litsnow-streamvideo-tests>"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${LITSNOW_STREAMER_FFI_RUNTIME}"
                "$<TARGET_FILE_DIR:litsnow-streamvideo-tests>/"
            COMMAND ${CMAKE_COMMAND} -E make_directory
                "$<TARGET_FILE_DIR:litsnow-nativestreamruntime-tests>"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${LITSNOW_STREAMER_FFI_RUNTIME}"
                "$<TARGET_FILE_DIR:litsnow-nativestreamruntime-tests>/"
            COMMAND ${CMAKE_COMMAND} -E make_directory
                "$<TARGET_FILE_DIR:litsnow-nativepresentation-tests>"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${LITSNOW_STREAMER_FFI_RUNTIME}"
                "$<TARGET_FILE_DIR:litsnow-nativepresentation-tests>/"
            DEPENDS litsnow-streamer-ffi-build
            COMMENT "Deploying the embedded streamer runtime for CTest")
        foreach(test_target IN ITEMS
                litsnow-streamvideo-tests
                litsnow-nativestreamruntime-tests
                litsnow-nativepresentation-tests)
            add_dependencies(${test_target} litsnow-streamer-ffi-test-runtime)
            set_property(TARGET ${test_target} APPEND PROPERTY BUILD_RPATH "@loader_path")
        endforeach()
    endif()

    qt_add_executable(litsnow-embedded-orchestration-tests
        tests/tst_embeddedorchestration.cpp
    )
    target_link_libraries(litsnow-embedded-orchestration-tests PRIVATE Qt6::Test Qt6::Core Qt6::Qml)
    target_include_directories(litsnow-embedded-orchestration-tests PRIVATE src)
    target_compile_definitions(litsnow-embedded-orchestration-tests PRIVATE
        LITSNOW_QT_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
    add_test(NAME litsnow-embedded-orchestration-tests
             COMMAND litsnow-embedded-orchestration-tests -o -,txt)

    qt_add_executable(litsnow-singleinstance-tests
        tests/tst_singleinstance.cpp
        src/app/SingleInstance.cpp
        src/app/SingleInstance.h
    )
    target_include_directories(litsnow-singleinstance-tests PRIVATE src)
    target_link_libraries(litsnow-singleinstance-tests PRIVATE Qt6::Test Qt6::Core Qt6::Network)
    add_test(NAME litsnow-singleinstance-tests
             COMMAND litsnow-singleinstance-tests -o -,txt)

    qt_add_executable(litsnow-thumbnail-tests
        tests/tst_thumbnailgenerator.cpp
        src/media/ThumbnailGenerator.cpp
        src/media/ThumbnailGenerator.h
    )
    target_include_directories(litsnow-thumbnail-tests PRIVATE src)
    target_link_libraries(litsnow-thumbnail-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui Qt6::Multimedia)
    add_test(NAME litsnow-thumbnail-tests COMMAND litsnow-thumbnail-tests -o -,txt)
    set_tests_properties(litsnow-thumbnail-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 8
    )
    qt_add_executable(litsnow-generichidinput-tests tests/tst_generichidinput.cpp)
    target_link_libraries(litsnow-generichidinput-tests PRIVATE
        Qt6::Test Qt6::Gui litsnow-generic-hid)
    target_sources(litsnow-generichidinput-tests PRIVATE
        src/input/ControllerInput.cpp src/input/ControllerInput.h)
    add_test(NAME litsnow-generichidinput-tests COMMAND litsnow-generichidinput-tests -o -,txt)
    set_tests_properties(litsnow-generichidinput-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 30)

    qt_add_executable(litsnow-controllerinput-tests
        tests/tst_controllerinput.cpp
        tests/SdlJoystickTestSession.h
        src/input/ControllerInput.cpp
        src/input/ControllerInput.h
        src/input/SdlDeviceClaim.h
    )
    target_include_directories(litsnow-controllerinput-tests PRIVATE src)
    target_link_libraries(litsnow-controllerinput-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui SDL3::SDL3)
    add_test(NAME litsnow-controllerinput-tests
             COMMAND litsnow-controllerinput-tests -o -,txt)
    set_tests_properties(litsnow-controllerinput-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 30
    )
    qt_add_executable(litsnow-controllernavigation-tests
        tests/tst_controllernavigation.cpp
        src/input/ControllerInput.cpp
        src/input/ControllerInput.h
        src/input/SdlDeviceClaim.h
    )
    target_include_directories(litsnow-controllernavigation-tests PRIVATE src)
    target_link_libraries(litsnow-controllernavigation-tests PRIVATE
        Qt6::Test Qt6::Quick SDL3::SDL3)
    add_test(NAME litsnow-controllernavigation-tests
             COMMAND litsnow-controllernavigation-tests -o -,txt)
    set_tests_properties(litsnow-controllernavigation-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QSG_RHI_BACKEND=software"
        TIMEOUT 15
    )
    qt_add_executable(litsnow-controllertuning-tests
        tests/tst_controllertuning.cpp
        src/input/ControllerInput.cpp
        src/input/ControllerInput.h
        src/input/SdlDeviceClaim.h
    )
    target_include_directories(litsnow-controllertuning-tests PRIVATE src)
    target_link_libraries(litsnow-controllertuning-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui SDL3::SDL3)
    add_test(NAME litsnow-controllertuning-tests
             COMMAND litsnow-controllertuning-tests -o -,txt)
    set_tests_properties(litsnow-controllertuning-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 15
    )
    qt_add_executable(litsnow-controllersources-tests
        tests/tst_controllersources.cpp
        tests/SdlJoystickTestSession.h
        src/input/ControllerInput.cpp
        src/input/ControllerInput.h
        src/input/SdlDeviceClaim.h
    )
    target_include_directories(litsnow-controllersources-tests PRIVATE src)
    target_link_libraries(litsnow-controllersources-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui SDL3::SDL3)
    add_test(NAME litsnow-controllersources-tests
             COMMAND litsnow-controllersources-tests -o -,txt)
    set_tests_properties(litsnow-controllersources-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 20
    )
    qt_add_executable(litsnow-controllermetadata-tests
        tests/tst_controllermetadata.cpp
        src/input/ControllerInput.cpp
        src/input/ControllerInput.h
        src/input/SdlDeviceClaim.h
    )
    target_include_directories(litsnow-controllermetadata-tests PRIVATE src)
    target_link_libraries(litsnow-controllermetadata-tests PRIVATE
        Qt6::Test Qt6::Core Qt6::Gui SDL3::SDL3)
    add_test(NAME litsnow-controllermetadata-tests
             COMMAND litsnow-controllermetadata-tests -o -,txt)
    set_tests_properties(litsnow-controllermetadata-tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 30
    )
    foreach(target litsnow-consolelaunchinput-tests litsnow-sonychain-tests
            litsnow-controllerinput-tests litsnow-controllernavigation-tests
            litsnow-controllertuning-tests litsnow-controllersources-tests
            litsnow-controllermetadata-tests)
        if(TARGET ${target})
            target_link_libraries(${target} PRIVATE litsnow-generic-hid)
        endif()
    endforeach()
    if(APPLE)
        set_tests_properties(
            litsnow-consolelaunchinput-tests
            litsnow-generichidinput-tests
            litsnow-controllerinput-tests
            litsnow-controllernavigation-tests
            litsnow-controllertuning-tests
            litsnow-controllersources-tests
            litsnow-controllermetadata-tests
            PROPERTIES RESOURCE_LOCK macos-controller-discovery
        )
    endif()
    set(LITSNOW_CI_UNIT_TEST_TARGETS
        litsnow-generichidinput-tests
        litsnow-windowtheme-tests
        litsnow-updatefailure-tests
        litsnow-queueselector-tests
        litsnow-applicationicons-tests
        litsnow-tenbitwarning-tests
        litsnow-graphicsdevices-tests
        litsnow-consolelayout-tests
        litsnow-consolecontrols-tests
        litsnow-consolelaunch-tests
        litsnow-consolelaunchinput-tests
        litsnow-consoleactions-tests
        litsnow-macawdl-tests
        litsnow-controllericons-tests
        litsnow-streamtoasts-tests
        litsnow-waylandhdroutput-tests
        litsnow-hdrcolor-tests
        litsnow-theme-tests
        litsnow-framepacer-tests
        litsnow-streampresenttimings-tests
        litsnow-streampresentation-tests
        litsnow-streampresentationfeedback-tests
        litsnow-senderpacing-tests
        litsnow-flyhighpolicy-tests
        litsnow-frameinterpolator-tests
        litsnow-framegenerationbenchmark-tests
        litsnow-fsrupscaler-tests
        litsnow-streamcolor-tests
        litsnow-localization-tests
        litsnow-qt-tests
        litsnow-coreclient-tests
        litsnow-waylandpointer-tests
        litsnow-windowsmoveloop-tests
        litsnow-macpointer-tests
        litsnow-embedded-orchestration-tests
        litsnow-singleinstance-tests
        litsnow-thumbnail-tests
        litsnow-controllerinput-tests
        litsnow-controllernavigation-tests
        litsnow-controllertuning-tests
        litsnow-controllersources-tests
        litsnow-controllermetadata-tests
    )
    if(TARGET litsnow-nativeframegeneration-tests)
        list(APPEND LITSNOW_CI_UNIT_TEST_TARGETS litsnow-nativeframegeneration-tests)
    endif()
    if(WIN32)
        list(REMOVE_ITEM LITSNOW_CI_UNIT_TEST_TARGETS litsnow-hdrcolor-tests)
        list(REMOVE_ITEM LITSNOW_CI_UNIT_TEST_TARGETS litsnow-queueselector-tests)
        set_tests_properties(litsnow-hdrcolor-tests PROPERTIES LABELS "interactive-desktop")
        add_custom_target(litsnow-interactive-tests DEPENDS litsnow-hdrcolor-tests)
    elseif(APPLE)
        add_custom_target(litsnow-interactive-tests DEPENDS litsnow-macpointer-tests)
    endif()
    add_custom_target(litsnow-ci-unit-tests DEPENDS ${LITSNOW_CI_UNIT_TEST_TARGETS})
    set_tests_properties(${LITSNOW_CI_UNIT_TEST_TARGETS} PROPERTIES LABELS "ci-unit")

    if(WIN32)
        add_dependencies(litsnow-ci-unit-tests litsnow-streamvideo-tests)
        add_dependencies(litsnow-nativeframegeneration-tests litsnow-streamer-ffi-test-runtime)
        # Qt's executable helper defaults to the GUI subsystem on Windows. Keep
        # test runners as console programs so CTest captures QtTest failures.
        set_target_properties(
            litsnow-windowtheme-tests
            litsnow-applicationicons-tests
            litsnow-tenbitwarning-tests
            litsnow-queueselector-tests
            litsnow-graphicsdevices-tests
            litsnow-consolelayout-tests
            litsnow-consolecontrols-tests
            litsnow-consolelaunch-tests
            litsnow-consolelaunchinput-tests
            litsnow-consoleactions-tests
            litsnow-macawdl-tests
            litsnow-controllericons-tests
            litsnow-streamtoasts-tests
            litsnow-waylandhdroutput-tests
            litsnow-flyhighpolicy-tests
            litsnow-frameinterpolator-tests
            litsnow-framegenerationbenchmark-tests
            litsnow-fsrupscaler-tests
            litsnow-localization-tests
            litsnow-qt-tests
            litsnow-coreclient-tests
            litsnow-streamvideo-tests
            litsnow-windowsmoveloop-tests
            litsnow-waylandpointer-tests
            litsnow-nativestreamruntime-tests
            litsnow-nativepresentation-tests
            litsnow-streampresentation-tests
            litsnow-streampresentationfeedback-tests
            litsnow-senderpacing-tests
            litsnow-nativeframegeneration-tests
            litsnow-embedded-orchestration-tests
            litsnow-singleinstance-tests
            litsnow-thumbnail-tests
            litsnow-controllerinput-tests
            litsnow-generichidinput-tests
            litsnow-controllernavigation-tests
            litsnow-controllersources-tests
            litsnow-controllermetadata-tests
            PROPERTIES WIN32_EXECUTABLE FALSE)

        # windeployqt follows the application graph and therefore does not copy
        # Qt6Test.dll. All unit-test runners share the application output
        # directory, so deploy the test runtime explicitly and make the runners
        # depend on it. This keeps a clean build directly runnable by CTest.
        add_custom_target(litsnow-qt-test-runtime ALL
            COMMAND ${CMAKE_COMMAND} -E make_directory
                "$<TARGET_FILE_DIR:litsnow-qt>"
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "$<TARGET_FILE:Qt6::Test>"
                "$<TARGET_FILE:Qt6::QuickTest>"
                "$<TARGET_FILE_DIR:litsnow-qt>/"
            COMMAND "${WINDEPLOYQT_EXECUTABLE}" ${LITSNOW_WINDEPLOYQT_ARGS}
                --quick --multimedia --network --test
                --dir "$<TARGET_FILE_DIR:litsnow-qt>"
                "$<TARGET_FILE:Qt6::Test>"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "$<TARGET_FILE:${LITSNOW_SDL3_RUNTIME_TARGET}>"
                "$<TARGET_FILE_DIR:litsnow-qt>"
            COMMAND "${CMAKE_COMMAND}" -E make_directory
                "$<TARGET_FILE_DIR:litsnow-qt>/platforms"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "$<TARGET_FILE:Qt6::QOffscreenIntegrationPlugin>"
                "$<TARGET_FILE_DIR:litsnow-qt>/platforms"
            COMMENT "Deploying the Qt Test runtime for CTest")
        if(TARGET litsnow-compiler-runtime)
            add_dependencies(litsnow-qt-test-runtime litsnow-compiler-runtime)
        endif()
        if(TARGET litsnow-msvc-runtime)
            add_dependencies(litsnow-qt-test-runtime litsnow-msvc-runtime)
        endif()
        foreach(test_target IN ITEMS
                litsnow-windowtheme-tests
                litsnow-applicationicons-tests
                litsnow-tenbitwarning-tests
                litsnow-graphicsdevices-tests
                litsnow-consolelayout-tests
                litsnow-consolecontrols-tests
                litsnow-consolelaunch-tests
                litsnow-consolelaunchinput-tests
                litsnow-consoleactions-tests
                litsnow-controllericons-tests
                litsnow-streamtoasts-tests
                litsnow-waylandhdroutput-tests
                litsnow-hdrcolor-tests
                litsnow-flyhighpolicy-tests
                litsnow-framegenerationbenchmark-tests
                litsnow-fsrupscaler-tests
                litsnow-localization-tests
                litsnow-qt-tests
                litsnow-coreclient-tests
                litsnow-streamvideo-tests
                litsnow-windowsmoveloop-tests
                litsnow-waylandpointer-tests
                litsnow-nativestreamruntime-tests
                litsnow-nativepresentation-tests
                litsnow-streampresentation-tests
                litsnow-streampresentationfeedback-tests
                litsnow-senderpacing-tests
                litsnow-nativeframegeneration-tests
                litsnow-embedded-orchestration-tests
                litsnow-singleinstance-tests
                litsnow-thumbnail-tests
                litsnow-controllerinput-tests
                litsnow-generichidinput-tests
                litsnow-controllernavigation-tests
                litsnow-controllersources-tests
                litsnow-controllermetadata-tests)
            add_dependencies(${test_target} litsnow-qt-test-runtime)
        endforeach()
    endif()

    foreach(route home library store theme-store controllers settings settings-account settings-streaming settings-video settings-video-dropdown settings-input settings-network settings-themes settings-advanced settings-advanced-dropdown game-detail game-detail-platform-dropdown sign-in joining inserting stream accounts profile-pin game-accounts persistent-storage media diagnostics updates feedback)
        add_test(NAME "qml-route-${route}"
                 COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                         --console --route "${route}" --reduced-motion)
        set_tests_properties("qml-route-${route}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
            TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
        )
    endforeach()
    foreach(surface desktop console)
        foreach(resume_state conflict unavailable resuming finished not-found)
            add_test(NAME "qml-session-resume-${surface}-${resume_state}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                    --${surface} --route inserting --reduced-motion
                    --smoke-width 960 --smoke-height 640 --smoke-session-resume ${resume_state})
            set_tests_properties("qml-session-resume-${surface}-${resume_state}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    foreach(persistence local-file memory-only migration-pending unavailable)
        add_test(NAME "qml-auth-persistence-${persistence}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                --desktop --route sign-in --reduced-motion --smoke-width 960 --smoke-height 640
                --smoke-auth-persistence ${persistence})
        set_tests_properties("qml-auth-persistence-${persistence}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    endforeach()
    foreach(surface desktop console)
        foreach(width 960 1440)
            add_test(NAME "qml-alliance-routing-${surface}-${width}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                    --${surface} --route sign-in --reduced-motion --smoke-width ${width} --smoke-height 900
                    --smoke-alliance-routing)
            set_tests_properties("qml-alliance-routing-${surface}-${width}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    foreach(motion_mode normal reduced)
        foreach(motion_window windowed fullscreen)
            set(launch_args --smoke-test --allow-multiple-instances --desktop --route library --smoke-session-launch)
            if(motion_mode STREQUAL "reduced")
                list(APPEND launch_args --reduced-motion)
            endif()
            if(motion_window STREQUAL "fullscreen")
                list(APPEND launch_args --smoke-motion-fullscreen)
            endif()
            add_test(NAME "qml-session-launch-${motion_mode}-${motion_window}" COMMAND litsnow-qt ${launch_args})
            set_tests_properties("qml-session-launch-${motion_mode}-${motion_window}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 20)
            if(LITSNOW_XVFB_RUN)
                add_test(NAME "qml-session-launch-video-${motion_mode}-${motion_window}"
                    COMMAND "${LITSNOW_XVFB_RUN}" -a "$<TARGET_FILE:litsnow-qt>"
                        ${launch_args} --smoke-session-launch-video)
                set_tests_properties("qml-session-launch-video-${motion_mode}-${motion_window}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=xcb" TIMEOUT 30)
            endif()
            set(motion_args --smoke-test --allow-multiple-instances --desktop --route home --smoke-paper-design --smoke-motion)
            if(motion_mode STREQUAL "reduced")
                list(APPEND motion_args --reduced-motion)
            endif()
            if(motion_window STREQUAL "fullscreen")
                list(APPEND motion_args --smoke-motion-fullscreen)
            endif()
            add_test(NAME "qml-motion-${motion_mode}-${motion_window}" COMMAND litsnow-qt ${motion_args})
            add_test(NAME "qml-sidebar-${motion_mode}-${motion_window}" COMMAND litsnow-qt ${motion_args} --smoke-sidebar)
            add_test(NAME "qml-settings-motion-${motion_mode}-${motion_window}" COMMAND litsnow-qt ${motion_args} --smoke-settings-motion)
            # This sequence deliberately exercises over four seconds of motion.
            math(EXPR settings_motion_timeout "${LITSNOW_QT_SMOKE_TIMEOUT} + 10")
            set_tests_properties("qml-settings-motion-${motion_mode}-${motion_window}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${settings_motion_timeout})
            set_tests_properties("qml-sidebar-${motion_mode}-${motion_window}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
            set_tests_properties("qml-motion-${motion_mode}-${motion_window}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()

    foreach(route home library store friends updates settings settings-account settings-streaming settings-input settings-network settings-themes settings-advanced game-detail stream)
        add_test(NAME "qml-desktop-route-${route}"
                 COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop --route "${route}" --reduced-motion)
        set_tests_properties("qml-desktop-route-${route}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
            TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
        )
    endforeach()
    foreach(route settings-streaming settings-audio settings-console settings-input settings-themes settings-account settings-network settings-advanced)
        foreach(size desktop compact)
            if(size STREQUAL "desktop")
                set(renew_width 1440)
                set(renew_height 900)
            else()
                set(renew_width 960)
                set(renew_height 640)
            endif()
            add_test(NAME "qml-renew-${route}-${size}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route "${route}" --smoke-paper-design --smoke-width ${renew_width}
                    --smoke-height ${renew_height} --reduced-motion)
            set_tests_properties("qml-renew-${route}-${size}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    add_test(NAME qml-renew-resolution-picker
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-streaming --smoke-paper-design --smoke-width 1440
            --smoke-height 900 --smoke-resolution-open --reduced-motion)
    set_tests_properties(qml-renew-resolution-picker PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    foreach(page stream network audio controls recording appearance console account about)
        foreach(size desktop compact scaled)
            set(settings_width 1440)
            set(settings_scale 1)
            if(size STREQUAL "compact")
                set(settings_width 960)
            elseif(size STREQUAL "scaled")
                set(settings_scale 1.25)
            endif()
            add_test(NAME "qml-settings-layout-${page}-${size}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route settings --smoke-paper-design --smoke-settings-page "${page}"
                    --smoke-width ${settings_width} --smoke-height 900
                    --smoke-settings-scale ${settings_scale} --smoke-settings-layout
                    --smoke-settings-advanced --reduced-motion)
            set_tests_properties("qml-settings-layout-${page}-${size}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    foreach(panel stats audio interface console shortcuts controllers subscription recording)
        foreach(size desktop compact)
            if(size STREQUAL "desktop")
                set(renew_width 1440)
                set(renew_height 900)
            else()
                set(renew_width 960)
                set(renew_height 640)
            endif()
            add_test(NAME "qml-renew-advanced-${panel}-${size}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route settings --smoke-paper-design --smoke-settings-panel "${panel}"
                    --smoke-width ${renew_width} --smoke-height ${renew_height} --reduced-motion)
            set_tests_properties("qml-renew-advanced-${panel}-${size}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    add_test(NAME qml-renew-network-picker
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-network --smoke-paper-design --smoke-choice-open --reduced-motion)
    add_test(NAME qml-renew-language-picker
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings-themes --smoke-paper-design --smoke-settings-panel interface --smoke-choice-open --reduced-motion)
    set_tests_properties(qml-renew-network-picker qml-renew-language-picker PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    foreach(route settings-network settings-advanced settings-updates settings-themes settings-input)
        add_test(NAME "qml-renew-actions-${route}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route "${route}" --smoke-paper-design --smoke-renew-settings-actions --reduced-motion)
        set_tests_properties("qml-renew-actions-${route}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    endforeach()
    add_test(NAME qml-renew-actions-stats
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
            --route settings --smoke-paper-design --smoke-settings-panel stats --smoke-renew-settings-actions --reduced-motion)
    set_tests_properties(qml-renew-actions-stats PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    foreach(overlay desktop-stream-menu desktop-stream-stats desktop-stream-stats-expanded desktop-stream-exit-confirm)
        add_test(NAME "qml-${overlay}"
                 COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                         --desktop --route stream --overlay "${overlay}" --reduced-motion)
        set_tests_properties("qml-${overlay}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
            TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
        )
    endforeach()
    foreach(surface desktop console)
        foreach(window_mode windowed fullscreen)
            foreach(chrome clear stats)
                set(idle_args --smoke-test --allow-multiple-instances --${surface}
                    --route stream --smoke-stream-idle-warning --reduced-motion)
                if(window_mode STREQUAL "fullscreen")
                    list(APPEND idle_args --smoke-idle-fullscreen)
                endif()
                if(chrome STREQUAL "stats")
                    list(APPEND idle_args --smoke-idle-stats)
                endif()
                add_test(NAME "qml-stream-idle-${surface}-${window_mode}-${chrome}"
                    COMMAND litsnow-qt ${idle_args})
                set_tests_properties("qml-stream-idle-${surface}-${window_mode}-${chrome}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
                set(text_input_args ${idle_args})
                list(REMOVE_ITEM text_input_args --smoke-stream-idle-warning)
                list(APPEND text_input_args --smoke-stream-text-input-error)
                add_test(NAME "qml-stream-text-input-${surface}-${window_mode}-${chrome}"
                    COMMAND litsnow-qt ${text_input_args})
                set_tests_properties("qml-stream-text-input-${surface}-${window_mode}-${chrome}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
            endforeach()
        endforeach()
        set(input_notice_mode --console)
        if(surface STREQUAL "desktop")
            set(input_notice_mode --desktop)
        endif()
        add_test(NAME "qml-${surface}-input-capture-error"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances ${input_notice_mode}
                --route stream --smoke-input-capture-error --reduced-motion)
        set_tests_properties("qml-${surface}-input-capture-error" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    endforeach()
    qt_add_resources(litsnow-qt "session-quit-acceptance"
        PREFIX "/acceptance" BASE tests FILES tests/SessionQuitAcceptance.qml)
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        find_package(Python3 COMPONENTS Interpreter REQUIRED)
        foreach(surface desktop console)
            foreach(mode windowed fullscreen)
                add_test(NAME "qml-requested-quit-${surface}-${mode}"
                    COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/tests/test_session_quit.py"
                        "$<TARGET_FILE:litsnow-qt>" ${surface} ${mode})
                set_tests_properties("qml-requested-quit-${surface}-${mode}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 45)
            endforeach()
        endforeach()
    endif()
    foreach(surface desktop console)
        foreach(mode windowed fullscreen)
            set(post_end_mode_args)
            if(mode STREQUAL "fullscreen")
                list(APPEND post_end_mode_args --fullscreen)
            endif()
            add_test(NAME "qml-post-end-close-${surface}-${mode}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                    --${surface} --route home --smoke-stream-exit --smoke-exit-post-end
                    ${post_end_mode_args} --reduced-motion)
            set_tests_properties("qml-post-end-close-${surface}-${mode}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
            foreach(route stream inserting home)
                add_test(NAME "qml-window-close-${surface}-${mode}-${route}"
                    COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                        --${surface} --route ${route} --smoke-stream-exit
                        --smoke-exit-window-close --smoke-exit-${mode} --reduced-motion)
                set_tests_properties("qml-window-close-${surface}-${mode}-${route}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
                if(mode STREQUAL "windowed")
                    add_test(NAME "qml-window-close-idle-opt-out-${surface}-${route}"
                        COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                            --${surface} --route ${route} --smoke-stream-exit
                            --smoke-exit-window-close --smoke-exit-idle-opt-out --reduced-motion)
                    set_tests_properties("qml-window-close-idle-opt-out-${surface}-${route}" PROPERTIES
                        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
                    add_test(NAME "qml-authorized-quit-${surface}-${route}"
                        COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                            --${surface} --route ${route} --smoke-stream-exit
                            --smoke-exit-window-close --smoke-exit-authorized-quit --reduced-motion)
                    set_tests_properties("qml-authorized-quit-${surface}-${route}" PROPERTIES
                        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
                endif()
            endforeach()
            foreach(key return enter tab-space)
                add_test(NAME "qml-stream-exit-${surface}-${mode}-${key}"
                    COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                        --${surface} --route stream --smoke-stream-exit
                        --smoke-exit-${key} --smoke-exit-${mode} --reduced-motion)
                set_tests_properties("qml-stream-exit-${surface}-${mode}-${key}" PROPERTIES
                    ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
            endforeach()
        endforeach()
    endforeach()
    foreach(mode windowed fullscreen)
        foreach(motion full reduced)
            set(console_motion_args)
            if(motion STREQUAL "reduced")
                list(APPEND console_motion_args --reduced-motion)
            endif()
            add_test(NAME "qml-console-session-${mode}-${motion}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --console
                    --route home --smoke-console-session --smoke-exit-${mode} ${console_motion_args})
            set_tests_properties("qml-console-session-${mode}-${motion}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 15)
        endforeach()
    endforeach()
    add_test(NAME qml-console-initial-warning
        COMMAND litsnow-qt --smoke-test --allow-multiple-instances --console --route home
            --overlay application-quit-confirm --smoke-initial-console-warning --reduced-motion)
    set_tests_properties(qml-console-initial-warning PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    foreach(surface desktop console)
        foreach(mode windowed maximized fullscreen)
            add_test(NAME "qml-session-fullscreen-${surface}-${mode}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                    --${surface} --route stream --smoke-session-fullscreen
                    --smoke-fullscreen-restore-${mode} --reduced-motion)
            set_tests_properties("qml-session-fullscreen-${surface}-${mode}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
        endforeach()
    endforeach()
    foreach(surface desktop console)
        add_test(NAME "qml-steam-launch-${surface}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --${surface} --route home
                --fullscreen --quit-after-session --smoke-steam-launch --reduced-motion)
        set_tests_properties("qml-steam-launch-${surface}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 10)
    endforeach()
    add_test(NAME qml-fullscreen-stream-stats-shortcut
             COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                     --desktop --route stream --smoke-fullscreen-stats-shortcut --reduced-motion)
    set_tests_properties(qml-fullscreen-stream-stats-shortcut PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 5
    )
    add_test(NAME qml-fullscreen-configured-stats-shortcut
             COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                     --desktop --route stream --smoke-fullscreen-stats-shortcut
                     --smoke-configured-stats-shortcut --reduced-motion)
    set_tests_properties(qml-fullscreen-configured-stats-shortcut PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT 5)
    add_test(NAME qml-console-mode-persistence-rollback
             COMMAND litsnow-qt
                     --smoke-test
                     --allow-multiple-instances
                     --core "$<TARGET_FILE:litsnow-fake-core>"
                     --smoke-console-persistence-rollback --desktop
                     --reduced-motion)
    set_tests_properties(qml-console-mode-persistence-rollback PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
    )
    foreach(notes_route updates settings-advanced)
        # Release notes moved from About & support to Settings › Updates; the
        # test identifiers stay stable.
        set(notes_target "${notes_route}")
        if(notes_route STREQUAL "settings-advanced")
            set(notes_target settings-updates)
        endif()
        foreach(notes_width 960 1600)
            add_test(NAME "qml-release-notes-${notes_route}-${notes_width}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances
                    --desktop --route ${notes_target} --smoke-release-notes
                    --smoke-width ${notes_width} --reduced-motion)
            set_tests_properties("qml-release-notes-${notes_route}-${notes_width}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    # Settings › Updates and the status-bar chip/panel for every updater state.
    foreach(update_surface uptodate available staged progress ready error confirm other)
        add_test(NAME "qml-desktop-updates-${update_surface}"
            COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                --route settings-updates --smoke-update-surface ${update_surface} --reduced-motion
                --screenshot ${CMAKE_CURRENT_BINARY_DIR}/desktop-updates-${update_surface}.png)
        set_tests_properties("qml-desktop-updates-${update_surface}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
    endforeach()
    foreach(update_surface available progress ready error)
        foreach(update_window windowed fullscreen)
            set(update_window_args)
            if(update_window STREQUAL "fullscreen")
                list(APPEND update_window_args --smoke-update-fullscreen)
            endif()
            add_test(NAME "qml-desktop-update-panel-${update_surface}-${update_window}"
                COMMAND litsnow-qt --smoke-test --allow-multiple-instances --desktop
                    --route home --smoke-update-surface ${update_surface} --smoke-update-panel --reduced-motion
                    ${update_window_args}
                    --screenshot ${CMAKE_CURRENT_BINARY_DIR}/desktop-update-panel-${update_surface}-${update_window}.png)
            set_tests_properties("qml-desktop-update-panel-${update_surface}-${update_window}" PROPERTIES
                ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT})
        endforeach()
    endforeach()
    add_test(NAME qml-streamer-event-contract
             COMMAND litsnow-qt
                     --smoke-test
                     --allow-multiple-instances
                     --core "$<TARGET_FILE:litsnow-fake-core>"
                     --smoke-streamer-event
                     --reduced-motion)
    set_tests_properties(qml-streamer-event-contract PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
    )
    foreach(overlay friends friend-actions quick-settings session-conflict session-report queue-ad guide-session guide-controls guide-media guide-shortcuts)
        add_test(NAME "qml-overlay-${overlay}"
                 COMMAND litsnow-qt --smoke-test --allow-multiple-instances --route home --overlay "${overlay}" --reduced-motion)
        set_tests_properties("qml-overlay-${overlay}" PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
            TIMEOUT ${LITSNOW_QT_SMOKE_TIMEOUT}
        )
    endforeach()
    add_test(NAME litsnow-performance-report-harness
             COMMAND litsnow-qt
                     --allow-multiple-instances
                     --performance-report "${CMAKE_BINARY_DIR}/performance-harness.json"
                     --performance-width 960
                     --performance-height 540
                     --performance-cycles 1
                     --performance-refresh-hz 30
                     --performance-label ci-harness)
    set_tests_properties(litsnow-performance-report-harness PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        RUN_SERIAL TRUE
        TIMEOUT 15
    )
    add_test(NAME litsnow-performance-relative-path-rejected
             COMMAND litsnow-qt
                     --allow-multiple-instances
                     --performance-report performance-report-must-be-absolute.json
                     --performance-width 960
                     --performance-height 540
                     --performance-cycles 1)
    set_tests_properties(litsnow-performance-relative-path-rejected PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        WILL_FAIL TRUE
        TIMEOUT 5
    )
    add_test(NAME litsnow-acceptance-verifier-help
             COMMAND "$<TARGET_FILE_DIR:litsnow-qt>/litsnow-acceptance-verify${LITSNOW_CORE_SUFFIX}"
                     --help)
    set_tests_properties(litsnow-acceptance-verifier-help PROPERTIES TIMEOUT 5)
endif()
