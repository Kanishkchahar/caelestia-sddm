pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property date currentTime

    readonly property int currentYear: currentTime.getFullYear()
    readonly property int dayOfYear: {
        const start = new Date(currentYear, 0, 0);
        const diff = currentTime - start;
        return Math.max(1, Math.floor(diff / 86400000));
    }
    readonly property int totalDaysInYear: ((currentYear % 4 === 0 && currentYear % 100 !== 0) || (currentYear % 400 === 0)) ? 366 : 365
    readonly property real yearProgress: Math.min(1.0, dayOfYear / totalDaysInYear)
    readonly property int yearPercent: Math.round(yearProgress * 100)
    readonly property int weekOfYear: Math.max(1, Math.ceil(dayOfYear / 7))

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            MaterialIcon {
                text: "\ue8df"
                color: config.secondary
                pointSize: 16
            }

            Text {
                text: "YEAR " + root.currentYear
                color: config.secondary
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 1.2
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: weekText.implicitWidth + 14
                implicitHeight: 22
                radius: 8
                color: Qt.rgba(1, 1, 1, 0.06)
                border.width: 1
                border.color: "#1effffff"

                Text {
                    id: weekText
                    anchors.centerIn: parent
                    text: "W" + root.weekOfYear + "  •  D" + root.dayOfYear + "/" + root.totalDaysInYear
                    color: config.text
                    opacity: 0.85
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: (root.totalDaysInYear - root.dayOfYear) + " days remaining"
                    color: config.text
                    opacity: 0.72
                    font.family: "Rubik"
                    font.pixelSize: 11
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.yearPercent + "%"
                    color: config.secondary
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 7
                radius: 3.5
                color: Qt.rgba(1, 1, 1, 0.08)

                Rectangle {
                    width: Math.max(7, parent.width * root.yearProgress)
                    height: parent.height
                    radius: 3.5
                    color: config.secondary

                    Behavior on width {
                        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                    }
                }
            }
        }
    }
}
