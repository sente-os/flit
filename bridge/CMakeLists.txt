# Flit's bridge to the engine, built with the engine, whose libraries it uses.
set(ipc "${LADYBIRD_SOURCE_DIR}/Services/Hub/HubClient.ipc")
add_custom_command(
    OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/Unheard.h"
    COMMAND "${Python3_EXECUTABLE}" "${CMAKE_CURRENT_SOURCE_DIR}/unheard.py" "${ipc}" "${CMAKE_CURRENT_BINARY_DIR}/Unheard.h"
    DEPENDS unheard.py "${ipc}"
    VERBATIM
)
add_executable(flit-bridge main.cpp clipboard.cpp "${CMAKE_CURRENT_BINARY_DIR}/Unheard.h")
set_target_properties(flit-bridge PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/${IN_BUILD_PREFIX}${CMAKE_INSTALL_LIBEXECDIR}")
target_include_directories(flit-bridge PRIVATE "${CMAKE_CURRENT_BINARY_DIR}" "${LADYBIRD_SOURCE_DIR}/Services" "${CMAKE_BINARY_DIR}/Services")
target_link_libraries(flit-bridge PRIVATE hubipc AK LibCore LibGfx LibHTTP LibIPC LibMain LibThreading LibURL LibWebView OpenSSL::Crypto OpenSSL::SSL be)
