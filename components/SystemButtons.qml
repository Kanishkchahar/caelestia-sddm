import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property real rectHeight: 76
    property real rectWidth: 120
    property real rectRadius: 24
    property real rectBigRadius: 24
    property int activeConfirmIndex: -1
    property int focusedIndex: -1
    property bool suspending: false
    readonly property bool hasActiveConfirm: activeConfirmIndex >= 0

    function cancelConfirm() {
        confirmTimer.stop();
        activeConfirmIndex = -1;
    }

    function activateFocused() {
        if (focusedIndex === 0) {
            sleepBtn.triggerAction();
        } else if (focusedIndex === 1) {
            rebootBtn.triggerAction();
        } else if (focusedIndex === 2) {
            powerBtn.triggerAction();
        }
    }

    Timer {
        id: sleepFeedbackTimer
        interval: 4000
        onTriggered: root.suspending = false
    }

    Timer {
        id: confirmTimer
        interval: 3000
        onTriggered: root.activeConfirmIndex = -1
    }

    anchors.fill: parent

    component ActionButton: Rectangle {
        id: btn

        required property int index
        required property string iconText
        required property string labelText
        required property string confirmText
        property bool needsConfirm: true
        property bool isDestructive: false
        property bool enabledAction: true
        signal triggered

        property bool hovered: false
        readonly property bool isFocused: root.focusedIndex === index
        readonly property bool confirming: needsConfirm && root.activeConfirmIndex === index

        function triggerAction() {
            if (!btn.enabledAction)
                return;
            if (!btn.needsConfirm || btn.confirming) {
                confirmTimer.stop();
                root.activeConfirmIndex = -1;
                btn.triggered();
            } else {
                root.activeConfirmIndex = btn.index;
                confirmTimer.restart();
            }
        }

        Layout.fillWidth: true
        Layout.preferredHeight: root.rectHeight
        radius: root.rectRadius
        color: confirming
            ? Qt.rgba(Qt.color(config.error).r, Qt.color(config.error).g, Qt.color(config.error).b, 0.28)
            : Qt.rgba(
                Math.min(1, Qt.color(config.subComponents).r + (hovered ? 0.14 : 0.08)),
                Math.min(1, Qt.color(config.subComponents).g + (hovered ? 0.14 : 0.08)),
                Math.min(1, Qt.color(config.subComponents).b + (hovered ? 0.14 : 0.08)),
                hovered ? 0.62 : 0.48
            )
        border.width: (confirming || isFocused) ? 1.5 : 1
        border.color: confirming
            ? config.error
            : isFocused
                ? config.primary
                : hovered
                    ? "#64ffffff"
                    : "#32ffffff"
        opacity: enabledAction ? 1.0 : 0.45
        scale: btnMouse.pressed && enabledAction ? 0.96 : (hovered && enabledAction ? 1.03 : 1.0)
        clip: true
        transform: Translate {
            y: btn.hovered && btn.enabledAction ? -2 : 0
            Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        }

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
        Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }

        // Top Specular Rim Highlight
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            anchors.topMargin: 1
            height: 1.2
            visible: !btn.confirming
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.5; color: btn.hovered ? "#72ffffff" : "#40ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 4
            visible: !btn.confirming

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: btn.iconText
                color: btn.isDestructive && btn.hovered ? config.error : config.secondary
                pointSize: 20

                Behavior on color { ColorAnimation { duration: 180 } }
            }

            Text {
                renderType: Text.QtRendering
                anchors.horizontalCenter: parent.horizontalCenter
                text: btn.labelText
                color: config.text
                opacity: 0.9
                font.family: "Rubik"
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }

        Text {
            renderType: Text.QtRendering
            anchors.centerIn: parent
            width: parent.width - 16
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: btn.confirmText
            color: config.error
            font.family: "Rubik"
            font.pixelSize: 12
            font.weight: Font.Medium
            visible: btn.confirming
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: btn.enabledAction
            cursorShape: btn.enabledAction ? Qt.PointingHandCursor : Qt.ArrowCursor
            onEntered: btn.hovered = true
            onExited: btn.hovered = false
            onClicked: btn.triggerAction()
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 12

        ActionButton {
            id: sleepBtn
            index: 0
            iconText: "\uef44"
            labelText: root.suspending ? "Sleeping..." : "Sleep"
            confirmText: "Sleep"
            needsConfirm: false
            enabledAction: (typeof sddm !== "undefined" ? sddm.canSuspend : true) && !root.suspending
            onTriggered: {
                root.suspending = true;
                sleepFeedbackTimer.restart();
                sddm.suspend();
            }
        }

        ActionButton {
            id: rebootBtn
            index: 1
            iconText: "\ue863"
            labelText: "Reboot"
            confirmText: "Confirm\nreboot"
            needsConfirm: true
            onTriggered: sddm.reboot()
        }

        ActionButton {
            id: powerBtn
            index: 2
            iconText: "\ue8ac"
            labelText: "Power"
            confirmText: "Confirm\npower off"
            needsConfirm: true
            isDestructive: true
            onTriggered: sddm.powerOff()
        }
    }
}
