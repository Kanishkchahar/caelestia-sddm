import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"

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
        Layout.fillHeight: true
        radius: Math.round(height / 2)
        color: confirming ? Qt.rgba(Qt.color(root.themeColors.error).r, Qt.color(root.themeColors.error).g, Qt.color(root.themeColors.error).b, 0.18)
            : (hovered || isFocused ? Qt.rgba(1, 1, 1, 0.10) : "transparent")
        border.width: isFocused || confirming ? 1 : 0
        border.color: confirming ? root.themeColors.error : isFocused ? root.themeColors.primary : "transparent"
        opacity: enabledAction ? 1.0 : 0.45
        scale: btnMouse.pressed && enabledAction ? 0.96 : 1.0
        clip: true

        Behavior on color { enabled: !root.reducedMotion; ColorAnimation { duration: 140 } }
        Behavior on border.color { enabled: !root.reducedMotion; ColorAnimation { duration: 140 } }
        Behavior on scale { enabled: !root.reducedMotion; SpringAnimation { spring: 6.5; damping: 0.85 } }

        Row {
            anchors.centerIn: parent
            spacing: 6
            visible: !btn.confirming

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.iconText
                color: btn.isDestructive && btn.hovered ? root.themeColors.error : root.themeColors.secondary
                pointSize: 15

                Behavior on color { enabled: !root.reducedMotion; ColorAnimation { duration: 180 } }
            }

            Text {
                renderType: Text.QtRendering
                anchors.verticalCenter: parent.verticalCenter
                text: btn.labelText
                color: root.themeColors.text
                opacity: btn.hovered ? 1.0 : 0.85
                font.family: "Rubik"
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        Text {
            renderType: Text.QtRendering
            anchors.centerIn: parent
            width: parent.width - 12
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: btn.confirmText
            color: root.themeColors.error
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

    Rectangle {
        anchors.fill: parent
        radius: Math.round(height / 2)
        color: Qt.rgba(
            Qt.color(root.themeColors.subComponents).r,
            Qt.color(root.themeColors.subComponents).g,
            Qt.color(root.themeColors.subComponents).b,
            0.72
        )
        border.width: 1
        border.color: "#22ffffff"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 4
            spacing: 4

            ActionButton {
                id: sleepBtn
                index: 0
                iconText: "\uef44"
                labelText: root.suspending ? "Sleeping..." : "Sleep"
                confirmText: "Sleep"
                needsConfirm: false
                enabledAction: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true) && !root.suspending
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
                confirmText: "Confirm?"
                needsConfirm: true
                onTriggered: sddm.reboot()
            }

            ActionButton {
                id: powerBtn
                index: 2
                iconText: "\ue8ac"
                labelText: "Power"
                confirmText: "Confirm?"
                needsConfirm: true
                isDestructive: true
                onTriggered: sddm.powerOff()
            }
        }
    }
}
