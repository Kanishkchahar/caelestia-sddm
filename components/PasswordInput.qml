pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "shapes"
import "shapes/material-shapes.js" as MaterialShapes
import "shapes/shapes/morph.js" as Morph

Rectangle {
    id: passwordRoot

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"
    property real fieldWidth: 380
    color: "transparent"
    implicitWidth: inputRect.width
    implicitHeight: inputRect.height

    property alias currentSession: inputRect.currentSession
    property alias currentUser: inputRect.currentUser
    property alias buffer: inputRect.buffer
    property alias loginFailed: inputRect.loginFailed
    property bool showPassword: false

    signal submitRequested
    signal clearRequested

    Timer {
        id: revealAutoHideTimer
        interval: 5000
        onTriggered: passwordRoot.showPassword = false
    }

    onShowPasswordChanged: {
        if (showPassword && buffer !== "")
            revealAutoHideTimer.restart();
        else
            revealAutoHideTimer.stop();
    }

    onBufferChanged: {
        if (buffer === "")
            showPassword = false;
        else if (showPassword)
            revealAutoHideTimer.restart();
        while (dotModel.count < buffer.length)
            dotModel.append({
                shapeIdx: Math.floor(Math.random() * 5)
            });
        while (dotModel.count > buffer.length)
            dotModel.remove(dotModel.count - 1);
    }

    ListModel {
        id: dotModel
    }

    function dotPath(morph, progress, size) {
        const cubics = morph.asCubics(progress);
        if (!cubics || cubics.length === 0)
            return "";
        let d = "M " + (cubics[0].anchor0X * size) + " " + (cubics[0].anchor0Y * size);
        for (const c of cubics)
            d += " C " + (c.control0X * size) + " " + (c.control0Y * size) + " " + (c.control1X * size) + " " + (c.control1Y * size) + " " + (c.anchor1X * size) + " " + (c.anchor1Y * size);
        return d + " Z";
    }

    property alias isLoading: inputRect.isLoading
    property alias firstInput: inputRect.firstInput
    property alias mainCardComponentsOpacity: inputRect.mainCardComponentsOpacity

    function shake() {
        if (!reducedMotion) inputRect.shake();
    }

    Rectangle {
        id: inputRect

        property real mainCardComponentsOpacity
        property bool firstInput
        property bool isLoading
        property bool loginFailed: false
        property string buffer
        property string currentUser
        property int currentSession
        anchors.horizontalCenter: parent.horizontalCenter

        color: Qt.rgba(
            Qt.color(passwordRoot.themeColors.subComponents).r,
            Qt.color(passwordRoot.themeColors.subComponents).g,
            Qt.color(passwordRoot.themeColors.subComponents).b,
            0.72
        )
        radius: 24
        width: passwordRoot.fieldWidth
        height: 48
        scale: 1.0
        border.width: (inputRect.buffer !== "" || inputRect.loginFailed) ? 1.5 : 1
        border.color: inputRect.loginFailed ? passwordRoot.themeColors.error : (inputRect.buffer !== "" ? passwordRoot.themeColors.primary : passwordRoot.themeColors.outline)
        opacity: inputRect.firstInput ? 0 : inputRect.mainCardComponentsOpacity

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.topMargin: 1
            height: 1.2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.5; color: inputRect.buffer !== "" ? "#64ffffff" : "#40ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
        }

        Behavior on scale { enabled: !passwordRoot.reducedMotion;
            SpringAnimation {
                spring: 4.5
                damping: 0.48
            }
        }

        Behavior on border.color { enabled: !passwordRoot.reducedMotion;
            ColorAnimation {
                duration: passwordRoot.reducedMotion ? 0 : 200
            }
        }

        Behavior on width { enabled: !passwordRoot.reducedMotion;
            NumberAnimation {
                duration: passwordRoot.reducedMotion ? 0 : 300
                easing.type: Easing.OutBack
            }
        }

        function shake() {
            shakeRotation.start();
        }

        Text {
            id: lockIcon
            renderType: Text.QtRendering
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 16
            font.family: "Material Symbols Rounded"
            font.pointSize: 14
            text: "\ue897"
            color: passwordRoot.themeColors.secondary
            opacity: inputRect.buffer !== "" ? 1 : 0.7
            visible: !inputRect.isLoading

            Behavior on opacity { enabled: !passwordRoot.reducedMotion;
                NumberAnimation {
                    duration: passwordRoot.reducedMotion ? 0 : 200
                }
            }
        }

        ShapeCanvas {
            id: loadingShape
            property int index: 0
            property var shapeGetters: [MaterialShapes.getGem, MaterialShapes.getSunny, MaterialShapes.getCookie4Sided, MaterialShapes.getCookie6Sided, MaterialShapes.getVerySunny]
            opacity: inputRect.isLoading ? 1 : 0
            color: passwordRoot.themeColors.secondary

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 17

            implicitWidth: lockIcon.height / 2 * 2.1
            implicitHeight: lockIcon.height / 2 * 2.1
            roundedPolygon: loadingShape.shapeGetters[loadingShape.index]()

            Timer {
                running: inputRect.isLoading && !passwordRoot.reducedMotion
                interval: 500
                onTriggered: {
                    if (loadingShape.index == 4) {
                        loadingShape.index = 0;
                    } else {
                        loadingShape.index = loadingShape.index + 1;
                    }
                    scaleAnim.running = true;
                }
                repeat: true
            }

            Behavior on opacity { enabled: !passwordRoot.reducedMotion;
                NumberAnimation {
                    duration: passwordRoot.reducedMotion ? 0 : 400
                }
            }
        }

        SequentialAnimation {
            id: scaleAnim

            running: false

            NumberAnimation {
                target: loadingShape
                property: "scale"
                to: 1.2
                duration: passwordRoot.reducedMotion ? 0 : 100
            }
            NumberAnimation {
                target: loadingShape
                property: "scale"
                to: 1
                duration: passwordRoot.reducedMotion ? 0 : 100
            }
        }

        SequentialAnimation {
            id: shakeRotation

            running: false

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: -6
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: 6
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: -4
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: 4
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: -2
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: 2
                duration: passwordRoot.reducedMotion ? 0 : 50
            }

            NumberAnimation {
                target: inputRect
                property: "rotation"
                to: 0
                duration: passwordRoot.reducedMotion ? 0 : 50
            }
        }

        // Width animation is handled declaratively via `width` + `Behavior on width`.

        Rectangle {
            id: inputBorders

            anchors.left: lockIcon.right
            anchors.right: actionControls.left
            anchors.leftMargin: 10
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            color: "transparent"
            radius: 30
            height: 40
            clip: true

            Text {
                renderType: Text.QtRendering
                anchors.centerIn: parent
                font.pointSize: 11
                text: inputRect.isLoading ? "Authenticating..." : "Password"
                color: passwordRoot.themeColors.secondary
                opacity: inputRect.buffer === "" ? 0.75 : 0
                font.family: "Rubik"

                Behavior on opacity { enabled: !passwordRoot.reducedMotion;
                    NumberAnimation {
                        duration: passwordRoot.reducedMotion ? 0 : 100
                    }
                }
            }

            Text {
                id: revealedPasswordText
                visible: passwordRoot.showPassword && inputRect.buffer !== "" && !inputRect.isLoading
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                horizontalAlignment: Text.AlignHCenter
                text: inputRect.buffer
                color: passwordRoot.themeColors.text
                font.family: "CaskaydiaCove NF"
                font.pointSize: 12
                elide: Text.ElideLeft
            }

            ListView {
                id: dots

                visible: !passwordRoot.showPassword
                orientation: ListView.Horizontal
                spacing: 3
                interactive: false

                readonly property real contentW: Math.max(0, dotModel.count * 15 + Math.max(0, dotModel.count - 1) * 3)
                width: Math.min(parent.width, contentW)
                height: 15
                anchors.centerIn: parent

                model: dotModel
                onCountChanged: dots.positionViewAtEnd()

                Behavior on width { enabled: !passwordRoot.reducedMotion;
                    NumberAnimation {
                        duration: passwordRoot.reducedMotion ? 0 : 150
                        easing.type: Easing.OutCubic
                    }
                }

                delegate: Item {
                    id: dot

                    required property int shapeIdx

                    width: 15
                    height: 15
                    scale: 0
                    opacity: 0

                    property var shapeGetters: [MaterialShapes.getGem, MaterialShapes.getSunny, MaterialShapes.getCookie4Sided, MaterialShapes.getVerySunny, MaterialShapes.getCookie6Sided]
                    property var morph: new Morph.Morph(shapeGetters[shapeIdx](), MaterialShapes.getCircle())
                    property real morphProgress: 0

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            fillColor: passwordRoot.themeColors.secondary
                            strokeColor: "transparent"
                            strokeWidth: 0

                            PathSvg {
                                path: passwordRoot.dotPath(dot.morph, dot.morphProgress, Math.min(dot.width, dot.height))
                            }
                        }
                    }

                    SequentialAnimation {
                        id: initAnim
                        running: true

                        ParallelAnimation {
                            NumberAnimation {
                                target: dot
                                property: "opacity"
                                from: 0
                                to: 1
                                duration: passwordRoot.reducedMotion ? 0 : 150
                            }
                            SequentialAnimation {
                                NumberAnimation {
                                    target: dot
                                    property: "scale"
                                    from: 0
                                    to: 1.4
                                    duration: passwordRoot.reducedMotion ? 0 : 180
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    target: dot
                                    property: "scale"
                                    to: 1
                                    duration: passwordRoot.reducedMotion ? 0 : 150
                                }
                            }
                        }
                        PauseAnimation {
                            duration: passwordRoot.reducedMotion ? 0 : 180
                        }
                        NumberAnimation {
                            target: dot
                            property: "morphProgress"
                            from: 0
                            to: 1
                            duration: passwordRoot.reducedMotion ? 0 : 350
                            easing.type: Easing.OutCubic
                        }
                    }

                    ListView.onRemove: {
                        initAnim.stop();
                        removeAnim.start();
                    }

                    SequentialAnimation {
                        id: removeAnim

                        PropertyAction {
                            target: dot
                            property: "ListView.delayRemove"
                            value: true
                        }
                        ParallelAnimation {
                            NumberAnimation {
                                target: dot
                                property: "opacity"
                                to: 0
                                duration: passwordRoot.reducedMotion ? 0 : 150
                            }
                            NumberAnimation {
                                target: dot
                                property: "scale"
                                to: 0
                                duration: passwordRoot.reducedMotion ? 0 : 150
                                easing.type: Easing.InCubic
                            }
                        }
                        PropertyAction {
                            target: dot
                            property: "ListView.delayRemove"
                            value: false
                        }
                    }
                }
            }
        }

        Row {
            id: actionControls
            anchors.right: inputButtonShape.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 4
            spacing: 2
            visible: inputRect.buffer !== "" && !inputRect.isLoading

            Rectangle {
                id: revealBtn
                width: 28
                height: 28
                radius: 14
                color: revealMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

                Behavior on color { enabled: !passwordRoot.reducedMotion; ColorAnimation { duration: passwordRoot.reducedMotion ? 0 : 120 } }

                Text {
                    anchors.centerIn: parent
                    renderType: Text.QtRendering
                    font.family: "Material Symbols Rounded"
                    font.pointSize: 15
                    text: passwordRoot.showPassword ? "\ue8f5" : "\ue8f4"
                    color: passwordRoot.showPassword ? passwordRoot.themeColors.primary : passwordRoot.themeColors.secondary
                    opacity: revealMouse.containsMouse ? 1.0 : 0.75
                }

                MouseArea {
                    id: revealMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: passwordRoot.showPassword = !passwordRoot.showPassword
                }
            }

            Rectangle {
                id: clearBtn
                width: 28
                height: 28
                radius: 14
                color: clearMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

                Behavior on color { enabled: !passwordRoot.reducedMotion; ColorAnimation { duration: passwordRoot.reducedMotion ? 0 : 120 } }

                Text {
                    anchors.centerIn: parent
                    renderType: Text.QtRendering
                    font.family: "Material Symbols Rounded"
                    font.pointSize: 15
                    text: "\ue5cd"
                    color: passwordRoot.themeColors.secondary
                    opacity: clearMouse.containsMouse ? 1.0 : 0.75
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: passwordRoot.clearRequested()
                }
            }
        }

        Rectangle {
            id: inputButtonShape

            radius: 48
            width: inputRect.height - 10
            height: inputRect.height - 10
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 5
            color: "transparent"

            property var shapeGetters: [MaterialShapes.getCircle, MaterialShapes.getArrow]

            ShapeCanvas {
                id: shape
                rotation: 90
                scale: inputRect.buffer === "" ? 0.9 : (submitMouseArea.pressed ? 0.66 : (submitMouseArea.hovered ? 0.8 : 0.7))
                implicitWidth: inputButtonShape.height / 2 * 2.1
                implicitHeight: inputButtonShape.height / 2 * 2.1
                roundedPolygon: inputRect.buffer === "" ? inputButtonShape.shapeGetters[0]() : inputButtonShape.shapeGetters[1]()
                color: passwordRoot.themeColors.primary
                y: -1

                Text {
                    renderType: Text.QtRendering
                    anchors.centerIn: parent
                    font.family: "Material Symbols Rounded"
                    font.pointSize: 18
                    rotation: -90
                    text: "\ue941"
                    color: passwordRoot.themeColors.onPrimary
                    opacity: inputRect.buffer === "" ? 1 : 0
                    Behavior on opacity { enabled: !passwordRoot.reducedMotion;
                        NumberAnimation {
                            duration: passwordRoot.reducedMotion ? 0 : 200
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Behavior on color { enabled: !passwordRoot.reducedMotion;
                    ColorAnimation {
                        duration: passwordRoot.reducedMotion ? 0 : 200
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale { enabled: !passwordRoot.reducedMotion;
                    NumberAnimation {
                        duration: passwordRoot.reducedMotion ? 0 : 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: submitMouseArea
                    property bool hovered: false
                    anchors.fill: parent
                    hoverEnabled: inputRect.buffer !== "" && !inputRect.isLoading
                    cursorShape: hoverEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onEntered: hovered = true
                    onExited: hovered = false
                    onClicked: {
                        if (inputRect.buffer.length === 0 || inputRect.isLoading)
                            return;
                        passwordRoot.submitRequested();
                    }
                }
            }
        }

        Behavior on opacity { enabled: !passwordRoot.reducedMotion;
            NumberAnimation {
                duration: passwordRoot.reducedMotion ? 0 : 300
                easing.type: Easing.OutBack
            }
        }
    }
}
