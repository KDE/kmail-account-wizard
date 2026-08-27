// SPDX-FileCopyrightText: 2026 Alan Thouvenin <ath@enioka.com>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import org.kde.ki18n
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.pim.accountwizard
import org.kde.kirigamiaddons.formcard as FormCard
import org.kde.kirigamiaddons.components as Component

WizardPage {
    id: root

    property bool loading: false;
    property int index;
    property bool calendarChecked;

    title: KI18n.i18ndc("accountwizard", "@title", "Fix Password")

    LoadingOverlay {
        parent: root.QQC2.Overlay.overlay
        loading: root.loading
    }

    nextAction {
        enabled: passwordField.text.length > 0
        onTriggered: {
            root.loading = true;
            SetupManager.password = passwordField.text;
            SetupManager.configurationModel.testLogin(root.index);
        }
    }

    Connections {
        target: SetupManager.configurationModel

        function onLoginTestFinished(success: boolean): void {
            if (!root.loading) {
                return;
                // Then the signal wasn't meant to be handled by this page
            }

            if (success) {
                root.Kirigami.PageStack.push(Qt.createComponent('org.kde.pim.accountwizard', 'DetailsPage'));
                SetupManager.configurationModel.createAutomaticAccount(root.index, ConsoleLog, root.calendarChecked);
            }
            root.loading = false;
        }
    }

    header: Component.Banner {
        id: header
        width: parent.width
        type: Kirigami.MessageType.Error
        text: KI18n.i18nd("accountwizard", "Login failed, please try correcting your password")
        visible: true
    }

    FormCard.FormHeader {
        title: KI18n.i18nd("accountwizard", "Personal Information")
    }

    ColumnLayout {
        Layout.maximumWidth: Kirigami.Units.gridUnit * 30
        Layout.alignment: Qt.AlignHCenter

        FormCard.FormCard {
            FormCard.FormTextFieldDelegate {
                id: nameField
                label: KI18n.i18nd("accountwizard", "Full name:")
                placeholderText: KI18n.i18ndc("accountwizard", "Generic name", "John Smith")
                text: SetupManager.fullName
                enabled: false
            }

            FormCard.FormDelegateSeparator {}

            FormCard.FormTextFieldDelegate {
                id: addressEmailField
                label: KI18n.i18nd("accountwizard", "E-mail address:")
                text: SetupManager.email
                enabled: false
            }

            FormCard.FormDelegateSeparator {}

            FormCard.FormPasswordFieldDelegate {
                id: passwordField
                label: KI18n.i18nd("accountwizard", "Password:")
                text: SetupManager.password
                onTextChanged: SetupManager.password = text
                onAccepted: nextAction.triggered()
            }
        }

        QQC2.Button {
            Layout.topMargin: Kirigami.Units.largeSpacing * 2

            action: Kirigami.Action {
                text: KI18n.i18ndc("accountwizard", "@action:button", "Edit configuration...")
                onTriggered: root.Kirigami.PageStack.push(Qt.createComponent('org.kde.pim.accountwizard', 'ManualConfigurationPage'), {index: root.index})
            }
        }
    }
}
