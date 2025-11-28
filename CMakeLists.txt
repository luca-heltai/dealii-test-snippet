# Set the name of the project and target:
SET(TARGET "snippet")

SET(TARGET_SRC
  ${TARGET}.cc
  )

CMAKE_MINIMUM_REQUIRED(VERSION 3.23)

FIND_PACKAGE(deal.II 9.5.0 QUIET
  HINTS ${deal.II_DIR} ${DEAL_II_DIR} ../ ../../ $ENV{DEAL_II_DIR}
  )
IF(NOT ${deal.II_FOUND})
  MESSAGE(FATAL_ERROR "\n"
    "*** Could not locate a (sufficiently recent) version of deal.II. ***\n\n"
    "You may want to either pass a flag -DDEAL_II_DIR=/path/to/deal.II to cmake\n"
    "or set an environment variable \"DEAL_II_DIR\" that contains this path."
    )
ENDIF()

DEAL_II_INITIALIZE_CACHED_VARIABLES()
PROJECT(${TARGET})
IF(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/snippet.cc")
  MESSAGE(FATAL_ERROR "snippet.cc is missing. Run scripts/copy_test.sh or scripts/work_on_test.sh first.")
ENDIF()
GET_FILENAME_COMPONENT(SNIPPET_REALPATH "${CMAKE_CURRENT_SOURCE_DIR}/snippet.cc" REALPATH)
GET_FILENAME_COMPONENT(SNIPPET_DIR "${SNIPPET_REALPATH}" DIRECTORY)
INCLUDE_DIRECTORIES("${SNIPPET_DIR}")
ADD_DEFINITIONS(-DSOURCE_DIR="${SNIPPET_DIR}/")

DEAL_II_INVOKE_AUTOPILOT()

# Warn if the chosen deal.II build directory does not match the snippet's source tree.
SET(SNIPPET_ROOT "")
IF(SNIPPET_DIR MATCHES "/tests/")
  STRING(REGEX REPLACE "/tests/.*" "" SNIPPET_ROOT "${SNIPPET_DIR}")
ENDIF()

SET(DEAL_II_DIR_REALPATH "")
IF(DEFINED DEAL_II_DIR)
  GET_FILENAME_COMPONENT(DEAL_II_DIR_REALPATH "${DEAL_II_DIR}" REALPATH)
ELSEIF(DEFINED deal.II_DIR)
  GET_FILENAME_COMPONENT(DEAL_II_DIR_REALPATH "${deal.II_DIR}" REALPATH)
ENDIF()

SET(DEAL_II_SNIPPET_POS -1)
IF(SNIPPET_ROOT AND DEAL_II_DIR_REALPATH)
  STRING(FIND "${DEAL_II_DIR_REALPATH}" "${SNIPPET_ROOT}" DEAL_II_SNIPPET_POS)
ENDIF()

IF(SNIPPET_ROOT AND DEAL_II_DIR_REALPATH AND NOT DEAL_II_SNIPPET_POS EQUAL 0)
  MESSAGE(WARNING "deal.II directory (${DEAL_II_DIR_REALPATH}) does not match snippet source tree (${SNIPPET_DIR}). Typically use /path/to/dealii-source/build with snippets from /path/to/dealii-source/tests/...")
ENDIF()

IF(SNIPPET_ROOT AND EXISTS "${SNIPPET_ROOT}/.clang-format")
  MESSAGE(STATUS "Copying .clang-format from ${SNIPPET_ROOT} to ${CMAKE_CURRENT_SOURCE_DIR}")
  FILE(COPY "${SNIPPET_ROOT}/.clang-format" DESTINATION "${CMAKE_CURRENT_SOURCE_DIR}")
ENDIF()
