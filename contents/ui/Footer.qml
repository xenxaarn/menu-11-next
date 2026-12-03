import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.coreaddons 1.0 as KCoreAddons
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.sessions

RowLayout {
    id: footer

    spacing: Kirigami.Units.smallSpacing

    signal tabOut
    signal runCommand(string command)
    signal closeRequested

    Keys.onTabPressed: event => {
        event.accepted = true;
        tabOut();
    }

    KCoreAddons.KUser {
        id: kuser
    }

    SessionManagement {
        id: sessionManager
    }

    PlasmaComponents3.ToolButton {
        id: userButton
        Layout.alignment: Qt.AlignVCenter
        padding: Kirigami.Units.smallSpacing

        contentItem: RowLayout {
            spacing: Kirigami.Units.largeSpacing

            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                source: kuser.faceIconUrl.toString() !== "" ? kuser.faceIconUrl : "user-identity"
            }

            PlasmaComponents3.Label {
                text: kuser.fullName !== "" ? kuser.fullName : kuser.loginName
                elide: Text.ElideRight
                Layout.maximumWidth: Kirigami.Units.gridUnit * 14
            }
        }

        onClicked: {
            footer.runCommand("systemsettings kcm_users");
            footer.closeRequested();
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }

    Item {
        Layout.fillWidth: true
    }

    FooterButton {
        icon.name: "system-file-manager"
        tip: i18n("Files")
        onClicked: {
            Qt.openUrlExternally("file://" + (kuser.homePath !== "" ? kuser.homePath : "/home/" + kuser.loginName));
            footer.closeRequested();
        }
    }

    FooterButton {
        icon.name: "utilities-terminal"
        tip: i18n("Terminal")
        onClicked: {
            footer.runCommand(Plasmoid.configuration.terminalCommand);
            footer.closeRequested();
        }
    }

    FooterButton {
        icon.name: "configure"
        tip: i18n("Settings")
        onClicked: {
            footer.runCommand("systemsettings");
            footer.closeRequested();
        }
    }

    FooterButton {
        id: powerButton
        icon.name: "system-shutdown"
        tip: i18n("Power")
        onClicked: powerMenu.popup(powerButton,
                                   powerButton.width - powerMenu.implicitWidth,
                                   -powerMenu.implicitHeight - Kirigami.Units.smallSpacing)
    }

    Menu {
        id: powerMenu

        MenuItem {
            text: i18n("Lock")
            icon.name: "system-lock-screen"
            enabled: sessionManager.canLock
            onTriggered: {
                footer.runCommand("loginctl lock-session");
                footer.closeRequested();
            }
        }

        MenuItem {
            text: i18n("Sleep")
            icon.name: "system-suspend"
            enabled: sessionManager.canSuspend
            height: Plasmoid.configuration.showSleepButton ? implicitHeight : 0
            visible: Plasmoid.configuration.showSleepButton
            onTriggered: {
                footer.closeRequested();
                sessionManager.suspend();
            }
        }

        MenuItem {
            text: i18n("Log out")
            icon.name: "system-log-out"
            onTriggered: {
                footer.closeRequested();
                sessionManager.requestLogout();
            }
        }

        MenuItem {
            text: i18n("Restart")
            icon.name: "system-reboot"
            enabled: sessionManager.canReboot
            height: Plasmoid.configuration.showRestartButton ? implicitHeight : 0
            visible: Plasmoid.configuration.showRestartButton
            onTriggered: {
                footer.closeRequested();
                sessionManager.requestReboot();
            }
        }

        MenuItem {
            text: i18n("Shut down")
            icon.name: "system-shutdown"
            enabled: sessionManager.canShutdown
            height: Plasmoid.configuration.showShutdownButton ? implicitHeight : 0
            visible: Plasmoid.configuration.showShutdownButton
            onTriggered: {
                footer.closeRequested();
                sessionManager.requestShutdown();
            }
        }
    }
}
