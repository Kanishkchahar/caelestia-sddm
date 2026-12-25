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
        anchors.margins: 18
        spacing: 10

        // Modern Window Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Row {
                spacing: 6
                Layout.alignment: Qt.AlignVCenter

                Rectangle { width: 9; height: 9; radius: 4.5; color: config.error; opacity: 0.85 }
                Rectangle { width: 9; height: 9; radius: 4.5; color: config.secondary; opacity: 0.85 }
                Rectangle { width: 9; height: 9; radius: 4.5; color: config.primary; opacity: 0.85 }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: titleText.implicitWidth + 16
                implicitHeight: 22
                radius: 11
                color: Qt.rgba(1, 1, 1, 0.06)
                border.width: 1
                border.color: "#1cffffff"

                Text {
                    id: titleText
                    renderType: Text.QtRendering
                    anchors.centerIn: parent
                    text: "archfetch"
                    color: config.secondary
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Logo & Specs
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 18

            Image {
                Layout.preferredWidth: 116
                Layout.preferredHeight: 116
                Layout.alignment: Qt.AlignVCenter
                source: "../assets/arch-linux.svg"
                sourceSize: Qt.size(160, 160)
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                transform: Translate { x: -28 }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 6

                Repeater {
                    model: [
                        { icon: "\ue9b0", label: "WM", val: root.session },
                        { icon: "\ue7fd", label: "USER", val: root.currentUser },
                        { icon: "\ue30a", label: "OS", val: root.os },
                        { icon: "\ue894", label: "HOST", val: root.host }
                    ]

                    RowLayout {
                        required property var modelData
                        spacing: 8

                        MaterialIcon {
                            text: modelData.icon
                            color: config.secondary
                            opacity: 0.85
                            pointSize: 13
                        }

                        Text {
                            renderType: Text.QtRendering
                            text: modelData.label
                            color: config.secondary
                            opacity: 0.72
                            font.family: "CaskaydiaCove NF"
                            font.pixelSize: 12
                            Layout.preferredWidth: 38
                        }

                        Text {
                            renderType: Text.QtRendering
                            text: modelData.val
                            color: config.text
                            font.family: "CaskaydiaCove NF"
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.maximumWidth: 110
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        // Color Palette Bar
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6

            Text {
                renderType: Text.QtRendering
                Layout.alignment: Qt.AlignHCenter
                text: root.hoveredSwatchHex !== "" ? (root.hoveredSwatchName + "  •  " + root.hoveredSwatchHex) : "THEME PALETTE"
                color: config.text
                opacity: root.hoveredSwatchHex !== "" ? 0.90 : 0.45
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 10
                font.letterSpacing: 1.0

                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: dotsRow.implicitWidth + 18
                implicitHeight: dotsRow.implicitHeight + 12
                radius: 16
                color: Qt.rgba(1, 1, 1, 0.04)
                border.width: 1
                border.color: "#18ffffff"

                RowLayout {
                    id: dotsRow
                    anchors.centerIn: parent
                    spacing: 9

                    Repeater {
                        model: [
                            { name: "bg", hex: config.background },
                            { name: "primary", hex: config.primary },
                            { name: "text", hex: config.text },
                            { name: "surface", hex: config.textDark },
                            { name: "accent", hex: config.secondary },
                            { name: "success", hex: Qt.lighter(config.onSuccess, 3.4) },
                            { name: "muted", hex: config.inverseOnSurface }
                        ]

                        Rectangle {
                            id: swatchRect
                            required property var modelData
                            property bool hovered: false
                            width: 20
                            height: 20
                            radius: 10
                            color: modelData.hex
                            border.width: 1
                            border.color: swatchRect.hovered ? "#90ffffff" : "#30ffffff"
                            scale: swatchRect.hovered ? 1.22 : 1.0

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
    }
}
