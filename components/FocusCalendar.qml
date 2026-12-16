pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    property int selectedDay: -1

    readonly property var monthNames: [
        "JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE",
        "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"
    ]
    readonly property var dayHeaders: ["M", "T", "W", "T", "F", "S", "S"]

    readonly property var calendarCells: {
        const firstDay = new Date(root.viewYear, root.viewMonth, 1);
        const startOffset = (firstDay.getDay() + 6) % 7; // Monday = 0
        const daysInMonth = new Date(root.viewYear, root.viewMonth + 1, 0).getDate();
        const prevMonthDays = new Date(root.viewYear, root.viewMonth, 0).getDate();

        const cells = [];
        for (let i = 0; i < 42; i++) {
            const dayNum = i - startOffset + 1;
            if (dayNum < 1) {
                cells.push({ day: prevMonthDays + dayNum, inMonth: false, isToday: false });
            } else if (dayNum > daysInMonth) {
                cells.push({ day: dayNum - daysInMonth, inMonth: false, isToday: false });
            } else {
                const isToday = (
                    dayNum === root.today.getDate() &&
                    root.viewMonth === root.today.getMonth() &&
                    root.viewYear === root.today.getFullYear()
                );
                cells.push({ day: dayNum, inMonth: true, isToday: isToday });
            }
        }
        return cells;
    }

    function prevMonth() {
        if (viewMonth === 0) {
            viewMonth = 11;
            viewYear -= 1;
        } else {
            viewMonth -= 1;
        }
    }

    function nextMonth() {
        if (viewMonth === 11) {
            viewMonth = 0;
            viewYear += 1;
        } else {
            viewMonth += 1;
        }
    }

    function resetToday() {
        today = new Date();
        viewYear = today.getFullYear();
        viewMonth = today.getMonth();
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 8

        // Header
        RowLayout {
            Layout.fillWidth: true

            Rectangle {
                id: prevBtn
                property bool hovered: false
                width: 26
                height: 26
                radius: 8
                color: hovered ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                scale: prevMouse.pressed ? 0.92 : (hovered ? 1.08 : 1.0)

                Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }
                Behavior on color { ColorAnimation { duration: 150 } }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "\ue5cb"
                    color: config.text
                    pointSize: 15
                }

                MouseArea {
                    id: prevMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: prevBtn.hovered = true
                    onExited: prevBtn.hovered = false
                    onClicked: root.prevMonth()
                }
            }

            Item {
                Layout.fillWidth: true
                height: 26

                Text {
                    anchors.centerIn: parent
                    text: root.monthNames[root.viewMonth] + " " + root.viewYear
                    color: config.secondary
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1.4
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.resetToday()
                }
            }

            Rectangle {
                id: nextBtn
                property bool hovered: false
                width: 26
                height: 26
                radius: 8
                color: hovered ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                scale: nextMouse.pressed ? 0.92 : (hovered ? 1.08 : 1.0)

                Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }
                Behavior on color { ColorAnimation { duration: 150 } }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "\ue5cc"
                    color: config.text
                    pointSize: 15
                }

                MouseArea {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: nextBtn.hovered = true
                    onExited: nextBtn.hovered = false
                    onClicked: root.nextMonth()
                }
            }
        }

        // Day-of-week headers
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            rowSpacing: 2
            columnSpacing: 4

            Repeater {
                model: root.dayHeaders

                Text {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: config.secondary
                    opacity: 0.65
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        // Calendar grid
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rowSpacing: 2
            columnSpacing: 4

            Repeater {
                model: root.calendarCells

                Rectangle {
                    id: dayCell
                    required property int index
                    required property var modelData
                    property bool hovered: false
                    readonly property bool isSelected: modelData.inMonth && modelData.day === root.selectedDay && !modelData.isToday

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: modelData.isToday
                        ? config.secondary
                        : isSelected
                            ? Qt.rgba(Qt.color(config.primary).r, Qt.color(config.primary).g, Qt.color(config.primary).b, 0.32)
                            : hovered && modelData.inMonth
                                ? Qt.rgba(1, 1, 1, 0.12)
                                : "transparent"
                    border.width: isSelected ? 1 : (modelData.isToday ? 1 : 0)
                    border.color: modelData.isToday ? "#80ffffff" : config.secondary
                    scale: dayMouse.pressed && dayCell.modelData.inMonth ? 0.92 : (hovered && modelData.inMonth ? 1.12 : 1.0)

                    Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }
                    Behavior on color { ColorAnimation { duration: 140 } }

                    Text {
                        anchors.centerIn: parent
                        text: dayCell.modelData.day
                        color: dayCell.modelData.isToday ? config.background : config.text
                        opacity: dayCell.modelData.isToday ? 1.0 : (dayCell.modelData.inMonth ? ((dayCell.index % 7 >= 5) ? 0.58 : 0.90) : 0.20)
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: 12
                        font.bold: dayCell.modelData.isToday || dayCell.isSelected
                    }

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: dayCell.modelData.inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onEntered: dayCell.hovered = true
                        onExited: dayCell.hovered = false
                        onClicked: {
                            if (dayCell.modelData.inMonth)
                                root.selectedDay = (root.selectedDay === dayCell.modelData.day ? -1 : dayCell.modelData.day);
                        }
                    }
                }
            }
        }
    }
}
