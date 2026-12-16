import QtQuick
import QtQuick.Controls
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
    property bool loading: false
    property bool loginFailed: false
    property string buffer
    property real cardScale: {
        const val = parseFloat(config.cardScale);
        return (!isNaN(val) && val > 0.1) ? val : 1.0;
    }
    readonly property real responsiveScale: Math.min(root.width / 1920, root.height / 1080)
    property real mainCardComponentsOpacity: {
        const value = parseFloat(config.mainCardComponentsOpacity);
        if (isNaN(value))
            return 0.72;
        return Math.max(0.2, Math.min(1.0, value));
    }
    property bool capsLockOn: false
    property string themeLayout: config.layout === "minimal" ? "minimal" : "bento"
    readonly property bool wideLayout: root.width >= 1280 && root.height >= 720
    readonly property bool showBentoWidgets: root.themeLayout === "bento" && root.wideLayout
    readonly property bool showCenteredControls: root.themeLayout === "bento" && !root.wideLayout
    property bool backgroundDriftEnabled: config.backgroundDrift !== "false"
    property int sessionIndex: sessionModel ? sessionModel.lastIndex : 0
    property bool bgDimmed: false
    property bool isIdle: false
    property bool showShortcuts: false
    property int powerFocusIndex: -1
    readonly property bool typingFocus: root.buffer.length > 0
    readonly property real dockOpacity: root.isIdle ? 0.18 : 1.0
    readonly property real centerIdleOpacity: (root.isIdle && !root.typingFocus) ? 0.45 : 1.0

    function wakeUp() {
        if (root.isIdle)
            root.isIdle = false;
        idleTimer.restart();
    }

    function submitLogin() {
        if (root.buffer.length === 0 || root.loading)
            return;
        root.loginFailed = false;
        loginErrorTimer.stop();
        sddm.login(userPicker.currentText, root.buffer, root.sessionIndex);
        root.buffer = "";
        root.loading = true;
    }

    // Match the active display; the 1080p design stage scales uniformly to fit.
    width: Screen.width > 0 ? Screen.width : 2560
    height: Screen.height > 0 ? Screen.height : 1440
    color: "#131313"

    Timer {
        id: loginErrorTimer
        interval: 3000
        onTriggered: root.loginFailed = false
    }

    Timer {
        id: idleTimer
        interval: 30000
        running: true
        onTriggered: {
            if (root.buffer.length === 0 && !root.loading)
                root.isIdle = true;
        }
    }

    HoverHandler {
        onPointChanged: root.wakeUp()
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
                GradientStop { position: 0.0; color: "#26000000" }
                GradientStop { position: 0.35; color: "#08000000" }
                GradientStop { position: 0.65; color: "#08000000" }
                GradientStop { position: 1.0; color: "#33000000" }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: root.bgDimmed ? 0.28 : 0.06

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
            root.wakeUp();
            if (event.key === Qt.Key_Escape) {
                if (dinoGame.playFocused) {
                    dinoGame.playFocused = false;
                    return;
                }
                if (root.showShortcuts) {
                    root.showShortcuts = false;
                    return;
                }
                if (sessionPickerBtn.expanded) {
                    sessionPickerBtn.expanded = false;
                    return;
                }
                if (bentoSystemButtons.hasActiveConfirm || compactSystemButtons.hasActiveConfirm) {
                    bentoSystemButtons.cancelConfirm();
                    compactSystemButtons.cancelConfirm();
                    return;
                }
                if (root.powerFocusIndex >= 0) {
                    root.powerFocusIndex = -1;
                    return;
                }
                root.buffer = "";
                return;
            }
            if (event.key === Qt.Key_CapsLock) {
                root.capsLockOn = !root.capsLockOn;
                return;
            }
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                const backwards = (event.key === Qt.Key_Backtab) || (event.modifiers & Qt.ShiftModifier);
                if (backwards) {
                    root.powerFocusIndex = root.powerFocusIndex <= -1 ? 2 : root.powerFocusIndex - 1;
                } else {
                    root.powerFocusIndex = root.powerFocusIndex >= 2 ? -1 : root.powerFocusIndex + 1;
                }
                return;
            }

            if (event.key === Qt.Key_Right) {
                if (userModel && userModel.count > 1)
                    userPicker.currentIndex = (userPicker.currentIndex + 1) % userModel.count;

                return;
            }
            if (event.key === Qt.Key_Left) {
                if (userModel && userModel.count > 1)
                    userPicker.currentIndex = (userPicker.currentIndex - 1 + userModel.count) % userModel.count;

                return;
            }
            if ((event.key === Qt.Key_Space || event.key === Qt.Key_Up) && dinoGame.playFocused) {
                dinoGame.startOrJump();
                return;
            }
            if (event.key === Qt.Key_Up) {
                if (sessionPickerBtn.count > 1)
                    sessionPickerBtn.selectedIndex = (sessionPickerBtn.selectedIndex + 1) % sessionPickerBtn.count;

                return;
            }
            if (event.key === Qt.Key_Down) {
                if (sessionPickerBtn.count > 1)
                    sessionPickerBtn.selectedIndex = (sessionPickerBtn.selectedIndex - 1 + sessionPickerBtn.count) % sessionPickerBtn.count;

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
                if (sessionPickerBtn.expanded) {
                    sessionPickerBtn.expanded = false;
                    return;
                }
                if (root.powerFocusIndex >= 0) {
                    if (root.showBentoWidgets)
                        bentoSystemButtons.activateFocused();
                    else
                        compactSystemButtons.activateFocused();
                    return;
                }
                root.submitLogin();
                return;
            }
            if (event.key === Qt.Key_Space && root.powerFocusIndex >= 0) {
                if (root.showBentoWidgets)
                    bentoSystemButtons.activateFocused();
                else
                    compactSystemButtons.activateFocused();
                return;
            }
            if (event.text.length > 0 && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127 && !(event.modifiers & Qt.ControlModifier) && !(event.modifiers & Qt.AltModifier)) {
                dinoGame.playFocused = false;
                root.powerFocusIndex = -1;
                if (/^[a-zA-Z]$/.test(event.text)) {
                    const shiftHeld = !!(event.modifiers & Qt.ShiftModifier);
                    const isUpper = event.text === event.text.toUpperCase();
                    root.capsLockOn = shiftHeld ? !isUpper : isUpper;
                }
                root.loginFailed = false;
                loginErrorTimer.stop();
                root.buffer += event.text;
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
            property bool interactiveCard: false
            readonly property alias cardHovered: cardHover.hovered

            Layout.fillWidth: true
            radius: 24
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(
                        Math.min(1, Qt.color(config.subComponents).r + 0.03),
                        Math.min(1, Qt.color(config.subComponents).g + 0.03),
                        Math.min(1, Qt.color(config.subComponents).b + 0.03),
                        card.interactiveCard && cardHover.hovered ? 0.52 : 0.42
                    )
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(
                        Qt.color(config.subComponents).r,
                        Qt.color(config.subComponents).g,
                        Qt.color(config.subComponents).b,
                        card.interactiveCard && cardHover.hovered ? 0.38 : 0.28
                    )
                }
            }
            border.width: 1
            border.color: interactiveCard && cardHover.hovered ? "#66ffffff" : "#26ffffff"
            scale: interactiveCard && cardHover.hovered ? 1.02 : 1.0
            clip: true
            transform: Translate {
                y: card.interactiveCard && cardHover.hovered ? -3 : 0
                Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            Behavior on border.color { ColorAnimation { duration: 180 } }
            Behavior on scale { SpringAnimation { spring: 6.5; damping: 0.85 } }

            // Soft top specular rim highlight
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                anchors.topMargin: 1
                height: 1.2
                z: 10
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00ffffff" }
                    GradientStop { position: 0.5; color: card.interactiveCard && cardHover.hovered ? "#78ffffff" : "#34ffffff" }
                    GradientStop { position: 1.0; color: "#00ffffff" }
                }
            }

            HoverHandler {
                id: cardHover
            }
        }

        // Dismiss open popups (SessionPicker / Shortcuts) when clicking anywhere outside
        MouseArea {
            anchors.fill: parent
            z: 5
            enabled: sessionPickerBtn.expanded || root.showShortcuts
            visible: enabled
            onClicked: {
                sessionPickerBtn.expanded = false;
                root.showShortcuts = false;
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

        // ── Top-Left Corner (Status Pill + Caelestia Fetch) ───────────────
        ColumnLayout {
            visible: root.showBentoWidgets
            opacity: root.dockOpacity
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: 36
            anchors.leftMargin: 48
            width: 400
            spacing: 12
            transform: Translate { y: stage.heroOffset }

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            Rectangle {
                id: statusPill
                Layout.preferredWidth: statusRow.implicitWidth + 28
                Layout.preferredHeight: 40

                property bool layoutHovered: false
                readonly property string layoutName: {
                    if (typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 0) {
                        const l = keyboard.layouts[keyboard.currentLayout];
                        return (l && l.shortName ? l.shortName : "US").toUpperCase();
                    }
                    return "US";
                }
                readonly property bool canCycleLayout: typeof keyboard !== "undefined" && keyboard.layouts && keyboard.layouts.length > 1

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

                HoverHandler { id: statusPillHover }

                Row {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 10

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: 4
                        color: Qt.lighter(config.onSuccess, 3.4)

                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.4; duration: 1800; easing.type: Easing.InOutSine }
                            NumberAnimation { from: 0.4; to: 1.0; duration: 1800; easing.type: Easing.InOutSine }
                        }
                    }

                    Text {
                        renderType: Text.QtRendering
                        anchors.verticalCenter: parent.verticalCenter
                        text: config.host || "localhost"
                        color: config.text
                        opacity: 0.88
                        font.family: "CaskaydiaCove NF"
                        font.pointSize: 10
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
                            renderType: Text.QtRendering
                            anchors.centerIn: parent
                            text: statusPill.layoutName
                            color: config.secondary
                            font.family: "CaskaydiaCove NF"
                            font.pointSize: 10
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
                            renderType: Text.QtRendering
                            anchors.centerIn: parent
                            text: "CAPS"
                            color: config.secondary
                            font.family: "CaskaydiaCove NF"
                            font.pointSize: 9
                            font.bold: true
                        }
                    }
                }
            }

            BentoCard {
                id: fetchCard
                Layout.preferredHeight: 256

                CaelestiaFetch {
                    anchors.fill: parent
                    firstInput: false
                    currentUser: userPicker.currentText
                    currentSession: sessionPickerBtn.currentText
                    rectHeight: fetchCard.height
                }
            }
        }

        // ── Top-Center Hero Clock + Middle Daily Quote ─────────────────────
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
                renderType: Text.QtRendering
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                color: config.secondary
                opacity: 0.92
                text: heroSection.greeting
                font.pixelSize: 14
                font.letterSpacing: 5
                font.family: googleSansFlex.name
                font.weight: Font.Medium
            }

            MainClock {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 122
                currentTime: heroSection.currentTime
                firstInput: false
                mainCardComponentsOpacity: root.mainCardComponentsOpacity
                ap: root.ap
            }

            Text {
                renderType: Text.QtRendering
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 224
                color: config.text
                opacity: 0.92
                text: heroSection.day + "  •  " + heroSection.date + "  •  " + Qt.formatTime(heroSection.currentTime, "ss") + "s"
                font.pixelSize: 19
                font.letterSpacing: 3.2
                font.family: googleSansFlex.name
                font.weight: Font.DemiBold
                font.capitalization: Font.AllUppercase
            }
        }

        // Daily Quote in the Middle (below Hero Clock)
        BentoCard {
            id: topRightRect
            visible: root.showBentoWidgets
            opacity: root.dockOpacity
            interactiveCard: true
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: heroSection.bottom
            anchors.topMargin: 28
            width: 580
            height: 240
            transform: Translate { y: stage.centerOffset }

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            RandomQuote {
                id: quoteWidget
                maxWidth: topRightRect.width - 48
                color: config.text
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: quoteWidget.nextQuote()
            }
        }

        // ── Bottom-Center Hints Pill + Shortcuts Popover ──────────────────
        ColumnLayout {
            z: 15
            visible: root.showBentoWidgets
            opacity: root.showShortcuts ? 1.0 : root.dockOpacity
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            spacing: 12
            transform: Translate { y: stage.dockOffset }

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            BentoCard {
                id: shortcutsCard
                visible: root.showShortcuts
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 340
                Layout.preferredHeight: shortcutsCol.implicitHeight + 28

                ColumnLayout {
                    id: shortcutsCol
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8

                    Text {
                        text: "KEYBOARD SHORTCUTS"
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.2
                    }

                    Repeater {
                        model: [
                            { k: "Enter", desc: "Log in / activate" },
                            { k: "Tab", desc: "Focus power buttons" },
                            { k: "Esc", desc: "Dismiss or clear" },
                            { k: "Ctrl+⌫", desc: "Clear entire password" },
                            { k: "↑ / ↓", desc: "Cycle session" },
                            { k: "← / →", desc: "Switch user" }
                        ]

                        RowLayout {
                            required property var modelData
                            Layout.fillWidth: true

                            Text {
                                text: modelData.k
                                color: config.secondary
                                font.family: "CaskaydiaCove NF"
                                font.pixelSize: 11
                                font.bold: true
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: modelData.desc
                                color: config.text
                                opacity: 0.85
                                font.family: "Rubik"
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: hintsPill
                Layout.alignment: Qt.AlignHCenter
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

                HoverHandler { id: hintsPillHover }

                Row {
                    id: hintsRow
                    anchors.centerIn: parent
                    spacing: 12

                    Repeater {
                        model: [
                            { key: "Enter", label: "Login", action: "login" },
                            { key: "Esc", label: "Clear", action: "clear" },
                            { key: "↑↓", label: "Session", action: "session" },
                            { key: "?", label: "Keys", action: "shortcuts" }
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
                                        renderType: Text.QtRendering
                                        anchors.centerIn: parent
                                        text: hintItem.modelData.key
                                        color: config.secondary
                                        font.family: "CaskaydiaCove NF"
                                        font.pointSize: 10
                                        font.bold: true
                                    }
                                }

                                Text {
                                    renderType: Text.QtRendering
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: hintItem.modelData.label
                                    color: config.text
                                    opacity: hintItem.hovered ? 1.0 : 0.85
                                    font.family: "Rubik"
                                    font.pointSize: 10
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
                                    } else if (hintItem.modelData.action === "shortcuts") {
                                        root.showShortcuts = !root.showShortcuts;
                                    } else if (hintItem.modelData.action === "login") {
                                        root.submitLogin();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── Top-Right Corner: Profile & Login Stack (centers in Compact/Zen) ─
        ColumnLayout {
            id: profileLoginStack
            z: 10
            x: root.showBentoWidgets ? (stage.width - width - 48) : ((stage.width - width) / 2)
            y: root.showBentoWidgets ? 210 : (heroSection.y + heroSection.height + 28)
            width: 440
            spacing: 16
            transform: Translate { y: stage.centerOffset }

            Behavior on x { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

            Avatar {
                id: avatarWidget
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: root.showBentoWidgets ? 256 : 228
                Layout.preferredHeight: root.showBentoWidgets ? 256 : 228
                avatarShape: root.avatarShape
                isLoading: root.loading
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
                Layout.topMargin: 4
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

                HoverHandler { id: userPillHover }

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
                        renderType: Text.QtRendering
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
                opacity: root.centerIdleOpacity
                mainCardComponentsOpacity: root.mainCardComponentsOpacity
                firstInput: false
                isLoading: root.loading
                loginFailed: root.loginFailed
                buffer: root.buffer
                currentUser: userPicker.currentText
                currentSession: root.sessionIndex
                onSubmitRequested: root.submitLogin()
                onClearRequested: root.buffer = ""

                Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
            }

            Text {
                renderType: Text.QtRendering
                Layout.alignment: Qt.AlignHCenter
                text: {
                    if (root.loginFailed && root.capsLockOn)
                        return "Incorrect password • Caps Lock is on";
                    if (root.loginFailed)
                        return "Incorrect password";
                    return "Caps Lock is activated!";
                }
                font.pointSize: 10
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
                opacity: root.centerIdleOpacity
                selectedIndex: sessionModel ? sessionModel.lastIndex : 0
                visible: root.sessionPickerEnabled
                scale: sessionHover.hovered ? 1.02 : 1.0
                onSelectedIndexChanged: {
                    root.sessionIndex = sessionPickerBtn.selectedIndex;
                }

                Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                HoverHandler { id: sessionHover }
            }

            // Reflow essential controls under the login form on medium and compact screens.
            BentoCard {
                id: compactControlsCard
                visible: root.showCenteredControls
                opacity: root.centerIdleOpacity
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 390
                Layout.preferredHeight: 96

                Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

                QuickControls {
                    anchors.fill: parent
                    apEnabled: root.ap
                    zenActive: root.themeLayout === "minimal"
                    bgDimmed: root.bgDimmed
                    onToggleAp: root.ap = !root.ap
                    onToggleBgDim: root.bgDimmed = !root.bgDimmed
                    onToggleZen: root.themeLayout = (root.themeLayout === "minimal" ? "bento" : "minimal")
                }
            }

            Item {
                visible: root.showCenteredControls
                opacity: root.centerIdleOpacity
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 390
                Layout.preferredHeight: 64

                Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

                SystemButtons {
                    id: compactSystemButtons
                    anchors.fill: parent
                    focusedIndex: root.powerFocusIndex
                    rectHeight: 64
                    rectWidth: 112
                    rectRadius: 20
                    rectBigRadius: 20
                }
            }
        }

        // ── Bottom-Left Corner: Big Dino Game (increased width & height) ──
        BentoCard {
            id: dinoCard
            visible: root.showBentoWidgets
            opacity: root.dockOpacity
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 48
            anchors.bottomMargin: 40
            width: 580
            height: 360
            transform: Translate { y: stage.dockOffset }

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            DinoGame {
                id: dinoGame
                anchors.fill: parent
            }
        }

        // ── Bottom-Right Corner: Quick Controls + Power Buttons ───────────
        ColumnLayout {
            visible: root.showBentoWidgets
            opacity: root.dockOpacity
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 48
            anchors.bottomMargin: 40
            width: 380
            spacing: 12
            transform: Translate { y: stage.dockOffset }

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            BentoCard {
                id: controlsCard
                Layout.preferredHeight: 98

                QuickControls {
                    anchors.fill: parent
                    apEnabled: root.ap
                    zenActive: root.themeLayout === "minimal"
                    bgDimmed: root.bgDimmed
                    onToggleAp: root.ap = !root.ap
                    onToggleBgDim: root.bgDimmed = !root.bgDimmed
                    onToggleZen: root.themeLayout = (root.themeLayout === "minimal" ? "bento" : "minimal")
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 70

                SystemButtons {
                    id: bentoSystemButtons
                    anchors.fill: parent
                    focusedIndex: root.powerFocusIndex
                    rectHeight: 70
                    rectWidth: 118
                    rectRadius: 22
                    rectBigRadius: 22
                }
            }
        }

        // ── Minimal / Zen Mode Restore Pill ────────────────────────────────
        Rectangle {
            id: zenRestorePill
            visible: root.themeLayout === "minimal" && root.wideLayout
            opacity: root.centerIdleOpacity
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 44
            anchors.bottomMargin: 40
            width: zenRestoreRow.implicitWidth + 28
            height: 40
            radius: 20
            color: Qt.rgba(Qt.color(config.subComponents).r, Qt.color(config.subComponents).g, Qt.color(config.subComponents).b, 0.68)
            border.width: 1
            border.color: zenRestoreMouse.containsMouse ? "#58ffffff" : "#30ffffff"

            Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            Row {
                id: zenRestoreRow
                anchors.centerIn: parent
                spacing: 8

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\ue9b0"
                    color: config.secondary
                    pointSize: 16
                }

                Text {
                    renderType: Text.QtRendering
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Show Widgets"
                    color: config.text
                    font.family: "Rubik"
                    font.pixelSize: 13
                }
            }

            MouseArea {
                id: zenRestoreMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.themeLayout = "bento"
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
