cmake_minimum_required(VERSION 3.16)
list(APPEND EXTRA_COMPONENT_DIRS
    "${CMAKE_CURRENT_LIST_DIR}/../vendor"
    "${CMAKE_CURRENT_LIST_DIR}/../components"
)
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(wasmz_esp32s3)
