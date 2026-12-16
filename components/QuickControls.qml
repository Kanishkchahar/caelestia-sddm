pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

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
        radius: 16
        color: active
            ? Qt.rgba(Qt.color(config.secondary).r, Qt.color(config.secondary).g, Qt.color(config.secondary).b, hovered ? 0.28 : 0.20)
            : Qt.rgba(1, 1, 1, hovered ? 0.10 : 0.05)
        border.width: 1
        border.color: active ? config.secondary : (hovered ? "#38ffffff" : "#1affffff")
        scale: tileMouse.pressed ? 0.95 : (hovered ? 1.03 : 1.0)

        Behavior on color { ColorAnimation { duration: 160 } }
        Behavior on border.color { ColorAnimation { duration: 160 } }
        Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }

        Column {
            anchors.centerIn: parent
            spacing: 4

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.iconText
                color: tile.active ? config.secondary : config.text
                opacity: tile.active ? 1.0 : 0.65
                pointSize: 18
            }

            Text {
                renderType: Text.QtRendering
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.labelText
                color: config.text
                opacity: tile.active ? 0.95 : 0.65
                font.family: "Rubik"
                font.pixelSize: 12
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
        anchors.margins: 16
        spacing: 10

        // 4 Quick Control Tiles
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
                labelText: "Zen"
                active: root.zenActive
                onClicked: root.toggleZen()
            }
        }
    }
}
