// SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
// SPDX-FileCopyrightText: 2023 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import org.kde.ki18n
import QtQuick.Templates as T
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.pim.accountwizard

/**
 * Form delegate that corresponds to a checkbox.
 */
T.RadioDelegate {
    id: root

    required property string name
    required property string description
    required property string incomingHost
    required property var incomingTags
    required property string outgoingHost
    required property var outgoingTags
    readonly property var nonAsciiRegex: /([^\x00-\x7F])/

    leftPadding: Kirigami.Units.gridUnit
    topPadding: Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing
    bottomPadding: Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing
    rightPadding: Kirigami.Units.gridUnit

    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding

    focusPolicy: Qt.StrongFocus
    hoverEnabled: true

    background: FormCard.FormDelegateBackground { control: root }

    Layout.fillWidth: true

    contentItem: RowLayout {
        spacing: 0

        QQC2.RadioButton {
            id: checkBoxItem
            Layout.rightMargin: Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing
            Layout.alignment: Qt.AlignTop
            focusPolicy: Qt.NoFocus // provided by delegate

            onToggled: {
                root.toggle();
                root.toggled();
            }
            onClicked: root.clicked()
            onPressAndHold: root.pressAndHold()
            onDoubleClicked: root.doubleClicked()

            enabled: root.enabled
            checked: root.checked
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Behavior on implicitHeight {
                NumberAnimation { duration: 400 }
            }

            Kirigami.Heading {
                level: 4
                text: root.name
                color: root.enabled ? Kirigami.Theme.textColor : Kirigami.Theme.disabledTextColor
                elide: Text.ElideRight
                font.bold: true
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            QQC2.Label {
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.Wrap
            }

            GridLayout {
                id: details
                columns: 2
                visible: checkBoxItem.checked

                QQC2.Label {
                    font.bold: true
                    text: KI18n.i18nd("accountwizard", "Incoming")
                }

                RowLayout {
                    Repeater {
                        model: root.incomingTags
                        Kirigami.Chip {
                            text: modelData
                            enabled: false
                            closable: false
                        }
                    }
                }

                RowLayout {
                    Layout.columnSpan: 2

                    HoverHandler {
                        id: incomingHostHoverHandler
                    }

                    QQC2.ToolTip.text: KI18n.i18nd("accountwizard", "This hostname contains non-ASCII characters.")
                    QQC2.ToolTip.visible: incomingHostHoverHandler.hovered && root.nonAsciiRegex.test(root.incomingHost)
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

                    QQC2.Label {
                        text: root.nonAsciiRegex.test(root.incomingHost)
                            ? root.incomingHost +  " (" + SetupManager.toAce(root.incomingHost) + ")"
                            : root.incomingHost
                    }

                    Kirigami.Icon {
                        source: "data-warning-symbolic"
                        visible: root.nonAsciiRegex.test(root.incomingHost)
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: Kirigami.Units.iconSizes.small
                    }
                }

                QQC2.Label {
                    font.bold: true
                    text: KI18n.i18nd("accountwizard", "Outgoing")
                    visible: root.outgoingTags.length > 0
                }

                RowLayout {
                    Repeater {
                        model: root.outgoingTags
                        Kirigami.Chip {
                            text: modelData
                            enabled: false
                            closable: false
                        }
                    }
                }

                RowLayout {
                    Layout.columnSpan: 2

                    HoverHandler {
                        id: outgoingHostHoverHandler
                    }

                    QQC2.ToolTip.text: KI18n.i18nd("accountwizard", "This hostname contains non-ASCII characters.")
                    QQC2.ToolTip.visible: outgoingHostHoverHandler.hovered && root.nonAsciiRegex.test(root.outgoingHost)
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

                    QQC2.Label {
                        text: root.nonAsciiRegex.test(root.outgoingHost)
                            ? root.outgoingHost +  " (" + SetupManager.toAce(root.outgoingHost) + ")"
                            : root.outgoingHost
                    }

                    Kirigami.Icon {
                        source: "data-warning-symbolic"
                        visible: root.nonAsciiRegex.test(root.outgoingHost)
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: Kirigami.Units.iconSizes.small
                    }
                }
            }
        }
    }
}
