cmake_minimum_required(VERSION 3.16)

project(QmlObjectCreationBenchmark VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Quick Qml)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(QmlObjectCreationBenchmark
    main.cpp
    objectcreator.h
    objectcreator.cpp
)

qt_add_qml_module(QmlObjectCreationBenchmark
    URI ObjectCreationBenchmark
    VERSION 1.0
    QML_FILES
        Main.qml
        TestComponent.qml
)

target_link_libraries(QmlObjectCreationBenchmark PRIVATE
    Qt6::Core
    Qt6::Quick
    Qt6::Qml
)

set_target_properties(QmlObjectCreationBenchmark PROPERTIES
    WIN32_EXECUTABLE TRUE
)

install(TARGETS QmlObjectCreationBenchmark
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
