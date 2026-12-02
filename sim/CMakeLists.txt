cmake_minimum_required(VERSION 3.16)
project(wasmz_lvgl_sim C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

find_package(PkgConfig REQUIRED)
pkg_check_modules(SDL2 REQUIRED sdl2)

set(RUNTIME_ROOT "${CMAKE_CURRENT_LIST_DIR}/..")
set(WASMKIT_DIR "${RUNTIME_ROOT}/components/wasmkit")
if(EXISTS "${RUNTIME_ROOT}/third_party/wasmz/lib/libwasmz.a")
    set(WASMZ_INC_DIR "${RUNTIME_ROOT}/third_party/wasmz/include")
    set(WASMZ_LIB_DIR "${RUNTIME_ROOT}/third_party/wasmz/lib")
else()
    set(WASMZ_INC_DIR "${RUNTIME_ROOT}/../wasmz/include")
    set(WASMZ_LIB_DIR "${RUNTIME_ROOT}/../wasmz/zig-out/lib")
endif()

add_compile_definitions(LV_CONF_INCLUDE_SIMPLE)
include_directories(
    "${RUNTIME_ROOT}/vendor"
    "${RUNTIME_ROOT}/vendor/lvgl"
    "${WASMZ_INC_DIR}"
    "${WASMKIT_DIR}/include"
    ${SDL2_INCLUDE_DIRS}
)

add_subdirectory("${RUNTIME_ROOT}/vendor/lvgl" lvgl_build)
target_include_directories(lvgl PUBLIC ${SDL2_INCLUDE_DIRS})

add_executable(wasmz-lvgl-sim
    main.c
    "${WASMKIT_DIR}/src/mod_lvgl.c"
)

find_library(WASMZ_LIB NAMES wasmz PATHS "${WASMZ_LIB_DIR}" NO_DEFAULT_PATH REQUIRED)

target_link_libraries(wasmz-lvgl-sim PRIVATE
    lvgl
    ${WASMZ_LIB}
    ${SDL2_LIBRARIES}
    pthread
)
target_link_directories(wasmz-lvgl-sim PRIVATE ${SDL2_LIBRARY_DIRS})
set_target_properties(wasmz-lvgl-sim PROPERTIES
    BUILD_RPATH "${WASMZ_LIB_DIR}"
)
