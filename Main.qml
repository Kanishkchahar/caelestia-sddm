import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Window
import "components"

Rectangle {
    id: root

    property bool ap: config.ap === "true"
    property bool sessionPickerEnabled: config.sessionPicker === "true"
    property string avatarShape: {
        const shape = config.AvatarShape || "hexagon";
        return (shape !== "hexagon" && shape !== "circle") ? "hexagon" : shape;
    }
    property bool firstInput: false
    property bool loading: false
    property bool loginFailed: false
    property string buffer
    property real cardScale: {
        const val = parseFloat(config.cardScale);
        return (!isNaN(val) && val > 0.1) ? val : 1.0;
    }
    readonly property real responsiveScale: Math.min(root.width / 1920, root.height / 1080)
    property real mainCardBlurAmount: isNaN(parseFloat(config.mainCardBlurAmount)) ? 0.65 : parseFloat(config.mainCardBlurAmount)
    property real mainCardComponentsOpacity: {
        const value = parseFloat(config.mainCardComponentsOpacity);
        if (isNaN(value))
            return 0.72;
        return Math.max(0.2, Math.min(1.0, value));
    }
    property bool capsLockOn: false
    property bool mainCardBgBlur: config.mainCardBgBlur !== "false"
    property string themeLayout: config.layout === "minimal" ? "minimal" : "bento"
    property bool backgroundDriftEnabled: config.backgroundDrift !== "false"
    property int sessionIndex: sessionModel ? sessionModel.lastIndex : 0

    width: 1920
    height: 1080
    color: "#131313"

    Timer {
        id: loginErrorTimer
        interval: 3000
        onTriggered: root.loginFailed = false
    }

    Connections {
        function onLoginFailed() {
            root.buffer = "";
            root.loading = false;
            root.loginFailed = true;
            loginErrorTimer.restart();
            inputRect.shake();
        }

        function onLoginSucceeded() {
            root.loading = false;
            root.loginFailed = false;
            loginErrorTimer.stop();
        }

        target: sddm
    }

    AnimatedImage {
        id: background

        anchors.fill: parent
        source: "assets/background"
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        onStatusChanged: {
            if (status === Image.Error)
                console.log("Background missing, using fallback color");
        }

        Loader {
            id: videoLoader

            anchors.fill: parent
            active: config.backgroundVideoEnabled === "true"
            source: "components/VideoBackground.qml"
        }

        SequentialAnimation on scale {
            running: root.backgroundDriftEnabled && !(videoLoader.item && videoLoader.item.isActive)
            loops: Animation.Infinite

            NumberAnimation {
                from: 1.0
                to: 1.04
                duration: 18000
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                from: 1.04
                to: 1.0
                duration: 18000
                easing.type: Easing.InOutSine
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#55000000" }
                GradientStop { position: 0.35; color: "#10000000" }
                GradientStop { position: 0.65; color: "#10000000" }
                GradientStop { position: 1.0; color: "#66000000" }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: root.buffer.length > 0 ? 0.36 : 0.2

            Behavior on opacity {
                NumberAnimation {
                    duration: 320
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Item {
        id: keylogger

        focus: true
        Keys.onPressed: function (event) {
            if (event.key === Qt.Key_Escape) {
                root.buffer = "";
                return;
            }
            if (event.key === Qt.Key_CapsLock) {
                root.capsLockOn = !root.capsLockOn;
                return;
            }
            if (event.key === Qt.Key_Tab)
                return;

            if (event.key === Qt.Key_Right) {
                if (userModel && userModel.count > 1 && userPicker.currentIndex < userModel.count - 1)
                    userPicker.currentIndex += 1;

                return;
            }
            if (event.key === Qt.Key_Left) {
                if (userModel && userModel.count > 1 && userPicker.currentIndex > 0)
                    userPicker.currentIndex -= 1;

                return;
            }
            if (event.key === Qt.Key_Up) {
                if (sessionPickerBtn.selectedIndex < sessionPickerBtn.count - 1)
                    sessionPickerBtn.selectedIndex += 1;

                return;
            }
            if (event.key === Qt.Key_Down) {
                if (sessionPickerBtn.selectedIndex > 0)
                    sessionPickerBtn.selectedIndex -= 1;

                return;
            }
            if (event.key === Qt.Key_Backspace) {
                if (event.modifiers & Qt.ControlModifier)
                    root.buffer = "";
                else
                    root.buffer = root.buffer.slice(0, -1);
                return;
            }
            if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
                if (root.buffer.length === 0 || root.loading)
                    return;
                root.loginFailed = false;
                loginErrorTimer.stop();
                sddm.login(userPicker.currentText, root.buffer, root.sessionIndex);
                root.buffer = "";
                root.loading = true;
                return;
            }
            if (event.text.length > 0 && event.text.charCodeAt(0) >= 32) {
                root.loginFailed = false;
                loginErrorTimer.stop();
                root.buffer += event.text;
            }
        }
    }

    MultiEffect {
        blurEnabled: root.mainCardBgBlur
        source: background
        blur: root.buffer.length > 0 ? Math.min(1.0, root.mainCardBlurAmount) : Math.min(0.65, root.mainCardBlurAmount * 0.45)
        autoPaddingEnabled: false
        blurMultiplier: 1
        blurMax: 64
        anchors.fill: background

        Behavior on blur {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }
    }

    FontLoader {
        id: googleSansFlex

        source: "assets/google-sans-flex/GoogleSansFlex.ttf"
    }

    Item {
        id: stage

        property real introOpacity: 0
        property real heroOffset: -20
        property real centerOffset: 24
        property real dockOffset: 28

        width: 1920
        height: 1080
        anchors.centerIn: parent
        scale: root.cardScale * root.responsiveScale
        opacity: introOpacity

        component BentoCard: Rectangle {
            id: card
            readonly property alias cardHovered: cardHover.hovered

            Layout.fillWidth: true
            radius: 28
            color: "transparent"
            border.width: 1
            border.color: cardHover.hovered ? "#68ffffff" : "#34ffffff"
            scale: cardHover.hovered ? 1.02 : 1.0
            clip: true
            transform: Translate {
                y: cardHover.hovered ? -3 : 0
                Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            Behavior on border.color { ColorAnimation { duration: 110 } }
            Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }

            // macOS Frosted Glass Base + Vibrancy Gradient
            Rectangle {
                anchors.fill: parent
                radius: card.radius
                z: -2
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop {
                        position: 0.0
                        color: Qt.rgba(
                            Math.min(1, Qt.color(config.subComponents).r + (cardHover.hovered ? 0.16 : 0.10)),
                            Math.min(1, Qt.color(config.subComponents).g + (cardHover.hovered ? 0.16 : 0.10)),
                            Math.min(1, Qt.color(config.subComponents).b + (cardHover.hovered ? 0.16 : 0.10)),
                            cardHover.hovered ? 0.58 : 0.44
                        )
                    }
                    GradientStop {
                        position: 0.45
                        color: Qt.rgba(
                            Qt.color(config.subComponents).r,
                            Qt.color(config.subComponents).g,
                            Qt.color(config.subComponents).b,
                            cardHover.hovered ? 0.50 : 0.38
                        )
                    }
                    GradientStop {
                        position: 1.0
                        color: Qt.rgba(
                            Math.max(0, Qt.color(config.subComponents).r - 0.02),
                            Math.max(0, Qt.color(config.subComponents).g - 0.02),
                            Math.max(0, Qt.color(config.subComponents).b - 0.02),
                            cardHover.hovered ? 0.64 : 0.52
                        )
                    }
                }
            }

            // macOS Top Specular Rim Highlight
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                anchors.topMargin: 1
                height: 1.5
                z: 10
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00ffffff" }
                    GradientStop { position: 0.5; color: cardHover.hovered ? "#80ffffff" : "#48ffffff" }
                    GradientStop { position: 1.0; color: "#00ffffff" }
                }
            }

            HoverHandler {
                id: cardHover
            }
        }

        Component.onCompleted: introAnim.start()

        ParallelAnimation {
            id: introAnim

            NumberAnimation {
                target: stage
                property: "introOpacity"
                to: 1.0
                duration: 420
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: stage
                property: "heroOffset"
                to: 0
                duration: 520
                easing.type: Easing.OutExpo
            }

            NumberAnimation {
                target: stage
                property: "centerOffset"
                to: 0
                duration: 540
                easing.type: Easing.OutExpo
            }

            NumberAnimation {
                target: stage
                property: "dockOffset"
                to: 0
                duration: 580
                easing.type: Easing.OutExpo
            }
        }

        // ── Top-Center Hero Clock ──────────────────────────────────────────
        Item {
            id: heroSection

            property date currentTime: new Date()
            property string day: Qt.formatDateTime(currentTime, "dddd").toUpperCase()
            property string date: Qt.formatDateTime(currentTime, "d MMM").toUpperCase()
            property string greeting: {
                const h = currentTime.getHours();
                if (h >= 5 && h < 12)
                    return "GOOD MORNING";
                if (h >= 12 && h < 17)
                    return "GOOD AFTERNOON";
                if (h >= 17 && h < 22)
                    return "GOOD EVENING";
                return "GOOD NIGHT";
            }

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 56
            width: 700
            height: 290
            transform: Translate { y: stage.heroOffset }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: heroSection.currentTime = new Date()
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                color: config.secondary
                opacity: 0.85
                text: heroSection.greeting
                font.pixelSize: 13
                font.letterSpacing: 4.5
                font.family: googleSansFlex.name
                font.weight: Font.Medium
            }

            MainClock {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 122
                currentTime: heroSection.currentTime
                firstInput: root.firstInput
                mainCardComponentsOpacity: root.mainCardComponentsOpacity
                ap: root.ap
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 224
                color: config.text
                opacity: 0.88
                text: heroSection.day + "  •  " + heroSection.date + "  •  " + Qt.formatTime(heroSection.currentTime, "ss") + "s"
                font.pixelSize: 18
                font.letterSpacing: 3
                font.family: googleSansFlex.name
                font.weight: Font.DemiBold
                font.capitalization: Font.AllUppercase
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.ap = !root.ap
            }
        }

        SequentialAnimation {
            id: pulseWaveAnim

            ParallelAnimation {
                SequentialAnimation {
                    NumberAnimation { target: yearCard; property: "scale"; to: 1.035; duration: 150; easing.type: Easing.OutCubic }
                    SpringAnimation { target: yearCard; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
                SequentialAnimation {
                    PauseAnimation { duration: 45 }
                    NumberAnimation { target: calendarCard; property: "scale"; to: 1.035; duration: 150; easing.type: Easing.OutCubic }
                    SpringAnimation { target: calendarCard; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
                SequentialAnimation {
                    PauseAnimation { duration: 90 }
                    NumberAnimation { target: fetchCard; property: "scale"; to: 1.035; duration: 150; easing.type: Easing.OutCubic }
                    SpringAnimation { target: fetchCard; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
                SequentialAnimation {
                    PauseAnimation { duration: 110 }
                    NumberAnimation { target: avatarWidget; property: "scale"; to: 1.06; duration: 170; easing.type: Easing.OutCubic }
                    SpringAnimation { target: avatarWidget; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
                SequentialAnimation {
                    PauseAnimation { duration: 135 }
                    NumberAnimation { target: analogClockCard; property: "scale"; to: 1.035; duration: 150; easing.type: Easing.OutCubic }
                    SpringAnimation { target: analogClockCard; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
                SequentialAnimation {
                    PauseAnimation { duration: 175 }
                    NumberAnimation { target: topRightRect; property: "scale"; to: 1.035; duration: 150; easing.type: Easing.OutCubic }
                    SpringAnimation { target: topRightRect; property: "scale"; to: 1.0; spring: 6.5; damping: 0.72 }
                }
            }
        }

        // ── Top-Left Zone (Status Pill + Year Progress) ───────────────────
        ColumnLayout {
            visible: root.themeLayout === "bento"
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: 36
            anchors.leftMargin: 44
            width: 390
            spacing: 12
            transform: Translate { y: stage.heroOffset }

            Rectangle {
                id: statusPill

                property bool layoutHovered: false
                readonly property string layoutName: {
                    if (typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 0) {
                        const l = keyboard.layouts[keyboard.currentLayout];
                        return (l && l.shortName ? l.shortName : "US").toUpperCase();
                    }
                    return "US";
                }
                readonly property bool canCycleLayout: typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 1

                Layout.preferredWidth: statusRow.implicitWidth + 28
                Layout.preferredHeight: 40
                radius: 20
                color: statusPillHover.hovered
                    ? Qt.rgba(Math.min(1, Qt.color(config.subComponents).r + 0.12), Math.min(1, Qt.color(config.subComponents).g + 0.12), Math.min(1, Qt.color(config.subComponents).b + 0.12), 0.68)
                    : Qt.rgba(Math.min(1, Qt.color(config.subComponents).r + 0.07), Math.min(1, Qt.color(config.subComponents).g + 0.07), Math.min(1, Qt.color(config.subComponents).b + 0.07), 0.54)
                border.width: 1
                border.color: statusPillHover.hovered ? "#58ffffff" : "#30ffffff"
                scale: statusPillHover.hovered ? 1.025 : 1.0

                Behavior on color { ColorAnimation { duration: 180 } }
                Behavior on border.color { ColorAnimation { duration: 180 } }
                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                HoverHandler {
                    id: statusPillHover
                }

            Row {
                id: statusRow
                anchors.centerIn: parent
                spacing: 10

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: config.onSuccess

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { from: 1.0; to: 0.4; duration: 1800; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.4; to: 1.0; duration: 1800; easing.type: Easing.InOutSine }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: config.host || "localhost"
                    color: config.text
                    opacity: 0.88
                    font.family: "CaskaydiaCove NF"
                    font.pointSize: 9
                    font.bold: true
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 14
                    color: "#28ffffff"
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: layoutText.implicitWidth + 14
                    height: 22
                    radius: 8
                    color: statusPill.layoutHovered && statusPill.canCycleLayout ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.08)
                    border.width: 1
                    border.color: "#1effffff"

                    Text {
                        id: layoutText
                        anchors.centerIn: parent
                        text: statusPill.layoutName
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pointSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: statusPill.canCycleLayout
                        cursorShape: statusPill.canCycleLayout ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onEntered: statusPill.layoutHovered = true
                        onExited: statusPill.layoutHovered = false
                        onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                    }
                }

                Rectangle {
                    visible: root.capsLockOn
                    anchors.verticalCenter: parent.verticalCenter
                    width: capsBadgeText.implicitWidth + 12
                    height: 22
                    radius: 8
                    color: Qt.rgba(Qt.color(config.secondary).r, Qt.color(config.secondary).g, Qt.color(config.secondary).b, 0.22)
                    border.width: 1
                    border.color: config.secondary

                    Text {
                        id: capsBadgeText
                        anchors.centerIn: parent
                        text: "CAPS"
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pointSize: 8
                        font.bold: true
                    }
                }
            }
            }

            BentoCard {
                id: yearCard
                Layout.preferredHeight: 106

                YearProgressCard {
                    anchors.fill: parent
                    currentTime: heroSection.currentTime
                }
            }
        }

        // ── Top-Right Zone (Keyboard Hints Pill + Analog Clock) ───────────
        ColumnLayout {
            visible: root.themeLayout === "bento"
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 36
            anchors.rightMargin: 44
            width: 390
            spacing: 12
            transform: Translate { y: stage.heroOffset }

            Rectangle {
                Layout.alignment: Qt.AlignRight
                Layout.preferredWidth: hintsRow.implicitWidth + 24
                Layout.preferredHeight: 40
                radius: 20
                color: hintsPillHover.hovered
                    ? Qt.rgba(Math.min(1, Qt.color(config.subComponents).r + 0.12), Math.min(1, Qt.color(config.subComponents).g + 0.12), Math.min(1, Qt.color(config.subComponents).b + 0.12), 0.68)
                    : Qt.rgba(Math.min(1, Qt.color(config.subComponents).r + 0.07), Math.min(1, Qt.color(config.subComponents).g + 0.07), Math.min(1, Qt.color(config.subComponents).b + 0.07), 0.54)
                border.width: 1
                border.color: hintsPillHover.hovered ? "#58ffffff" : "#30ffffff"
                scale: hintsPillHover.hovered ? 1.025 : 1.0

                Behavior on color { ColorAnimation { duration: 180 } }
                Behavior on border.color { ColorAnimation { duration: 180 } }
                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                HoverHandler {
                    id: hintsPillHover
                }

            Row {
                id: hintsRow
                anchors.centerIn: parent
                spacing: 12

                Repeater {
                    model: [
                        { key: "Enter", label: "Login", action: "login" },
                        { key: "Esc", label: "Clear", action: "clear" },
                        { key: "↑↓", label: "Session", action: "session" }
                    ]

                    Item {
                        id: hintItem
                        required property var modelData
                        property bool hovered: false
                        width: hintContentRow.implicitWidth
                        height: 22

                        Row {
                            id: hintContentRow
                            anchors.centerIn: parent
                            spacing: 6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: keyText.implicitWidth + 12
                                height: 22
                                radius: 7
                                color: hintItem.hovered ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.08)
                                border.width: 1
                                border.color: hintItem.hovered ? "#40ffffff" : "#1effffff"

                                Text {
                                    id: keyText
                                    anchors.centerIn: parent
                                    text: hintItem.modelData.key
                                    color: config.secondary
                                    font.family: "CaskaydiaCove NF"
                                    font.pointSize: 9
                                    font.bold: true
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: hintItem.modelData.label
                                color: config.text
                                opacity: hintItem.hovered ? 1.0 : 0.85
                                font.family: "Rubik"
                                font.pointSize: 9
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: hintItem.hovered = true
                            onExited: hintItem.hovered = false
                            onClicked: {
                                if (hintItem.modelData.action === "clear") {
                                    root.buffer = "";
                                } else if (hintItem.modelData.action === "session" && sessionPickerBtn.count > 0) {
                                    sessionPickerBtn.selectedIndex = (sessionPickerBtn.selectedIndex + 1) % sessionPickerBtn.count;
                                } else if (hintItem.modelData.action === "login" && root.buffer.length > 0 && !root.loading) {
                                    root.loginFailed = false;
                                    loginErrorTimer.stop();
                                    sddm.login(userPicker.currentText, root.buffer, root.sessionIndex);
                                    root.buffer = "";
                                    root.loading = true;
                                }
                            }
                        }
                    }
                }
            }
            }

            BentoCard {
                id: analogClockCard
                Layout.preferredHeight: 128

                AnalogClockCard {
                    anchors.fill: parent
                    currentTime: heroSection.currentTime
                    apEnabled: root.ap
                    onToggleAp: root.ap = !root.ap
                }
            }
        }

        // ── Center Focus Stack (Avatar + Username + Password + Session) ────
        ColumnLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: heroSection.bottom
            anchors.topMargin: 28
            spacing: 12
            transform: Translate { y: stage.centerOffset }

            Avatar {
                id: avatarWidget
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 236
                Layout.preferredHeight: 236
                avatarShape: root.avatarShape
                onToggleShape: root.avatarShape = (root.avatarShape === "hexagon" ? "circle" : "hexagon")
                scale: avatarWidget.hovered ? 1.03 : 1.0

                Behavior on scale {
                    SpringAnimation {
                        spring: 4.5
                        damping: 0.45
                    }
                }
            }

            Rectangle {
                property bool hovered: false
                readonly property bool canSwitchUser: userModel && userModel.count > 1

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 0
                implicitWidth: userRow.implicitWidth + 28
                implicitHeight: 32
                radius: 16
                color: userPillHover.hovered
                    ? Qt.rgba(Qt.color(config.subComponents).r, Qt.color(config.subComponents).g, Qt.color(config.subComponents).b, 0.78)
                    : Qt.rgba(Qt.color(config.subComponents).r, Qt.color(config.subComponents).g, Qt.color(config.subComponents).b, 0.64)
                border.width: 1
                border.color: userPillHover.hovered ? "#48ffffff" : "#2cffffff"
                scale: userPillHover.hovered ? 1.04 : 1.0

                Behavior on color { ColorAnimation { duration: 160 } }
                Behavior on border.color { ColorAnimation { duration: 160 } }
                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                HoverHandler {
                    id: userPillHover
                }

                Row {
                    id: userRow
                    anchors.centerIn: parent
                    spacing: 7

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\ue7fd"
                        color: config.secondary
                        pointSize: 13
                    }

                    Text {
                        id: userLabel
                        anchors.verticalCenter: parent.verticalCenter
                        text: "@" + userPicker.currentText
                        color: config.text
                        opacity: 0.94
                        font.family: "CaskaydiaCove NF"
                        font.pointSize: 10
                        font.bold: true
                        font.letterSpacing: 0.5
                    }

                    Text {
                        visible: parent.parent.canSwitchUser
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⇄"
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pointSize: 10
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: parent.canSwitchUser
                    cursorShape: parent.canSwitchUser ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onEntered: parent.hovered = true
                    onExited: parent.hovered = false
                    onClicked: userPicker.currentIndex = (userPicker.currentIndex + 1) % userModel.count
                }
            }

            PasswordInput {
                id: inputRect

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 2
                mainCardComponentsOpacity: root.mainCardComponentsOpacity
                firstInput: root.firstInput
                isLoading: root.loading
                buffer: root.buffer
                currentUser: userPicker.currentText
                currentSession: root.sessionIndex
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.loginFailed ? "Incorrect password" : "Caps Lock is activated!"
                font.pointSize: 9
                font.family: "Rubik"
                color: root.loginFailed ? config.error : config.secondary
                opacity: (root.loginFailed || root.capsLockOn) ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }
                }
            }

            SessionPicker {
                id: sessionPickerBtn

                z: 10
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 4
                selectedIndex: sessionModel ? sessionModel.lastIndex : 0
                visible: root.sessionPickerEnabled
                scale: sessionHover.hovered ? 1.02 : 1.0
                onSelectedIndexChanged: {
                    root.sessionIndex = sessionPickerBtn.selectedIndex;
                }

                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                HoverHandler {
                    id: sessionHover
                }
            }
        }

        // ── Bottom-Left Floating Calendar + System Fetch Dock ──────────────
        ColumnLayout {
            visible: root.themeLayout === "bento"
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 44
            anchors.bottomMargin: 40
            width: 390
            spacing: 12
            transform: Translate { y: stage.dockOffset }

            BentoCard {
                id: calendarCard
                Layout.preferredHeight: 236

                FocusCalendar {
                    anchors.fill: parent
                }
            }

            BentoCard {
                id: fetchCard
                Layout.preferredHeight: 274

                CaelestiaFetch {
                    anchors.fill: parent
                    firstInput: root.firstInput
                    currentUser: userPicker.currentText
                    currentSession: sessionPickerBtn.currentText
                    rectHeight: fetchCard.height
                }
            }
        }

        // ── Bottom-Right Floating Controls + Quote + Power Dock ────────────
        ColumnLayout {
            visible: root.themeLayout === "bento"
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 44
            anchors.bottomMargin: 40
            width: 390
            spacing: 12
            transform: Translate { y: stage.dockOffset }

            BentoCard {
                id: controlsCard
                Layout.preferredHeight: 154

                QuickControls {
                    anchors.fill: parent
                    currentTime: heroSection.currentTime
                    apEnabled: root.ap
                    blurEnabled: root.mainCardBgBlur
                    pulseRunning: pulseWaveAnim.running
                    avatarShape: root.avatarShape
                    onToggleAp: root.ap = !root.ap
                    onToggleBlur: root.mainCardBgBlur = !root.mainCardBgBlur
                    onTriggerPulse: {
                        pulseWaveAnim.restart();
                        quoteWidget.nextQuote();
                    }
                    onToggleAvatarShape: root.avatarShape = (root.avatarShape === "hexagon" ? "circle" : "hexagon")
                }
            }

            BentoCard {
                id: topRightRect
                Layout.preferredHeight: 310

                RandomQuote {
                    id: quoteWidget
                    maxWidth: topRightRect.width - 48
                    color: config.text
                    hovered: topRightRect.cardHovered
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: quoteWidget.nextQuote()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                color: "transparent"

                SystemButtons {
                    anchors.fill: parent
                    rectHeight: 74
                    rectWidth: 122
                    rectRadius: 24
                    rectBigRadius: 24
                }
            }
        }
    }

    ComboBox {
        id: userPicker

        visible: false
        model: userModel
        currentIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
        textRole: "name"
    }
}
