cmake_minimum_required(VERSION 3.20)
project(graph_example LANGUAGES CXX)
add_executable(graph_example main.cpp)
target_compile_features(graph_example PRIVATE cxx_std_17)
