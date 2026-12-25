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
        text: "#f2ebe1", secondary: "#b2a596", primary: "#d99a5e",
        onPrimary: "#241812", subComponents: "#241f1b", outline: "#3d342c",
        inverseOnSurface: "#d99a5e", error: "#f28b82"
    })
    readonly property var light: ({
        text: "#f7efe4", secondary: "#dfd0bc", primary: "#b7804f",
        onPrimary: "#241812", subComponents: "#2a211b", outline: "#40ffffff",
        inverseOnSurface: "#685348", error: "#ffb4a0"
    })
    property bool ap: config.ap === "true"
    property bool sessionPickerEnabled: config.sessionPicker !== "false"
    readonly property bool reducedMotion: config.reducedMotion === "true"
    property bool loginComplete: false
    property bool loading: false
    property bool loginFailed: false
    property string buffer: ""
    property bool capsLockOn: false
    property string themeLayout: config.layout === "minimal" ? "minimal" : "bento"
    property bool backgroundDriftEnabled: !reducedMotion && config.backgroundDrift !== "false"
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
        if (!buffer.length || loading || loginComplete) return;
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
        function onLoginSucceeded() {
            root.loading = false;
            root.loginFailed = false;
            root.buffer = "";
            root.loginComplete = true;
        }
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
            if (root.loading || root.loginComplete) return;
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
    Component.onCompleted: {
        if (reducedMotion) {
            reveal = 1;
            artReveal = 1;
            formReveal = 1;
        } else entrance.start();
    }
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

    // Wallpaper fills every aspect ratio independently of the composition.
    Item {
        id: art
        anchors.fill: parent
        clip: true
        opacity: root.artReveal
        scale: root.loginComplete && !root.reducedMotion ? 1.025 : 1
        Behavior on scale {
            enabled: !root.reducedMotion
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        AnimatedImage {
            id: wallpaper
            anchors.fill: parent
            source: "assets/background"
            fillMode: Image.PreserveAspectCrop
            playing: !root.reducedMotion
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
                active: !root.reducedMotion && config.backgroundVideoEnabled === "true"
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
    }

    Item {
        id: stage
        width: 1920; height: 1080
        anchors.centerIn: parent
        scale: root.responsiveScale * Math.min(root.cardScale, 1.08)
        enabled: !root.loginComplete
        opacity: root.reveal * handoffOpacity

        // SDDM can close the greeter as soon as authentication succeeds.
        property real handoffOpacity: root.loginComplete ? 0 : 1
        Behavior on handoffOpacity {
            enabled: !root.reducedMotion
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        // Large clock anchors the open side of the composition.
        Item {
            x: 104; y: 276; width: 920; height: 300
            transform: Translate { x: -28 * (1 - root.artReveal) }
            opacity: root.artReveal

            Text {
                anchors.left: parent.left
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
                anchors.left: parent.left
                y: 62
                themeColors: root.light
                currentTime: root.currentTime
                ap: root.ap
                centerScale: 1.48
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

        // A compact floating login leaves the wallpaper open.
        Item {
            id: form
            z: 10
            x: 1325; y: 302; width: 320; height: 456
            enabled: !root.loading && !root.loginComplete
            opacity: root.formReveal
            transform: Translate { y: 24 * (1 - root.formReveal) }

            Avatar {
                id: avatarWidget
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0; width: 164; height: 164
                themeColors: root.ink
                isLoading: root.loading
                popoutHeight: 44
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 202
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
            Text {
                id: layoutIndicator
                objectName: "layoutIndicator"
                readonly property var keyboardSource: typeof keyboard !== "undefined" ? keyboard : null
                readonly property var layouts: keyboardSource ? keyboardSource.layouts : []
                readonly property var selected: layouts.length > 0 ? layouts[keyboardSource.currentLayout] : null
                anchors.right: parent.right
                y: 219
                visible: selected !== null && selected !== undefined
                text: selected ? selected.shortName.toUpperCase() : ""
                color: root.ink.secondary
                font.family: sans.name
                font.pixelSize: 11
                Accessible.name: selected ? "Keyboard layout: " + selected.longName : ""
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    enabled: layoutIndicator.keyboardSource && layoutIndicator.keyboardSource.enabled && layoutIndicator.layouts.length > 1
                    cursorShape: Qt.PointingHandCursor
                    onClicked: layoutIndicator.keyboardSource.currentLayout = (layoutIndicator.keyboardSource.currentLayout + 1) % layoutIndicator.layouts.length
                }
            }
            PasswordInput {
                id: inputRect
                x: 0; y: 240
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
                y: 298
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
                y: 334
                z: 2
                themeColors: root.ink
                visible: root.sessionPickerEnabled
                selectedIndex: root.sessionIndex
                onSelectedIndexChanged: root.sessionIndex = selectedIndex
            }
        }

        SystemButtons {
            id: powerButtons
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 54
            enabled: !root.loading && !root.loginComplete
            opacity: root.formReveal
            themeColors: root.ink
            focusedIndex: root.powerFocusIndex
        }

        BatteryStatus {
            anchors.right: parent.right
            anchors.rightMargin: 104
            y: 74
            themeColors: root.ink
        }

        // The minimal preset omits the quote.
        Item {
            x: 104; y: 634; width: 690; height: 166
            opacity: root.themeLayout === "minimal" ? 0 : root.artReveal
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 400 } }
            RandomQuote {
                id: quoteWidget
                centered: false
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
    }
    ComboBox {
        id: userPicker
        visible: false
        model: userModel
        textRole: "name"
        currentIndex: userModel && userModel.lastIndex >= 0 ? userModel.lastIndex : 0
        onCurrentIndexChanged: {
            root.buffer = "";
            root.loginFailed = false;
        }
    }
}
