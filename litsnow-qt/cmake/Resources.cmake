include("${CMAKE_CURRENT_LIST_DIR}/ApplicationIcons.cmake")

file(GLOB LITSNOW_LOCALE_FILES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/../locales/*.json")
foreach(LITSNOW_LOCALE_FILE IN LISTS LITSNOW_LOCALE_FILES)
    get_filename_component(LITSNOW_LOCALE_NAME "${LITSNOW_LOCALE_FILE}" NAME)
    set_source_files_properties("${LITSNOW_LOCALE_FILE}" PROPERTIES
        QT_RESOURCE_ALIAS "${LITSNOW_LOCALE_NAME}")
endforeach()
qt_add_resources(litsnow-qt "litsnow-locales"
    PREFIX "/locales"
    FILES ${LITSNOW_LOCALE_FILES}
)

set(LITSNOW_STREAM_SHADERS
    shaders/streamvideo.vert shaders/streamvideo.frag
    shaders/hdroutput.frag
    shaders/framegen.vert shaders/framegen_copy.frag shaders/framegen_cut.frag
    shaders/framegen_motion.frag shaders/framegen_reduce.frag shaders/framegen_synthesize.frag)
qt_add_shaders(litsnow-qt "litsnow-stream-shaders"
    PREFIX "/litsnow/shaders"
    BASE "shaders"
    FILES ${LITSNOW_STREAM_SHADERS}
)
function(litsnow_add_fsr_shaders target)
    qt_add_shaders(${target} "${target}-fsr-shaders"
        PREFIX "/litsnow/shaders" BASE "shaders"
        GLSL "440,410,310es" HLSL 50 MSL 12
        FILES shaders/fsr_easu.frag shaders/fsr_rcas.frag)
endfunction()
litsnow_add_fsr_shaders(litsnow-qt)
set(LITSNOW_CHROME_SHADERS shaders/hdrchrome.vert shaders/hdrchrome.frag)
qt_add_shaders(litsnow-qt "litsnow-chrome-shaders"
    BATCHABLE PREFIX "/litsnow/shaders" BASE "shaders" FILES ${LITSNOW_CHROME_SHADERS})
