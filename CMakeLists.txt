cmake_minimum_required(VERSION 3.20)

# Top-level build for the sample code of "The Art of 64-Bit Assembly".
#
# The examples live in one directory per assembler flavour.  Each
# directory is a self-contained CMake subproject that builds every
# stand-alone program and registers a CTest test for it:
#
#   AoA1Linux     Linux/Gas, built with gcc on Linux
#   Aoa1WinNASM   Windows/NASM, built with nasm + MSVC on Windows
#
# The MASM tree (ArtOfAsmV1) is driven by its own book makefiles; see
# .github/workflows/artofasm-v1.yml.
#
# Usage:
#   cmake -S . -B build            # picks the tree for this platform
#   cmake --build build
#   ctest --test-dir build --output-on-failure
#
# Set -DAOA_TREE=AoA1Linux (or Aoa1WinNASM) to build a specific tree
# explicitly, for example when cross-checking the NASM sources from a
# Windows machine.

project(TheArtof64BitAssembly LANGUAGES C CXX)

enable_testing()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(CMAKE_BUILD_TYPE STREQUAL "")
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

set(AOA_RUNNER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/cmake/RunSample.cmake")

# The sample trees carry their own prebuilt include files; copy them next
# to the object files so that '.include "regs.inc"' and
# '%include "aoa15lib.inc"' resolve without extra search paths.
function(aoa_copy_include_files target_dir)
  file(GLOB includes "${CMAKE_CURRENT_SOURCE_DIR}/*.inc")
  if(includes)
    file(COPY ${includes} DESTINATION "${target_dir}")
  endif()
endfunction()

if(DEFINED AOA_TREE)
  if(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/${AOA_TREE}/CMakeLists.txt")
    message(FATAL_ERROR "AOA_TREE=${AOA_TREE} is not a sample tree of this repository")
  endif()
  message(STATUS "Building sample tree: ${AOA_TREE}")
  add_subdirectory(${AOA_TREE})
elseif(WIN32)
  add_subdirectory(Aoa1WinNASM)
elseif(UNIX)
  add_subdirectory(AoA1Linux)
else()
  message(STATUS "No sample tree for this platform; set AOA_TREE to build one anyway")
endif()