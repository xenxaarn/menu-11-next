import QtQuick
import QtQuick.Controls
import org.kde.plasma.components as PlasmaComponents3

PlasmaComponents3.ToolButton {
    id: button

    property string tip

    display: AbstractButton.IconOnly
    icon.width: 22
    icon.height: 22

    PlasmaComponents3.ToolTip.delay: 600
    PlasmaComponents3.ToolTip.visible: hovered && tip !== ""
    PlasmaComponents3.ToolTip.text: tip

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
