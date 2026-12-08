pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property date currentTime
    required property bool apEnabled
    signal toggleAp

    readonly property int hours: currentTime.getHours()
    readonly property int minutes: currentTime.getMinutes()
    readonly property int seconds: currentTime.getSeconds()
    readonly property string formattedDigital: root.apEnabled
        ? Qt.formatTime(currentTime, "hh:mm:ss AP")
        : Qt.formatTime(currentTime, "HH:mm:ss")
    readonly property string timezoneStr: Qt.formatDateTime(currentTime, "t") || "LOCAL"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // Minimalist Analog Dial
        Item {
            id: dial
            Layout.preferredWidth: 92
            Layout.preferredHeight: 92
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Qt.rgba(1, 1, 1, 0.04)
                border.width: 1.2
                border.color: "#32ffffff"
            }

            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.64
                height: parent.height * 0.64
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: "#14ffffff"
            }

            // 12 Hour Ticks
            Repeater {
                model: 12

                Item {
                    required property int index
                    anchors.fill: parent
                    rotation: index * 30

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 5
                        width: index % 3 === 0 ? 2 : 1
                        height: index % 3 === 0 ? 7 : 4
                        radius: 1
                        color: index % 3 === 0 ? config.secondary : config.text
                        opacity: index % 3 === 0 ? 0.9 : 0.35
                    }
                }
            }

            // Hour Hand
            Item {
                anchors.fill: parent
                rotation: ((root.hours % 12) + root.minutes / 60.0) * 30

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    width: 3
                    height: 23
                    radius: 1.5
                    color: config.text
                }
            }

            // Minute Hand
            Item {
                anchors.fill: parent
                rotation: (root.minutes + root.seconds / 60.0) * 6

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    width: 2
                    height: 32
                    radius: 1
                    color: config.secondary
                }
            }

            // Second Hand
            Item {
                anchors.fill: parent
                rotation: root.seconds * 6

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    width: 1.2
                    height: 36
                    radius: 0.6
                    color: config.primary
                }
            }

            // Center Pin
            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: config.secondary
            }
        }

        // Digital Readout + Timezone
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 6

            Text {
                text: "PRECISE TIME"
                color: config.secondary
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.4
            }

            Text {
                text: root.formattedDigital
                color: config.text
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 22
                font.bold: true
            }

            RowLayout {
                spacing: 8

                Rectangle {
                    implicitWidth: tzLabel.implicitWidth + 12
                    implicitHeight: 20
                    radius: 7
                    color: Qt.rgba(1, 1, 1, 0.06)
                    border.width: 1
                    border.color: "#1effffff"

                    Text {
                        id: tzLabel
                        anchors.centerIn: parent
                        text: root.timezoneStr
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: 9
                        font.bold: true
                    }
                }

                Text {
                    text: root.apEnabled ? "12H MODE" : "24H MODE"
                    color: config.text
                    opacity: 0.55
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 9
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleAp()
    }
}
