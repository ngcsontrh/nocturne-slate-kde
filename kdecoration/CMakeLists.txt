cmake_minimum_required(VERSION 3.22)

project(nocturneslate_kdeco VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(ECM 6.0.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)

find_package(Qt6 6.7 REQUIRED COMPONENTS
    Core
    Gui
)

find_package(KF6 6.0 REQUIRED COMPONENTS
    CoreAddons
)

find_package(KDecoration3 REQUIRED)

add_library(nocturneslate MODULE
    src/button.cpp
    src/decoration.cpp
    src/shadow.cpp
    src/plugin.cpp
)

target_link_libraries(nocturneslate
    PRIVATE
        Qt6::Core
        Qt6::Gui
        KF6::CoreAddons
        KDecoration3::KDecoration
)

target_include_directories(nocturneslate PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)

install(TARGETS nocturneslate
    DESTINATION ${KDE_INSTALL_PLUGINDIR}/org.kde.kdecoration3
)
