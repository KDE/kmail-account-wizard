// SPDX-FileCopyrightText: 2021 Carl Schwan <carlschwan@kde.org>
// SPDX-FileCopyrightText: 2023-2026 Laurent Montel <montel@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import org.kde.ki18n
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.pim.accountwizard
import org.kde.kirigamiaddons.formcard as FormCard

WizardPage {
    id: root

    property bool loading: false;

    title: KI18n.i18nd("accountwizard", "Personal Information")

    LoadingOverlay {
        parent: root.QQC2.Overlay.overlay
        loading: root.loading
    }

    nextAction {
        onTriggered: {
            nameField.text = nameField.text.trim();
            addressEmailField.text = addressEmailField.text.trim();
            SetupManager.fullName = nameField.text;
            SetupManager.email = addressEmailField.text;
            SetupManager.password = passwordField.text;
            root.loading = true;
            SetupManager.searchConfiguration();
        }
        enabled: SetupManager.isValidAddress(addressEmailField.text.trim())
    }

    Connections {
        target: SetupManager

        function onAutoConfigFinished(): void {
            if (!root.loading) {
                return;
                // Then the signal wasn't meant to be handled by this page
            }
            root.Kirigami.PageStack.push(Qt.createComponent('org.kde.pim.accountwizard', 'ConfigurationSelectionPage'))
            root.loading = false;
        }
    }

    Kirigami.Icon {
        source: "kmail"
        implicitWidth: Math.round(Kirigami.Units.iconSizes.huge * 1.5)
        implicitHeight: Math.round(Kirigami.Units.iconSizes.huge * 1.5)

        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Kirigami.Units.gridUnit
    }

    Kirigami.Heading {
        text: KI18n.i18nd("accountwizard", "Connect your Email Account")

        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Kirigami.Units.largeSpacing
        Layout.bottomMargin: Kirigami.Units.largeSpacing
    }

    FormCard.FormSectionText {
        text: KI18n.i18nd("accountwizard", "To use your current email address fill in your credentials. This wizard will automatically search for a working and recommended server configuration.")
    }

    FormCard.FormCard {
        FormCard.FormTextFieldDelegate {
            id: nameField
            label: KI18n.i18nd("accountwizard", "Full name:")
            placeholderText: KI18n.i18ndc("accountwizard", "Generic name", "John Smith")
            text: SetupManager.fullName
            onTextEdited: SetupManager.fullName = text
        }

        FormCard.FormDelegateSeparator {}

        FormCard.FormTextFieldDelegate {
            id: addressEmailField
            label: KI18n.i18nd("accountwizard", "E-mail address:")
            placeholderText: KI18n.i18ndc("accountwizard", "Generic email address", "boss@example.corp")
            text: SetupManager.email
            onTextChanged: {
                SetupManager.email = text;
                if (SetupManager.email.trim().endsWith('@gmail.com')) {
                    passwordField.enabled = false;
                    passwordField.text = '';
                } else {
                    passwordField.enabled = true;
                }
            }
            onAccepted: nextAction.trigger()
        }

        FormCard.FormDelegateSeparator {}

        FormCard.FormPasswordFieldDelegate {
            id: passwordField
            label: KI18n.i18nd("accountwizard", "Password (optional):")
            onTextChanged: SetupManager.password = text
            onAccepted: nextAction.trigger()
        }
    }
}
