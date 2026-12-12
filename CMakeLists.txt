cmake_minimum_required(VERSION 3.20)

# "The Art of 64-Bit Assembly" sample programs.
#
# Each edition lives in its own source tree and provides its own
# CMakeLists.txt.  This top-level file only wires them together:
#
#   cmake -S . -B build -G Ninja
#   cmake --build build
#
project(TheArtof64BitAssembly LANGUAGES CXX)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

add_subdirectory(ArtOfAsmV1)
