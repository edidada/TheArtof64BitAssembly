# Build the complete sample programs of "The Art of 64-Bit Assembly"
# (Windows/MASM edition, source tree: ArtOfAsmV1).
#
# Two kinds of programs are built, mirroring ci/masm.ps1:
#   * multi-module programs described by the book's own .mak files.
#     The object lists are mirrored in ci/masm-programs.json, which is
#     reused here so CMake and the CI script cannot drift apart;
#   * single-module programs that link against the book's c.cpp driver.
#     A sample qualifies when it defines asmMain and getTitle.
#
# Fragments, include files and MASM32-SDK demos are not built.
#
# Requires the MASM toolchain (ml64) and MSVC (cl) on the PATH, for
# example from a "x64 Native Tools Command Prompt for VS".

enable_language(ASM_MASM)

set(CMAKE_ASM_MASM_FLAGS "${CMAKE_ASM_MASM_FLAGS} /Cp")

# Define one executable.  Sources may be .asm (assembled with ml64) and
# .cpp (compiled with cl); every program links the book's c.cpp unless
# its entry point is defined directly.
function(aoa_add_program target)
    add_executable(${target} ${ARGN})
    foreach(_src ${ARGN})
        if(_src MATCHES "\\.asm$")
            set_source_files_properties("${_src}" PROPERTIES LANGUAGE ASM_MASM)
        endif()
    endforeach()
    target_include_directories(${target} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
    target_link_directories(${target} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
    target_compile_options(${target} PRIVATE
        $<$<COMPILE_LANGUAGE:ASM_MASM>:/Cp>
        $<$<COMPILE_LANGUAGE:CXX>:/utf-8>
        $<$<COMPILE_LANGUAGE:CXX>:/EHa>)
    target_link_options(${target} PRIVATE /LARGEADDRESSAWARE:NO)
endfunction()

# ---------------------------------------------------------------------------
# Multi-module programs (object lists from ci/masm-programs.json).
# ---------------------------------------------------------------------------
set(_json_file "${CMAKE_CURRENT_SOURCE_DIR}/../ci/masm-programs.json")
file(READ "${_json_file}" _json)
string(JSON _multi_count LENGTH "${_json}")

math(EXPR _multi_last "${_multi_count} - 1")
set(_multi_names "")
foreach(_i RANGE ${_multi_last})
    string(JSON _name GET "${_json}" ${_i} name)
    list(APPEND _multi_names "${_name}")
    string(JSON _objs GET "${_json}" ${_i} objs)
    string(JSON _obj_count LENGTH "${_objs}")

    set(_sources "")
    math(EXPR _obj_last "${_obj_count} - 1")
    foreach(_j RANGE ${_obj_last})
        string(JSON _obj GET "${_objs}" ${_j})
        string(REGEX REPLACE "\\.obj$" ".asm" _src "${_obj}")
        list(APPEND _sources "${_src}")
    endforeach()

    # listing16-4 has no c.cpp driver: it defines asmMain itself, and the
    # target is linked with link.exe because it has no C++ sources.
    unset(_entry_err)
    string(JSON _entry ERROR_VARIABLE _entry_err GET "${_json}" ${_i} entry)
    if(_entry_err)
        aoa_add_program(${_name} ${_sources} c.cpp)
    else()
        aoa_add_program(${_name} ${_sources})
        set_target_properties(${_name} PROPERTIES LINKER_LANGUAGE CXX)
        target_link_options(${_name} PRIVATE /SUBSYSTEM:CONSOLE "/ENTRY:${_entry}")
    endif()
endforeach()

# ---------------------------------------------------------------------------
# Single-module programs that use the c.cpp driver.
# ---------------------------------------------------------------------------
# listing16-2/16-3 include the MASM32 SDK, which is not part of this tree;
# listing4-4 dereferences an uninitialised pointer on purpose.
set(_skip listing16-2 listing16-3 listing4-4)

file(GLOB _asm_files CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*.asm")
foreach(_file ${_asm_files})
    get_filename_component(_name "${_file}" NAME_WE)
    if(_name IN_LIST _multi_names OR _name IN_LIST _skip)
        continue()
    endif()

    file(READ "${_file}" _text)
    if(NOT _text MATCHES "asmMain")
        continue()
    endif()
    string(TOLOWER "${_text}" _text_lower)
    if(NOT (_text_lower MATCHES "[ \t]+gettitle[ \t]+proc"
         OR _text_lower MATCHES "gettitle\\.inc"
         OR _text_lower MATCHES "public[ \t]+gettitle"))
        continue()
    endif()

    aoa_add_program(${_name} ${_name}.asm c.cpp)
endforeach()
