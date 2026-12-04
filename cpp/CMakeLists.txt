cmake_minimum_required(VERSION 3.28)

project(cpp-template VERSION 0.1.0 LANGUAGES CXX)

# defaults for every target below
# these settings have no target_* command, only target properties
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_CXX_SCAN_FOR_MODULES OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_library(${PROJECT_NAME}-warnings INTERFACE)
target_compile_options(${PROJECT_NAME}-warnings INTERFACE
    -Wall
    -Wextra
    -Wpedantic
    -Wconversion
    # -Wconversion on gcc leaves out signedness changes
    -Wsign-conversion
)

add_library(${PROJECT_NAME}-lib
    src/lib.cpp
)
add_library(${PROJECT_NAME}::lib ALIAS ${PROJECT_NAME}-lib)
target_include_directories(${PROJECT_NAME}-lib PUBLIC include)
# public, so every target that links the library builds as c++23 too
target_compile_features(${PROJECT_NAME}-lib PUBLIC cxx_std_23)
target_link_libraries(${PROJECT_NAME}-lib PRIVATE ${PROJECT_NAME}-warnings)

add_executable(${PROJECT_NAME} src/main.cpp)
target_link_libraries(${PROJECT_NAME} PRIVATE
    ${PROJECT_NAME}::lib
    ${PROJECT_NAME}-warnings
)

include(CTest)
if(BUILD_TESTING)
    find_package(doctest REQUIRED)
    add_executable(${PROJECT_NAME}-tests
        tests/main.cpp
        tests/test_lib.cpp
    )
    target_link_libraries(${PROJECT_NAME}-tests PRIVATE
        ${PROJECT_NAME}::lib
        ${PROJECT_NAME}-warnings
        doctest::doctest
    )
    include(doctest)
    doctest_discover_tests(${PROJECT_NAME}-tests)
endif()
