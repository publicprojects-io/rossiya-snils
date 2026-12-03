# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(rossiya_snils LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(rossiya_snils STATIC src/rossiya_snils.c)
target_include_directories(rossiya_snils PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(rossiya_snils PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_rossiya_snils tests/test_rossiya_snils.c)
  target_link_libraries(test_rossiya_snils PRIVATE rossiya_snils)
  if(NOT MSVC)
    target_compile_options(test_rossiya_snils PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_rossiya_snils COMMAND test_rossiya_snils)
endif()
