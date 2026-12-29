# SPDX-FileCopyrightText: 2021 Carl Schwan <carlschwan@kde.org>
# SPDX-FileCopyrightText: 2023-2026 Laurent Montel <montel@kde.org>
# SPDX-License-Identifier: BSD-3-Clause

## Static library, linked into the QML plugin and the autotests
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
add_library(accountwizard_static STATIC)

# Pre-created so that the plugin is a loadable module despite the static backing target
qt_add_plugin(accountwizardplugin SHARED
    PLUGIN_TYPE qml_plugin
    CLASS_NAME org_kde_pim_accountwizardPlugin
)

ecm_add_qml_module(accountwizard_static
    URI org.kde.pim.accountwizard
    GENERATE_PLUGIN_SOURCE
    PLUGIN_TARGET accountwizardplugin
    CLASS_NAME org_kde_pim_accountwizardPlugin
    DEPENDENCIES
        QtQuick
        org.kde.kirigami
        org.kde.kirigamiaddons.formcard
        org.kde.ki18n
    QML_FILES
        qml/AccountWizardWindow.qml
        qml/ConfigurationDelegate.qml
        qml/ConfigurationSelectionPage.qml
        qml/DetailsPage.qml
        qml/ManualConfigurationPage.qml
        qml/PersonalDataPage.qml
        qml/WizardPage.qml
    SOURCES
        accountconfiguration.cpp
        accountconfiguration.h
        consolelog.cpp
        consolelog.h
        foreigntypes.h

        ispdb/configurationmodel.h
        ispdb/configurationmodel.cpp
        ispdb/serverconfiguration.h
        ispdb/serverconfiguration.cpp
        ispdbservice.h
        ispdbservice.cpp
        resource.h
        resource.cpp
        setupmanager.h
        setupmanager.cpp
        servertest.h
        servertest.cpp
    VERSION
        1.0
)

target_compile_definitions(accountwizard_static PRIVATE TRANSLATION_DOMAIN="accountwizard")

include_directories(ispdb)

ecm_qt_declare_logging_category(accountwizard_static
    HEADER accountwizard_debug.h
    IDENTIFIER ACCOUNTWIZARD_LOG
    CATEGORY_NAME org.kde.pim.accountwizard
    OLD_CATEGORY_NAMES log_accountwizard
    DESCRIPTION "accountwizard (accountwizard)"
    EXPORT ACCOUNTWIZARD
)

target_link_libraries(
    accountwizard_static
    PUBLIC
        KPim6::AkonadiCore
        KPim6::MailTransport
        KF6::Mime
        KF6::ConfigCore
        KPim6::IdentityManagementCore
        KF6::I18n
        KF6::Crash
        KF6::DBusAddons
        KF6::Codecs
        Qt::Network
        Qt::Widgets
        Qt::Xml
        Qt::QuickControls2
)

if(COMPILE_WITH_UNITY_CMAKE_SUPPORT)
    set_target_properties(
        accountwizard_static
        PROPERTIES
            UNITY_BUILD
                ON
    )
endif()

ecm_finalize_qml_module(accountwizard_static DESTINATION ${KDE_INSTALL_QMLDIR})

## Binary target
add_executable(accountwizard main.cpp)
if(APPLE)
    set_target_properties(
        accountwizard
        PROPERTIES
            MACOSX_BUNDLE_BUNDLE_NAME
                "Account Wizard"
            MACOSX_BUNDLE_GUI_IDENTIFIER
                "org.kde.accountwizard"
    )
endif()
target_link_libraries(
    accountwizard
    PRIVATE
        KPim6::AkonadiCore
        KF6::ConfigWidgets
        KF6::CoreAddons
        KF6::Crash
        KF6::DBusAddons
        KF6::I18n
        KF6::I18nQml
        Qt::Widgets
        Qt::Quick
        Qt::QuickControls2
        KF6::WindowSystem
)

if(BUILD_TESTING)
    add_subdirectory(autotests)
endif()

## Install
install(
    TARGETS
        accountwizard
        ${KDE_INSTALL_TARGETS_DEFAULT_ARGS}
)
install(PROGRAMS org.kde.accountwizard.desktop DESTINATION ${KDE_INSTALL_APPDIR})
install(FILES data/org.kde.accountwizard.metainfo.xml DESTINATION ${KDE_INSTALL_METAINFODIR})
