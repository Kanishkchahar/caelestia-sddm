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
    readonly property int daysLeft: Math.max(0, totalDaysInYear - dayOfYear)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                RowLayout {
                    spacing: 6

                    MaterialIcon {
                        text: "\ue8df"
                        color: config.secondary
                        pointSize: 15
                    }

                    Text {
                        text: "YEAR " + root.currentYear
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.4
                    }
                }

                Text {
                    text: "W" + root.weekOfYear + "  •  " + root.daysLeft + "d left"
                    color: config.text
                    opacity: 0.72
                    font.family: "Rubik"
                    font.pixelSize: 12
                }
            }

            Text {
                text: root.yearPercent + "%"
                color: config.text
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 26
                font.bold: true
            }
        }

        // Sleek progress track with glowing tip
        Rectangle {
            Layout.fillWidth: true
            height: 8
            radius: 4
            color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: "#14ffffff"

            Rectangle {
                width: Math.max(8, parent.width * root.yearProgress)
                height: parent.height
                radius: 4
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: config.primary }
                    GradientStop { position: 1.0; color: config.secondary }
                }

                Behavior on width {
                    NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
