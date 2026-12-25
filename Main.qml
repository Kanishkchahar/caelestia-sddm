import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import "components"

Rectangle {
    id: root
    width: Screen.width > 0 ? Screen.width : 1920
    height: Screen.height > 0 ? Screen.height : 1080
    color: "#12100e"

    readonly property var ink: ({
        text: "#f2ebe1", secondary: "#b2a596", primary: "#d97757",
        onPrimary: "#1b130f", subComponents: "#241f1b", outline: "#3d342c",
        inverseOnSurface: "#d97757", error: "#f28b82"
    })
    readonly property var light: ({
        text: "#f7efe4", secondary: "#dfd0bc", primary: "#e09f76",
        onPrimary: "#241812", subComponents: "#2a211b", outline: "#40ffffff",
        inverseOnSurface: "#685348", error: "#ffb4a0"
    })
    property bool ap: config.ap === "true"
    property bool sessionPickerEnabled: config.sessionPicker !== "false"
    property bool loading: false
    property bool loginFailed: false
    property string buffer: ""
    property bool capsLockOn: false
    property bool bgDimmed: false
    property string themeLayout: config.layout === "minimal" ? "minimal" : "bento"
    property bool backgroundDriftEnabled: config.backgroundDrift !== "false"
    property int sessionIndex: sessionModel ? Math.max(0, sessionModel.lastIndex) : 0
    property int powerFocusIndex: -1
    property real pointerX: 0
    property real pointerY: 0
    property real reveal: 0
    property real formReveal: 0
    property real artReveal: 0
    property date currentTime: new Date()
    readonly property real responsiveScale: Math.min(width / 1920, height / 1080)
    readonly property real cardScale: {
        const value = parseFloat(config.cardScale);
        return !isNaN(value) && value > 0.1 ? value : 1;
    }

    function submitLogin() {
        if (!buffer.length || loading) return;
        loginFailed = false;
        loginErrorTimer.stop();
        loading = true;
        sddm.login(userPicker.currentText, buffer, sessionIndex);
        buffer = "";
    }
    Timer { id: loginErrorTimer; interval: 4000; onTriggered: root.loginFailed = false }
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.currentTime = new Date() }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.buffer = "";
            root.loading = false;
            root.loginFailed = true;
            loginErrorTimer.restart();
            inputRect.shake();
        }
        function onLoginSucceeded() { root.loading = false; root.loginFailed = false }
    }
    HoverHandler {
        onPointChanged: {
            root.pointerX = (point.position.x / Math.max(1, root.width) - 0.5) * 12;
            root.pointerY = (point.position.y / Math.max(1, root.height) - 0.5) * 8;
        }
    }
    Item {
        id: keylogger
        focus: true
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                if (sessionPickerBtn.expanded) sessionPickerBtn.expanded = false;
                else if (powerButtons.hasActiveConfirm) powerButtons.cancelConfirm();
                else if (root.powerFocusIndex >= 0) root.powerFocusIndex = -1;
                else root.buffer = "";
                return;
            }
            if (event.key === Qt.Key_CapsLock) { root.capsLockOn = !root.capsLockOn; return }
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                const back = event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier);
                root.powerFocusIndex = back ? (root.powerFocusIndex <= -1 ? 2 : root.powerFocusIndex - 1)
                    : (root.powerFocusIndex >= 2 ? -1 : root.powerFocusIndex + 1);
                return;
            }
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                if (userModel && userModel.count > 1)
                    userPicker.currentIndex = (userPicker.currentIndex + (event.key === Qt.Key_Right ? 1 : -1) + userModel.count) % userModel.count;
                return;
            }
            if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                if (sessionPickerBtn.count > 1)
                    sessionPickerBtn.selectedIndex = (sessionPickerBtn.selectedIndex + (event.key === Qt.Key_Up ? 1 : -1) + sessionPickerBtn.count) % sessionPickerBtn.count;
                return;
            }
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (sessionPickerBtn.expanded) sessionPickerBtn.expanded = false;
                else if (root.powerFocusIndex >= 0) powerButtons.activateFocused();
                else root.submitLogin();
                return;
            }
            if (event.key === Qt.Key_Space && root.powerFocusIndex >= 0) { powerButtons.activateFocused(); return }
            if (root.loading) return;
            if (event.key === Qt.Key_Backspace) {
                root.buffer = event.modifiers & Qt.ControlModifier ? "" : root.buffer.slice(0, -1);
                return;
            }
            if (event.text.length && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127
                && !(event.modifiers & Qt.ControlModifier) && !(event.modifiers & Qt.AltModifier)) {
                root.powerFocusIndex = -1;
                if (/^[a-zA-Z]$/.test(event.text)) {
                    const upper = event.text === event.text.toUpperCase();
                    root.capsLockOn = event.modifiers & Qt.ShiftModifier ? !upper : upper;
                }
                root.loginFailed = false;
                loginErrorTimer.stop();
                root.buffer += event.text;
            }
        }
    }
    FontLoader { id: sans; source: "assets/google-sans-flex/GoogleSansFlex.ttf" }
    Component.onCompleted: entrance.start()
    ParallelAnimation {
        id: entrance
        NumberAnimation { target: root; property: "reveal"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 120 }
            NumberAnimation { target: root; property: "artReveal"; to: 1; duration: 1200; easing.type: Easing.OutExpo }
        }
        SequentialAnimation {
            PauseAnimation { duration: 250 }
            NumberAnimation { target: root; property: "formReveal"; to: 1; duration: 1000; easing.type: Easing.OutExpo }
        }
    }

    Item {
        id: stage
        width: 1920; height: 1080
        anchors.centerIn: parent
        scale: root.responsiveScale * root.cardScale
        opacity: root.reveal

        // Full-bleed 16:9 wallpaper so landscape artwork is never squeezed.
        Item {
            id: art
            anchors.fill: parent
            clip: true
            opacity: root.artReveal

            AnimatedImage {
                id: wallpaper
                anchors.fill: parent
                source: "assets/background"
                fillMode: Image.PreserveAspectCrop
                scale: 1.045
                transform: Translate {
                    x: root.backgroundDriftEnabled ? root.pointerX : 0
                    y: root.backgroundDriftEnabled ? root.pointerY : 0
                    Behavior on x { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                    Behavior on y { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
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
                    NumberAnimation { from: 1.045; to: 1.085; duration: 20000; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.085; to: 1.045; duration: 20000; easing.type: Easing.InOutSine }
                }
            }

            // Subtle vertical vignette for effortless readability without hiding the artwork.
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#880d0b0a" }
                    GradientStop { position: 0.42; color: "#380d0b0a" }
                    GradientStop { position: 1.0; color: "#cc0d0b0a" }
                }
            }
            Rectangle {
                anchors.fill: parent
                color: "#090807"
                opacity: root.bgDimmed ? 0.55 : 0
                Behavior on opacity { NumberAnimation { duration: 500 } }
            }
        }

        // Centered signature clock + date (click clock to toggle 12H/24H).
        Item {
            x: 610; y: 78; width: 700; height: 280
            opacity: root.artReveal

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                text: Qt.formatDateTime(root.currentTime, "dddd  •  d MMMM").toUpperCase()
                font.family: sans.name
                font.pixelSize: 13
                font.letterSpacing: 4
                color: root.light.secondary
                opacity: 0.85
            }
            MainClock {
                id: mainClock
                anchors.horizontalCenter: parent.horizontalCenter
                y: 44
                themeColors: root.light
                currentTime: root.currentTime
                ap: root.ap
                centerScale: 1.05
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.ap = !root.ap
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: 5
            enabled: sessionPickerBtn.expanded
            visible: enabled
            onClicked: sessionPickerBtn.expanded = false
        }

        // Minimal centered login form — larger portrait, sleek pill password field.
        Item {
            id: form
            z: 10
            x: 800; y: 378; width: 320; height: 350
            opacity: root.formReveal
            transform: Translate { y: 24 * (1 - root.formReveal) }

            Avatar {
                id: avatarWidget
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0; width: 136; height: 136
                themeColors: root.ink
                isLoading: root.loading
                popoutHeight: 36
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 152
                text: userPicker.currentText + (userModel && userModel.count > 1 ? "  ⇄" : "")
                font.family: sans.name
                font.pixelSize: 20
                font.weight: Font.Medium
                font.letterSpacing: 0.5
                color: root.ink.text
                MouseArea {
                    anchors.fill: parent
                    enabled: userModel && userModel.count > 1
                    cursorShape: Qt.PointingHandCursor
                    onClicked: userPicker.currentIndex = (userPicker.currentIndex + 1) % userModel.count
                }
            }
            PasswordInput {
                id: inputRect
                x: 0; y: 194
                fieldWidth: form.width
                themeColors: root.ink
                mainCardComponentsOpacity: 1
                firstInput: false
                isLoading: root.loading
                loginFailed: root.loginFailed
                buffer: root.buffer
                currentUser: userPicker.currentText
                currentSession: root.sessionIndex
                onSubmitRequested: root.submitLogin()
                onClearRequested: root.buffer = ""
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 254
                text: root.loginFailed ? (root.capsLockOn ? "Incorrect password · Caps Lock is on" : "Incorrect password. Try again.")
                    : root.capsLockOn ? "Caps Lock is on" : ""
                visible: text.length > 0
                color: root.loginFailed ? root.ink.error : root.ink.secondary
                font.family: sans.name
                font.pixelSize: 13
            }
            SessionPicker {
                id: sessionPickerBtn
                anchors.horizontalCenter: parent.horizontalCenter
                y: 282
                themeColors: root.ink
                visible: root.sessionPickerEnabled
                selectedIndex: root.sessionIndex
                onSelectedIndexChanged: root.sessionIndex = selectedIndex
            }
        }

        // Quiet editorial quote at the bottom center.
        Item {
            x: 560; y: 824; width: 800; height: 150
            opacity: root.themeLayout === "minimal" ? 0 : root.artReveal
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 400 } }
            RandomQuote {
                id: quoteWidget
                centered: true
                themeColors: root.light
                maxWidth: parent.width
                color: root.light.text
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: quoteWidget.nextQuote()
            }
        }

        // Minimal power dock in the bottom-right corner.
        Item {
            x: 1552; y: 990; width: 324; height: 46
            opacity: root.formReveal
            SystemButtons {
                id: powerButtons
                themeColors: root.ink
                focusedIndex: root.powerFocusIndex
                rectHeight: 46
                rectRadius: 23
            }
        }
    }
    ComboBox {
        id: userPicker
        visible: false
        model: userModel
        textRole: "name"
        currentIndex: userModel && userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    }
}
