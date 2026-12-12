# Linux/Gas sample tree.
#
# Every *.s file that defines both asmMain and getTitle is a stand-alone
# program linked against the book's c.cpp driver.  Four programs are
# complete programs on their own (no C runtime, only system calls) and
# are linked with -nostdlib.
#
# Fragments, chapter overview text and the files the author left in MASM
# syntax are skipped, exactly as in ci/linux.sh.

enable_language(ASM)

aoa_copy_include_files("${CMAKE_CURRENT_BINARY_DIR}")

# Files that are not stand-alone Gas programs:
#   listing3-0, listing6-0, listing7-0  - chapter overview text
#   listing4-1, listing4-4              - left in MASM syntax
#   listing5-3                          - left in MASM syntax
set(aoa_gas_skip listing3-0 listing4-1 listing4-4 listing5-3 listing6-0 listing7-0)

# Built, but the INT64_MIN edge case at the end of the demo aborts on the
# current glibc, so it is not run.
set(aoa_gas_run_skip listing9-14)

# Programs that do not use the C++ driver.
set(aoa_gas_standalone hw listing1-1 listing16-1 listing16-4)

# c.cpp is compiled once into an object library; the objects are added to
# every executable so that the C++ runtime is linked as usual.
add_library(aoa_driver OBJECT c.cpp)
target_compile_options(aoa_driver PRIVATE -fno-pie)
set_target_properties(aoa_driver PROPERTIES POSITION_INDEPENDENT_CODE OFF)

file(GLOB gas_sources CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*.s")

set(gas_programs 0)
set(gas_tests 0)

foreach(src IN LISTS gas_sources)
  get_filename_component(name "${src}" NAME_WE)
  if(name IN_LIST aoa_gas_skip)
    continue()
  endif()

  if(name IN_LIST aoa_gas_standalone)
    add_executable(${name} "${src}")
    target_link_options(${name} PRIVATE -nostdlib -no-pie)
    set_target_properties(${name} PROPERTIES
      RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
    math(EXPR gas_programs "${gas_programs} + 1")

    add_test(NAME ${name}
      COMMAND ${CMAKE_COMMAND}
        "-DPROGRAM=$<TARGET_FILE:${name}>"
        "-DINPUT=${CMAKE_SOURCE_DIR}/ci/input.txt"
        "-DLABEL=${name}"
        -P "${AOA_RUNNER_SCRIPT}")
    set_tests_properties(${name} PROPERTIES
      WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
      TIMEOUT 60
      LABELS "gas")
    math(EXPR gas_tests "${gas_tests} + 1")
    continue()
  endif()

  file(READ "${src}" source_text)
  if(NOT source_text MATCHES "asmMain" OR NOT source_text MATCHES "getTitle")
    continue()
  endif()

  add_executable(${name} "${src}" $<TARGET_OBJECTS:aoa_driver>)
  target_compile_options(${name} PRIVATE -fno-pie)
  target_link_options(${name} PRIVATE -no-pie)
  set_target_properties(${name} PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
  math(EXPR gas_programs "${gas_programs} + 1")

  if(name IN_LIST aoa_gas_run_skip)
    continue()
  endif()

  set(stdin "${CMAKE_SOURCE_DIR}/ci/input.txt")
  if(EXISTS "${CMAKE_SOURCE_DIR}/ci/inputs/${name}.txt")
    set(stdin "${CMAKE_SOURCE_DIR}/ci/inputs/${name}.txt")
  endif()

  add_test(NAME ${name}
    COMMAND ${CMAKE_COMMAND}
      "-DPROGRAM=$<TARGET_FILE:${name}>"
      "-DINPUT=${stdin}"
      "-DEXPECT_BANNER=ON"
      "-DLABEL=${name}"
      -P "${AOA_RUNNER_SCRIPT}")
  set_tests_properties(${name} PROPERTIES
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    TIMEOUT 60
    LABELS "gas")
  math(EXPR gas_tests "${gas_tests} + 1")
endforeach()

message(STATUS "Gas samples: ${gas_programs} programs, ${gas_tests} tests")