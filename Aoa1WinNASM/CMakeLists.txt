# Windows/NASM sample tree.
#
# Every *.asm file that defines both asmMain and getTitle is a stand-alone
# program: nasm assembles it as a win64 object and cl links it with the
# book's c.cpp driver.  Fragments and the file the author left in MASM
# syntax are skipped, exactly as in ci/nasm.ps1.
#
# The programs listed in ci/known-faults.txt and ci/benchmarks.txt are
# built but not run; the comments in those files give the reason.

set(CMAKE_ASM_NASM_OBJECT_FORMAT win64)
enable_language(ASM_NASM)

aoa_copy_include_files("${CMAKE_CURRENT_BINARY_DIR}")

file(TO_CMAKE_PATH "${CMAKE_CURRENT_SOURCE_DIR}" aoa_nasm_incdir)
set(CMAKE_ASM_NASM_FLAGS "${CMAKE_ASM_NASM_FLAGS} -I\"${aoa_nasm_incdir}\"")

# listing9-7a is a MASM listing that was left in the NASM folder;
# listing4-4 dereferences an uninitialised pointer on purpose.
set(aoa_nasm_skip listing9-7a listing4-4)

# Run exceptions shared with the MASM edition, plus one CMake-only case:
# listing5-11 calls GetStdHandle with RSP 8 bytes off the 16-byte boundary
# (sub rsp,40 after push rbp); the scripted build gets away with it, the
# Release build used here faults inside the API.
set(aoa_nasm_run_skip "")
foreach(list_file known-faults.txt benchmarks.txt)
  if(EXISTS "${CMAKE_SOURCE_DIR}/ci/${list_file}")
    file(STRINGS "${CMAKE_SOURCE_DIR}/ci/${list_file}" lines)
    foreach(line IN LISTS lines)
      string(STRIP "${line}" line)
      if(line STREQUAL "" OR line MATCHES "^#")
        continue()
      endif()
      list(APPEND aoa_nasm_run_skip "${line}")
    endforeach()
  endif()
endforeach()

list(APPEND aoa_nasm_run_skip listing5-11)

# c.cpp is compiled once into an object library; the objects are added to
# every executable so that the CRT startup code and main are linked.
add_library(aoa_driver OBJECT c.cpp)
target_compile_options(aoa_driver PRIVATE /EHa /utf-8)

file(GLOB nasm_sources CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*.asm")

set(nasm_programs 0)
set(nasm_tests 0)

foreach(src IN LISTS nasm_sources)
  get_filename_component(name "${src}" NAME_WE)
  if(name IN_LIST aoa_nasm_skip)
    continue()
  endif()

  file(READ "${src}" source_text)
  if(NOT source_text MATCHES "asmMain" OR NOT source_text MATCHES "getTitle")
    continue()
  endif()

  add_executable(${name} "${src}" $<TARGET_OBJECTS:aoa_driver>)
  target_link_options(${name} PRIVATE /LARGEADDRESSAWARE:NO)
  set_target_properties(${name} PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
  math(EXPR nasm_programs "${nasm_programs} + 1")

  if(name IN_LIST aoa_nasm_run_skip)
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
    LABELS "nasm")
  math(EXPR nasm_tests "${nasm_tests} + 1")
endforeach()

message(STATUS "NASM samples: ${nasm_programs} programs, ${nasm_tests} tests")