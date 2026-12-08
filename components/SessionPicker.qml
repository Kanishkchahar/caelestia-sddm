pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property bool expanded: false
    property int count: sessionModel ? sessionModel.count : 0
    property var items: []
    property int selectedIndex: 0
    property string currentText
    Component.onCompleted: syncSessions()

    function syncSessions() {
        const arr = [];
        for (let i = 0; i < sessionArray.sessions.length; i++) {
            arr.push(sessionArray.sessions[i].name);
        }
        root.items = arr;
        if (arr.length > 0) {
            const idx = Math.max(0, Math.min(root.selectedIndex, arr.length - 1));
            root.currentText = arr[idx];
        } else {
            root.currentText = "";
        }
    }

    onSelectedIndexChanged: {
        if (root.items.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.items.length) {
            root.currentText = root.items[root.selectedIndex];
        }
    }

    width: labelRect.width + expandBtn.width
    height: 40
    opacity: root.count > 0 ? 1 : 0
    enabled: root.count > 0

    Instantiator {
        id: sessionArray
        model: sessionModel
        property var sessions: []

        delegate: Item {
            required property int index
            required property var model

            Component.onCompleted: {
                sessionArray.sessions.push({
                    index: index,
                    name: model.name
                });
            }
        }
    }

    Rectangle {
        id: labelRect

        radius: height / 2
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        topLeftRadius: height / 2
        bottomLeftRadius: height / 2
        topRightRadius: 5
        bottomRightRadius: 5
        color: Qt.rgba(
            Math.min(1, Qt.color(config.subComponents).r + 0.08),
            Math.min(1, Qt.color(config.subComponents).g + 0.08),
            Math.min(1, Qt.color(config.subComponents).b + 0.08),
            0.50
        )
        border.width: 1
        border.color: "#32ffffff"

        width: 210

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 16
            anchors.rightMargin: 8
            anchors.topMargin: 1
            height: 1.2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.5; color: "#42ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
        }

        Row {
            id: labelRow

            anchors.verticalCenter: labelRect.verticalCenter
            anchors.left: labelRect.left
            anchors.leftMargin: 15
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: "Material Symbols Rounded"
                font.pointSize: 16
                text: "widgets"
                color: config.primary
            }

            Text {
                id: labelText

                anchors.verticalCenter: parent.verticalCenter
                text: root.currentText
                color: config.text
                font.pixelSize: 14
                font.family: "Rubik"
                elide: Text.ElideRight
            }
        }

        LayerState {
            anchors.fill: parent
            parentWidth: labelRect.width
            parentHeight: labelRect.height
            parentRadius: labelRect.radius
            disabled: true
            topRightradius: labelRect.topRightRadius
            bottomRightradius: labelRect.bottomRightRadius
        }
    }

    Rectangle {
        id: expandBtn

        property real rad: root.expanded ? height / 2 : 5

        radius: height / 2
        anchors.left: labelRect.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        topLeftRadius: rad
        bottomLeftRadius: rad
        color: config.primary

        width: height

        Behavior on topLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.InOutCubic
            }
        }

        Behavior on bottomLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.InOutCubic
            }
        }

        Text {
            id: expandIcon

            anchors.centerIn: expandBtn
            anchors.horizontalCenterOffset: root.expanded ? 0 : -2
            font.family: "Material Symbols Rounded"
            font.pointSize: 18
            text: "expand_more"
            color: config.onPrimary
            rotation: root.expanded ? 180 : 0

            Behavior on anchors.horizontalCenterOffset {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutCubic
                }
            }

            Behavior on rotation {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutCubic
                }
            }
        }

        LayerState {
            anchors.fill: parent
            parentWidth: expandBtn.width
            parentHeight: expandBtn.height
            parentRadius: expandBtn.radius
            onClicked: root.expanded = !root.expanded
        }
    }

    Rectangle {
        id: menuRect

        visible: root.expanded
        color: config.subComponents
        radius: 8
        border.color: config.outline
        border.width: 1

        anchors.top: labelRect.bottom
        anchors.topMargin: 4
        anchors.left: labelRect.left
        anchors.leftMargin: -10
        width: 260
        height: Math.min(200, root.count * 36)

        clip: true

        opacity: root.expanded ? 1 : 0
        transform: Translate {
            y: root.expanded ? 0 : -10
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
                easing.type: Easing.InOutCubic
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: 150
                easing.type: Easing.InOutCubic
            }
        }

        ListView {
            id: sessionList

            anchors.fill: parent
            anchors.margins: 4
            model: root.items
            currentIndex: root.selectedIndex
            clip: true
            boundsBehavior: ListView.StopAtBounds
            contentHeight: root.count * 32
            implicitHeight: contentHeight

            delegate: Rectangle {
                id: delegateItem

                required property int index

                width: parent.width
                height: 32
                radius: 4
                color: index === ListView.view.currentIndex ? Qt.rgba(Qt.color(config.primary).r, Qt.color(config.primary).g, Qt.color(config.primary).b, 0.25) : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedIndex = delegateItem.index;
                        root.currentText = root.items[delegateItem.index];
                        root.expanded = false;
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: root.items[delegateItem.index]
                    color: config.text
                    font.pixelSize: 13
                    font.family: "Rubik"
                    elide: Text.ElideRight
                    leftPadding: 4
                    rightPadding: 4
                }
            }
        }
    }

    MouseArea {
        id: dismissArea

        x: -2000
        y: -2000
        width: 4000
        height: 4000
        z: -1
        enabled: root.expanded
        visible: root.expanded
        onClicked: root.expanded = false
    }
}
