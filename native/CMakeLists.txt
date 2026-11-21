cmake_minimum_required(VERSION 3.20)
project(ChessRAPolicy LANGUAGES CXX)
add_library(chessra_core core/policy.cpp)
target_include_directories(chessra_core PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/core)
target_compile_features(chessra_core PUBLIC cxx_std_17)
target_compile_options(chessra_core PRIVATE -Wall -Wextra -Wpedantic -fno-fast-math -ffp-contract=off)
set_target_properties(chessra_core PROPERTIES POSITION_INDEPENDENT_CODE ON)
add_executable(chessra_runner tests/runner.cpp)
target_link_libraries(chessra_runner PRIVATE chessra_core)
enable_testing()
find_package(Python3 REQUIRED COMPONENTS Interpreter)
add_test(NAME frozen_reference COMMAND ${Python3_EXECUTABLE} -B
  ${CMAKE_CURRENT_SOURCE_DIR}/tools/replay_fixtures.py --runner $<TARGET_FILE:chessra_runner>)
add_test(NAME differential_depth2 COMMAND ${Python3_EXECUTABLE} -B
  ${CMAKE_CURRENT_SOURCE_DIR}/tools/differential.py --runner $<TARGET_FILE:chessra_runner>
  --depth 2 --output ${CMAKE_BINARY_DIR}/differential.json)
add_test(NAME numeric_fidelity COMMAND ${Python3_EXECUTABLE} -B
  ${CMAKE_CURRENT_SOURCE_DIR}/tools/numeric_check.py --runner $<TARGET_FILE:chessra_runner>)
add_test(NAME adapter_dump_oracle COMMAND ${Python3_EXECUTABLE} -B
  ${CMAKE_CURRENT_SOURCE_DIR}/tools/verify_frozen.py
  ${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures/all_decisions_sum_d2_g100000.input
  --runner $<TARGET_FILE:chessra_runner>)
add_executable(chessra_target_tests tests/target_candidates.cpp)
target_link_libraries(chessra_target_tests PRIVATE chessra_core)
add_test(NAME target_candidates COMMAND chessra_target_tests)
