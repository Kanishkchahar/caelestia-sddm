import QtQuick

Item {
    id: root

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"

    property int activeConfirmIndex: -1
    property int focusedIndex: -1
    property bool suspending: false
    readonly property bool hasActiveConfirm: activeConfirmIndex >= 0
    readonly property bool pointerOverAction: sleepBtn.hovered || rebootBtn.hovered || powerBtn.hovered

    implicitWidth: actions.implicitWidth
    implicitHeight: actions.implicitHeight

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

    component ActionButton: Rectangle {
        id: button

        required property int index
        required property string iconText
        required property string labelText
        property string confirmText
        property string statusText
        property bool actionAvailable: true
        signal triggered

        readonly property bool focused: root.focusedIndex === index
        readonly property bool confirming: root.activeConfirmIndex === index
        readonly property string hint: confirming ? confirmText : (statusText || labelText)
        readonly property alias hovered: hitArea.containsMouse
        readonly property bool showHint: confirming || (!root.hasActiveConfirm
            && (hovered || (!root.pointerOverAction && (statusText.length > 0 || (focused && !root.suspending)))))

        function triggerAction() {
            if (!enabled || !actionAvailable)
                return;
            if (confirmText.length === 0 || confirming) {
                root.cancelConfirm();
                triggered();
            } else {
                root.activeConfirmIndex = index;
                confirmTimer.restart();
            }
        }

        Accessible.role: Accessible.Button
        Accessible.name: hint
        Accessible.focusable: actionAvailable
        Accessible.focused: focused
        Accessible.onPressAction: triggerAction()

        width: 48
        height: width
        radius: width / 2
        color: confirming ? Qt.tint(root.themeColors.subComponents, "#44d6505b")
            : (hovered || focused ? Qt.lighter(root.themeColors.subComponents, 1.45)
                : root.themeColors.subComponents)
        border.width: 1
        border.color: confirming ? root.themeColors.error
            : (focused ? root.themeColors.primary : root.themeColors.outline)

        Behavior on color { enabled: !root.reducedMotion; ColorAnimation { duration: 140 } }
        Behavior on border.color { enabled: !root.reducedMotion; ColorAnimation { duration: 140 } }

        MaterialIcon {
            anchors.centerIn: parent
            text: button.iconText
            color: button.confirming ? root.themeColors.error : root.themeColors.text
            opacity: button.actionAvailable ? 1 : 0.45
            pointSize: 16
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: 10
            width: hintLabel.implicitWidth + 20
            height: 28
            radius: 8
            color: root.themeColors.subComponents
            border.width: 1
            border.color: button.confirming ? root.themeColors.error : root.themeColors.outline
            visible: button.showHint

            Text {
                id: hintLabel
                anchors.centerIn: parent
                text: button.hint
                color: button.confirming ? root.themeColors.error : root.themeColors.text
                font.family: "Rubik"
                font.pixelSize: 13
            }
        }

        MouseArea {
            id: hitArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: button.actionAvailable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: button.triggerAction()
        }
    }

    Row {
        id: actions
        spacing: 12

        ActionButton {
            id: sleepBtn
            index: 0
            iconText: "\uef44"
            labelText: actionAvailable ? "Sleep" : "Sleep unavailable"
            statusText: root.suspending ? "Sleeping…" : ""
            actionAvailable: sddm.canSuspend && !root.suspending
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
            confirmText: "Confirm reboot"
            onTriggered: sddm.reboot()
        }

        ActionButton {
            id: powerBtn
            index: 2
            iconText: "\ue8ac"
            labelText: "Power off"
            confirmText: "Confirm power off"
            onTriggered: sddm.powerOff()
        }
    }
}
