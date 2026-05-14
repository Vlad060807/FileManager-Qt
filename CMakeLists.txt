cmake_minimum_required(VERSION 3.16)

project(FileManager VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Multimedia)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appFileManager
    main.cpp
)

qt_add_resources(appFileManager "resources"
    PREFIX "/"
    FILES
        Click.mp3
        Warning.mp3
        background.jpg
)

qt_add_qml_module(appFileManager
    URI FileManager
    QML_FILES
        Main.qml
        SOURCES filecontroller.h filecontroller.cpp
        RESOURCES .gitignore
        RESOURCES README.md
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appFileManager PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appFileManager
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appFileManager
    PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Multimedia
)

include(GNUInstallDirs)
install(TARGETS appFileManager
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
