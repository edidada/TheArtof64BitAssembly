# Run one sample program as a CTest test.
#
# Required:
#   PROGRAM        executable to run
# Optional:
#   INPUT          file connected to the program's standard input
#   EXPECT_BANNER  when ON, the output must contain the c.cpp driver
#                  banner ("... terminated" or the exception message)
#   LABEL          label shown in failure messages
#
# A non-zero exit status, a timeout, or a missing banner fails the test
# and the captured output is printed so the CI log shows what happened.

if(NOT DEFINED PROGRAM)
  message(FATAL_ERROR "RunSample.cmake: PROGRAM is not set")
endif()

if(NOT DEFINED INPUT OR INPUT STREQUAL "")
  set(INPUT "")
endif()

set(run_args COMMAND "${PROGRAM}")
if(NOT INPUT STREQUAL "")
  list(APPEND run_args INPUT_FILE "${INPUT}")
endif()

execute_process(
  ${run_args}
  OUTPUT_VARIABLE sample_out
  ERROR_VARIABLE sample_err
  RESULT_VARIABLE sample_rc
  TIMEOUT 30)

if(NOT sample_rc MATCHES "^0$")
  message(FATAL_ERROR
    "sample ${LABEL} failed (result: ${sample_rc})\n"
    "--- stdout ---\n${sample_out}\n--- stderr ---\n${sample_err}")
endif()

if(EXPECT_BANNER)
  if(NOT sample_out MATCHES "terminated"
     AND NOT sample_out MATCHES "Exception occurred during program execution")
    message(FATAL_ERROR
      "sample ${LABEL} did not print the driver banner\n"
      "--- stdout ---\n${sample_out}\n--- stderr ---\n${sample_err}")
  endif()
endif()