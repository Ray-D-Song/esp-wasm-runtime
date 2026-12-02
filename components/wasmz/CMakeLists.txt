set(RUNTIME_ROOT "${CMAKE_CURRENT_LIST_DIR}/../..")
set(WASMZ_THIRD_PARTY "${RUNTIME_ROOT}/third_party/wasmz")
if(EXISTS "${WASMZ_THIRD_PARTY}/src/wasmz.c")
    set(WASMZ_OUT_DIR "${WASMZ_THIRD_PARTY}")
else()
    set(WASMZ_OUT_DIR "${RUNTIME_ROOT}/../wasmz/zig-out/esp32s3")
endif()
set(WASMZ_C_SRC "${WASMZ_OUT_DIR}/src/wasmz.c")
set(WASMZ_INC_DIR "${WASMZ_OUT_DIR}/include")

if(NOT EXISTS "${WASMZ_C_SRC}")
    message(FATAL_ERROR "Missing ${WASMZ_C_SRC}. Run `./scripts/sync-wasmz.sh` from the repo root first.")
endif()

idf_component_register(
    SRCS "${WASMZ_C_SRC}" "wasmz_shim.c"
    INCLUDE_DIRS "${WASMZ_INC_DIR}"
    REQUIRES newlib
)

set_source_files_properties("${WASMZ_C_SRC}" PROPERTIES
    COMPILE_OPTIONS "-Os;-mlongcalls;-w"
)

target_compile_options(${COMPONENT_LIB} PRIVATE
    -Os
    -mlongcalls
)

target_link_libraries(${COMPONENT_LIB} INTERFACE m)
