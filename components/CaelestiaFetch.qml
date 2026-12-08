pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property bool firstInput
    required property string currentSession
    required property string currentUser
    required property int rectHeight

    property string os: (config.os || "Arch").split(" ")[0]
    property string host: config.host || "localhost"
    property string session: (root.currentSession || "Hyprland").split(" ")[0]
    property string hoveredSwatchName: ""
    property string hoveredSwatchHex: ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 8

        // Title Bar
        RowLayout {
            spacing: 12
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop

            Rectangle {
                id: termBadge
                property bool hovered: false
                width: 32
                height: 32
                radius: 10
                color: config.secondary
                border.width: 1
                border.color: hovered ? "#60ffffff" : "#25ffffff"
                scale: hovered ? 1.08 : 1.0

                Behavior on scale { SpringAnimation { spring: 5.0; damping: 0.55 } }

                Text {
                    renderType: Text.NativeRendering
                    anchors.centerIn: parent
                    color: config.background
                    text: ">"
                    font.family: "CaskaydiaCove NF"
                    font.pointSize: 14
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: termBadge.hovered = true
                    onExited: termBadge.hovered = false
                }
            }

            Text {
                renderType: Text.NativeRendering
                color: config.text
                text: "caelestiafetch.sh"
                font.family: "CaskaydiaCove NF"
                font.pointSize: 13
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Item {
            Layout.fillHeight: true
        }

        // Logo & Specs
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 24

            Logo {
                skipIntroAnimation: root.firstInput
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: 108
                Layout.preferredHeight: 76
            }

            RowLayout {
                spacing: 8
                Layout.alignment: Qt.AlignVCenter

                Text {
                    renderType: Text.NativeRendering
                    text: "WM     :\nUSER   :\nOS     :\nHOST   :"
                    color: config.secondary
                    font.pixelSize: 15
                    font.family: "CaskaydiaCove NF"
                    lineHeight: 26
                    lineHeightMode: Text.FixedHeight
                }

                Text {
                    renderType: Text.NativeRendering
                    text: root.session + "\n" + root.currentUser + "\n" + root.os + "\n" + root.host
                    color: config.text
                    font.bold: true
                    font.pixelSize: 15
                    font.family: "CaskaydiaCove NF"
                    lineHeight: 26
                    lineHeightMode: Text.FixedHeight
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }

        // Color Dots + Swatch Inspector
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.hoveredSwatchHex !== "" ? (root.hoveredSwatchName + "  " + root.hoveredSwatchHex) : "theme palette"
                color: config.text
                opacity: root.hoveredSwatchHex !== "" ? 0.85 : 0.38
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 11
                font.letterSpacing: 0.6

                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: dotsRow.implicitWidth + 16
                implicitHeight: dotsRow.implicitHeight + 16
                radius: 16
                color: Qt.rgba(1, 1, 1, 0.04)
                border.width: 1
                border.color: "#18ffffff"

                RowLayout {
                    id: dotsRow
                    anchors.centerIn: parent
                    spacing: 10

                    Repeater {
                        model: [
                            { name: "bg", hex: config.background },
                            { name: "primary", hex: config.primary },
                            { name: "text", hex: config.text },
                            { name: "surface", hex: config.textDark },
                            { name: "accent", hex: config.secondary },
                            { name: "success", hex: config.onSuccess },
                            { name: "muted", hex: config.inverseOnSurface }
                        ]

                        Rectangle {
                            id: swatchRect
                            required property var modelData
                            property bool hovered: false
                            width: 24
                            height: 24
                            color: modelData.hex
                            radius: 8
                            border.width: 1
                            border.color: swatchRect.hovered ? "#70ffffff" : "#25ffffff"
                            scale: swatchRect.hovered ? 1.18 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutBack
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: {
                                    swatchRect.hovered = true;
                                    root.hoveredSwatchName = swatchRect.modelData.name;
                                    root.hoveredSwatchHex = String(swatchRect.modelData.hex);
                                }
                                onExited: {
                                    swatchRect.hovered = false;
                                    if (root.hoveredSwatchName === swatchRect.modelData.name) {
                                        root.hoveredSwatchName = "";
                                        root.hoveredSwatchHex = "";
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            height: 10
        }
    }
}
