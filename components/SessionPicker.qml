pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"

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

    width: 250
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
        topRightRadius: height / 2
        bottomRightRadius: height / 2
        color: Qt.rgba(
            Math.min(1, Qt.color(root.themeColors.subComponents).r + 0.08),
            Math.min(1, Qt.color(root.themeColors.subComponents).g + 0.08),
            Math.min(1, Qt.color(root.themeColors.subComponents).b + 0.08),
            0.50
        )
        border.width: 1
        border.color: root.themeColors.outline

        width: root.width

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
                color: root.themeColors.primary
            }

            Text {
                id: labelText

                renderType: Text.QtRendering
                anchors.verticalCenter: parent.verticalCenter
                width: labelRect.width - 92
                text: root.currentText
                color: root.themeColors.text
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
            disabled: false
            topRightradius: labelRect.topRightRadius
            bottomRightradius: labelRect.bottomRightRadius
            onClicked: root.expanded = !root.expanded
        }
    }

    Rectangle {
        id: expandBtn

        property real rad: root.expanded ? height / 2 : 5

        radius: height / 2
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        topLeftRadius: rad
        bottomLeftRadius: rad
        color: "transparent"

        width: height

        Behavior on topLeftRadius { enabled: !root.reducedMotion;
            NumberAnimation {
                duration: 200
                easing.type: Easing.InOutCubic
            }
        }

        Behavior on bottomLeftRadius { enabled: !root.reducedMotion;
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
            color: root.themeColors.secondary
            rotation: root.expanded ? 180 : 0

            Behavior on anchors.horizontalCenterOffset { enabled: !root.reducedMotion;
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.InOutCubic
                }
            }

            Behavior on rotation { enabled: !root.reducedMotion;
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

        visible: opacity > 0
        color: Qt.rgba(
            Math.min(1, Qt.color(root.themeColors.subComponents).r + 0.06),
            Math.min(1, Qt.color(root.themeColors.subComponents).g + 0.06),
            Math.min(1, Qt.color(root.themeColors.subComponents).b + 0.06),
            1.0
        )
        radius: 18
        border.color: root.themeColors.outline
        border.width: 1

        anchors.top: labelRect.bottom
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(260, root.width)
        height: Math.min(220, root.count * 36 + 12)

        clip: true

        opacity: root.expanded ? 1 : 0
        transform: Translate {
            y: root.expanded ? 0 : -8
            Behavior on y { enabled: !root.reducedMotion;
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }
        }

        Behavior on opacity { enabled: !root.reducedMotion;
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        ListView {
            id: sessionList

            anchors.fill: parent
            anchors.margins: 6
            spacing: 2
            model: root.items
            currentIndex: root.selectedIndex
            clip: true
            boundsBehavior: ListView.StopAtBounds

            delegate: Rectangle {
                id: delegateItem

                required property int index
                property bool hovered: false
                readonly property bool isSelected: index === ListView.view.currentIndex

                width: sessionList.width
                height: 34
                radius: 12
                color: isSelected
                    ? Qt.rgba(Qt.color(root.themeColors.primary).r, Qt.color(root.themeColors.primary).g, Qt.color(root.themeColors.primary).b, hovered ? 0.42 : 0.30)
                    : (hovered ? Qt.rgba(Qt.color(root.themeColors.primary).r, Qt.color(root.themeColors.primary).g, Qt.color(root.themeColors.primary).b, 0.12) : "transparent")

                Behavior on color { enabled: !root.reducedMotion;
                    ColorAnimation {
                        duration: 120
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: delegateItem.hovered = true
                    onExited: delegateItem.hovered = false
                    onClicked: {
                        root.selectedIndex = delegateItem.index;
                        root.currentText = root.items[delegateItem.index];
                        root.expanded = false;
                    }
                }

                Text {
                    renderType: Text.QtRendering
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: checkIcon.left
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    text: root.items[delegateItem.index]
                    color: delegateItem.isSelected ? root.themeColors.text : Qt.rgba(Qt.color(root.themeColors.text).r, Qt.color(root.themeColors.text).g, Qt.color(root.themeColors.text).b, 0.85)
                    font.pixelSize: 13
                    font.family: "Rubik"
                    font.weight: delegateItem.isSelected ? Font.Medium : Font.Normal
                    elide: Text.ElideRight
                }

                Text {
                    id: checkIcon
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    visible: delegateItem.isSelected
                    font.family: "Material Symbols Rounded"
                    font.pointSize: 15
                    text: "\ue5ca"
                    color: root.themeColors.secondary
                }
            }
        }
    }
}
