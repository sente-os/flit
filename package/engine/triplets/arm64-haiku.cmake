# vcpkg's target for Haiku on arm64. vcpkg has no name for Haiku, so one is
# given to its manifests and ports here: "haiku", and VCPKG_TARGET_IS_HAIKU.
set(VCPKG_CMAKE_SYSTEM_NAME Haiku)
set(VCPKG_TARGET_ARCHITECTURE arm64)
set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_BUILD_TYPE release)
set(VCPKG_TARGET_IS_HAIKU ON)
set(VCPKG_DEP_INFO_OVERRIDE_VARS haiku)
set(VCPKG_CHAINLOAD_TOOLCHAIN_FILE "${CMAKE_CURRENT_LIST_DIR}/../haiku.cmake")
set(VCPKG_MAKE_BUILD_TRIPLET --host=aarch64-unknown-haiku)
set(VCPKG_C_FLAGS "-D_DEFAULT_SOURCE")
set(VCPKG_CXX_FLAGS "-D_DEFAULT_SOURCE")
# As in Ladybird's own releases, what is under the LGPL is linked dynamically,
# as its licence asks, and so is ICU, whose data every process needs.
set(flit_ladybird "${CMAKE_CURRENT_LIST_DIR}/../../../out/edit/ladybird/Meta/CMake")
foreach(flit_list lgpl-libraries.txt dynamic-libraries.txt)
    file(STRINGS "${flit_ladybird}/${flit_list}" flit_ports REGEX "^[^#]")
    if(PORT IN_LIST flit_ports)
        set(VCPKG_LIBRARY_LINKAGE dynamic)
    endif()
endforeach()
# What else the compiler is given: a change to it builds every port again.
set(VCPKG_HASH_ADDITIONAL_FILES "${CMAKE_CURRENT_LIST_DIR}/../clang-arm64.cfg" "${CMAKE_CURRENT_LIST_DIR}/../once.cpp")
