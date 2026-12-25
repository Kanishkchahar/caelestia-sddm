pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var themeColors: config

    required property bool apEnabled
    required property bool zenActive
    required property bool bgDimmed

    signal toggleAp
    signal toggleZen
    signal toggleBgDim

    component QuickTile: Rectangle {
        id: tile

        required property string iconText
        required property string labelText
        required property bool active
        signal clicked

        property bool hovered: false

        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: 14
        color: active
            ? Qt.rgba(Qt.color(root.themeColors.primary).r, Qt.color(root.themeColors.primary).g, Qt.color(root.themeColors.primary).b, hovered ? 0.22 : 0.14)
            : Qt.rgba(Qt.color(root.themeColors.subComponents).r, Qt.color(root.themeColors.subComponents).g, Qt.color(root.themeColors.subComponents).b, hovered ? 0.95 : 0.65)
        border.width: 1
        border.color: active ? root.themeColors.primary : (hovered ? root.themeColors.primary : root.themeColors.outline)
        scale: tileMouse.pressed ? 0.95 : (hovered ? 1.03 : 1.0)

        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.color { ColorAnimation { duration: 160 } }
        Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }

        Column {
            anchors.centerIn: parent
            spacing: 3

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.iconText
                color: tile.active ? root.themeColors.primary : root.themeColors.secondary
                opacity: tile.active ? 1.0 : 0.85
                pointSize: 15
            }

            Text {
                renderType: Text.QtRendering
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.labelText
                color: tile.active ? root.themeColors.primary : root.themeColors.text
                opacity: tile.active ? 0.95 : 0.75
                font.family: "Rubik"
                font.pixelSize: 10
                font.weight: tile.active ? Font.Medium : Font.Normal
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: tile.hovered = true
            onExited: tile.hovered = false
            onClicked: tile.clicked()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: 10

        // Appearance controls share the power dock.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            QuickTile {
                iconText: "\ue8b5"
                labelText: root.apEnabled ? "12H" : "24H"
                active: root.apEnabled
                onClicked: root.toggleAp()
            }

            QuickTile {
                iconText: "\ue51c"
                labelText: "Dim"
                active: root.bgDimmed
                onClicked: root.toggleBgDim()
            }

            QuickTile {
                iconText: "\ue9b0"
                labelText: "Focus"
                active: root.zenActive
                onClicked: root.toggleZen()
            }
        }
    }
}
