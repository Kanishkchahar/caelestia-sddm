pragma ComponentBehavior: Bound
import Qt5Compat.GraphicalEffects
import QtQuick

Item {
    id: root

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"
    property color backdropColor: "#a52b32"

    property real loadingPulse: 1
    scale: loadingPulse
    SequentialAnimation on loadingPulse {
        running: root.isLoading && !root.reducedMotion
        loops: Animation.Infinite
        NumberAnimation { to: 1.025; duration: 800; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 800; easing.type: Easing.InOutSine }
    }
    onIsLoadingChanged: if (!isLoading) loadingPulse = 1
    z: 2

    readonly property bool effectsSupported: GraphicsInfo.api !== GraphicsInfo.Software
    property real popoutHeight: 36
    property bool hovered: false
    property bool isLoading: false
    property real pointerTiltX: 0
    property real pointerTiltY: 0
    readonly property real targetRadius: Math.min(width, height) / 2

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: {
            root.hovered = false;
            root.pointerTiltX = 0;
            root.pointerTiltY = 0;
        }
        onPositionChanged: function (mouse) {
            root.pointerTiltX = ((mouse.x / width) - 0.5) * 8;
            root.pointerTiltY = ((mouse.y / height) - 0.5) * 6;
        }
    }

    // A fine orbit gives the portrait a quiet, continuous sense of depth.
    Item {
        anchors.centerIn: parent
        width: parent.width + 28
        height: width
        opacity: root.hovered || root.isLoading ? 0.85 : 0.35
        Behavior on opacity { enabled: !root.reducedMotion; NumberAnimation { duration: 350 } }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(Qt.color(root.themeColors.secondary).r, Qt.color(root.themeColors.secondary).g, Qt.color(root.themeColors.secondary).b, 0.24)
        }
        Item {
            anchors.fill: parent
            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 24000
                loops: Animation.Infinite
                running: root.visible && !root.reducedMotion
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: -3
                width: 6
                height: 6
                radius: 3
                color: root.themeColors.secondary
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -2
                width: 4
                height: 4
                radius: 2
                color: root.themeColors.primary
            }
        }
    }

    // --- Frosted Glass Backdrop Shape (stays steady on hover) ---
    Item {
        id: card3d
        anchors.fill: parent
        z: 2

        Rectangle {
            id: shapeMask
            anchors.fill: parent
            radius: root.targetRadius
            antialiasing: true
            clip: true
            border.width: root.isLoading ? 2.5 : 1.2
            border.color: root.isLoading ? root.themeColors.primary : root.themeColors.outline

            SequentialAnimation on opacity {
                running: root.isLoading && !root.reducedMotion
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 0.72; duration: 650; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.72; to: 1.0; duration: 650; easing.type: Easing.InOutSine }
            }

            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: root.backdropColor }
                GradientStop { position: 0.55; color: root.backdropColor }
                GradientStop { position: 1.0; color: root.backdropColor }
            }

            Behavior on border.color { enabled: !root.reducedMotion;
                ColorAnimation { duration: 220 }
            }
        }

        // The portrait breaks out of the circle above, while its lower edge stays round.
        Item {
            id: popOutMask
            x: 0
            y: portraitLayer.y
            width: card3d.width
            height: portraitLayer.height
            visible: false

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: parent.height - card3d.height / 2
                color: "#000000"
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: card3d.height
                radius: shapeMask.radius
                color: "#000000"
            }
        }

        // The foreground portrait lifts and tilts over the steady glass backdrop.
        // A transparent cutout makes the pop-out edge read clearly; ordinary images
        // still get the same motion while remaining clipped by the avatar frame.
        Item {
            id: portraitLayer
            x: 0
            property real floatOffset: 0
            y: -root.popoutHeight - ((root.hovered && !root.reducedMotion) ? 8 : 0) - floatOffset
            width: card3d.width
            height: card3d.height + root.popoutHeight
            z: 4
            layer.enabled: root.effectsSupported
            layer.effect: OpacityMask {
                maskSource: popOutMask
            }

            SequentialAnimation on floatOffset {
                running: !root.reducedMotion
                loops: Animation.Infinite
                NumberAnimation {
                    from: 0
                    to: 2
                    duration: 1900
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    from: 2
                    to: 0
                    duration: 1900
                    easing.type: Easing.InOutSine
                }
            }

            Behavior on y { enabled: !root.reducedMotion;
                NumberAnimation {
                    duration: (root.hovered && !root.reducedMotion) ? 260 : 420
                    easing.type: Easing.OutCubic
                }
            }

            Image {
                id: cutoutImage
                property var avatarCandidates: ["../assets/avatar-cutout.png", "../assets/avatar.jpg", "../assets/avatar.png", "../assets/avatar.face.icon", "../assets/avatar.face"]
                property int candidateIndex: 0

                function loadNext() {
                    if (candidateIndex < avatarCandidates.length) {
                        source = avatarCandidates[candidateIndex];
                        candidateIndex++;
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: card3d.width * 1.22
                height: card3d.height + root.popoutHeight
                fillMode: Image.PreserveAspectFit
                verticalAlignment: Image.AlignBottom
                mipmap: true
                smooth: true
                antialiasing: true
                asynchronous: true
                scale: (root.hovered && !root.reducedMotion) ? 1.08 : 1.0
                transformOrigin: Item.Bottom
                transform: [
                    Rotation {
                        origin.x: cutoutImage.width / 2
                        origin.y: cutoutImage.height
                        axis.x: 1
                        axis.y: 0
                        axis.z: 0
                        angle: (root.hovered && !root.reducedMotion) ? -4 + root.pointerTiltY : 0

                        Behavior on angle { enabled: !root.reducedMotion;
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }
                    },
                    Rotation {
                        origin.x: cutoutImage.width / 2
                        origin.y: cutoutImage.height
                        axis.x: 0
                        axis.y: 1
                        axis.z: 0
                        angle: (root.hovered && !root.reducedMotion) ? root.pointerTiltX : 0

                        Behavior on angle { enabled: !root.reducedMotion;
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                ]
                layer.enabled: root.effectsSupported
                layer.effect: DropShadow {
                    radius: 20
                    samples: 25
                    color: "#b5000000"
                    horizontalOffset: 0
                    verticalOffset: 10
                    transparentBorder: true
                }
                onStatusChanged: {
                    if (status === Image.Error)
                        retryTimer.start();
                }
                Component.onCompleted: loadNext()

                Timer {
                    id: retryTimer
                    interval: 0
                    onTriggered: cutoutImage.loadNext()
                }

                Behavior on scale { enabled: !root.reducedMotion;
                    SpringAnimation {
                        spring: 7.5
                        damping: 0.65
                    }
                }
            }
        }
    }
}
