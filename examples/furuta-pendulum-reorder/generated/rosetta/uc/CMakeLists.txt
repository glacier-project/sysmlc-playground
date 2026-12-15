cmake_minimum_required(VERSION 3.20)
project(furutaSystem LANGUAGES C)

if(NOT DEFINED ENV{REACTOR_UC_PATH})
  message(FATAL_ERROR "set REACTOR_UC_PATH to a reactor-uc checkout")
endif()
set(SYSMLC_LFC "$ENV{REACTOR_UC_PATH}/ulf/build/install/lf-cli/bin/lfc")

# reactor-uc's compiler writes its own CMakeLists.txt (runtime, micromode and
# logging wiring) into src-gen/furutaSystem; run it again when the program changes.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/furutaSystem.ulf")
execute_process(
  COMMAND "${SYSMLC_LFC}" -n "${CMAKE_CURRENT_SOURCE_DIR}/furutaSystem.ulf"
  WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
  RESULT_VARIABLE SYSMLC_LFC_RESULT)
if(NOT SYSMLC_LFC_RESULT EQUAL 0)
  message(FATAL_ERROR "lfc -n failed on furutaSystem.ulf (${SYSMLC_LFC_RESULT})")
endif()

add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/src-gen/furutaSystem" lf)
target_link_libraries(furutaSystem PRIVATE m)
target_sources(furutaSystem PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/furuta_physics.c"
)
set_target_properties(furutaSystem PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/bin")
