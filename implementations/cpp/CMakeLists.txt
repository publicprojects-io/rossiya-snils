cmake_minimum_required(VERSION 3.16)

project(rossiya_snils
  VERSION 0.1.1
  DESCRIPTION "Validate the Individual Insurance Account Number (SNILS) of Russia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/rossiya-snils/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::rossiya_snils to get the include path and C++17.
add_library(rossiya_snils INTERFACE)
add_library(publicprojects::rossiya_snils ALIAS rossiya_snils)
target_include_directories(rossiya_snils INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(rossiya_snils INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(rossiya_snils CONFIG REQUIRED) provides publicprojects::rossiya_snils.
install(TARGETS rossiya_snils EXPORT rossiya_snils-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT rossiya_snils-targets
  FILE rossiya_snilsConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/rossiya_snils)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_rossiya_snils tests/test_rossiya_snils.cpp tests/second_unit.cpp)
    target_link_libraries(test_rossiya_snils PRIVATE publicprojects::rossiya_snils)
    set_target_properties(test_rossiya_snils PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_rossiya_snils PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_rossiya_snils PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_rossiya_snils COMMAND test_rossiya_snils)
  endif()
endif()
