pragma ComponentBehavior: Bound
import Qt5Compat.GraphicalEffects
import QtQuick

Item {
    id: root

    z: 2

    /// Avatar shape: "hexagon" (sleek squircle) or "circle"
    property string avatarShape: "hexagon"
    property bool hovered: false
    property bool isLoading: false
    signal toggleShape
    readonly property real targetRadius: root.avatarShape === "circle" ? Math.min(width, height) / 2 : Math.min(width, height) * 0.26

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.toggleShape()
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
            border.color: root.isLoading ? config.primary : (root.hovered ? "#b8ffffff" : "#58ffffff")

            // Inner subtle glass bezel
            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                radius: Math.max(0, shapeMask.radius - 4)
                color: "transparent"
                border.width: 1
                border.color: "#22ffffff"
                z: 4
            }

            SequentialAnimation on opacity {
                running: root.isLoading
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 0.72; duration: 650; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.72; to: 1.0; duration: 650; easing.type: Easing.InOutSine }
            }
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(
                        Math.min(1, Qt.color(config.secondary).r * 0.65 + 0.14),
                        Math.min(1, Qt.color(config.secondary).g * 0.65 + 0.14),
                        Math.min(1, Qt.color(config.secondary).b * 0.65 + 0.14),
                        0.32
                    )
                }
                GradientStop {
                    position: 0.55
                    color: Qt.rgba(
                        Qt.color(config.primary).r * 0.6,
                        Qt.color(config.primary).g * 0.6,
                        Qt.color(config.primary).b * 0.6,
                        0.26
                    )
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(
                        Qt.color(config.subComponents).r,
                        Qt.color(config.subComponents).g,
                        Qt.color(config.subComponents).b,
                        0.50
                    )
                }
            }

            Behavior on radius {
                NumberAnimation {
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                ColorAnimation { duration: 220 }
            }
        }

        // Fine cyan rim highlight
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: shapeMask.radius * 0.45
            anchors.rightMargin: shapeMask.radius * 0.45
            anchors.topMargin: 1
            height: 1.5
            radius: 1
            z: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#00ffffff" }
                GradientStop { position: 0.5; color: "#70ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
        }

        // Pop-out mask: rounded at the bottom (matching shapeMask), open at the top
        Item {
            id: popOutMask
            x: 0
            y: -48
            width: card3d.width
            height: card3d.height + 48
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

        // Cutout portrait: only this scales up on hover while the backdrop stays fixed
        Item {
            x: 0
            y: -48
            width: card3d.width
            height: card3d.height + 48
            z: 4
            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: popOutMask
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
                width: card3d.width * 0.92
                height: card3d.height + 28
                fillMode: Image.PreserveAspectFit
                verticalAlignment: Image.AlignBottom
                mipmap: true
                smooth: true
                antialiasing: true
                asynchronous: true
                scale: root.hovered ? 1.09 : 1.0
                transformOrigin: Item.Bottom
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

                Behavior on scale {
                    SpringAnimation {
                        spring: 7.5
                        damping: 0.65
                    }
                }
            }
        }
    }
}
