pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property date currentTime
    required property bool apEnabled
    required property bool blurEnabled
    required property bool pulseRunning
    required property string avatarShape

    signal toggleAp
    signal toggleBlur
    signal triggerPulse
    signal toggleAvatarShape

    readonly property real dayProgress: {
        const mins = currentTime.getHours() * 60 + currentTime.getMinutes();
        return Math.max(0.01, Math.min(1.0, mins / 1440.0));
    }
    readonly property int dayPercent: Math.round(dayProgress * 100)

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
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.labelText
                color: config.text
                opacity: tile.active ? 0.95 : 0.65
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 10
                font.bold: tile.active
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
        anchors.margins: 18
        spacing: 12

        // Day Progress Bar
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "DAY PROGRESS"
                    color: config.secondary
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.dayPercent + "%"
                    color: config.text
                    opacity: 0.9
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 11
                    font.bold: true
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: Qt.rgba(1, 1, 1, 0.08)

                Rectangle {
                    width: parent.width * root.dayProgress
                    height: parent.height
                    radius: 3
                    color: config.secondary

                    Behavior on width {
                        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                    }
                }
            }
        }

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
                iconText: "\ue3a5"
                labelText: "Blur"
                active: root.blurEnabled
                onClicked: root.toggleBlur()
            }

            QuickTile {
                iconText: "\ue65f"
                labelText: "Pulse"
                active: root.pulseRunning
                onClicked: root.triggerPulse()
            }

            QuickTile {
                iconText: "\ue853"
                labelText: root.avatarShape === "circle" ? "Circle" : "Squircle"
                active: root.avatarShape === "hexagon"
                onClicked: root.toggleAvatarShape()
            }
        }
    }
}
