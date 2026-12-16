pragma ComponentBehavior: Bound
import "."
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property bool playFocused: false
    property bool running: false
    property bool gameOver: false
    property int score: 0
    property int highScore: 0
    property real speed: 5.8

    // Dino physics
    property real dinoY: 0
    property real dinoVy: 0
    readonly property real gravity: -0.68
    readonly property real jumpVelocity: 12.8
    readonly property real groundHeight: 44
    readonly property real dinoX: 44
    readonly property real dinoW: 40
    readonly property real dinoH: 44

    property var obstacles: []
    property real spawnCooldown: 40
    property real groundOffset: 0
    property real cloudOffset: 0
    property int animTick: 0

    function startOrJump() {
        root.playFocused = true;
        if (root.gameOver) {
            resetGame();
            root.running = true;
            return;
        }
        if (!root.running) {
            root.running = true;
            jump();
            return;
        }
        jump();
    }

    function jump() {
        if (root.dinoY <= 1)
            root.dinoVy = root.jumpVelocity;
    }

    function resetGame() {
        root.dinoY = 0;
        root.dinoVy = 0;
        root.obstacles = [];
        root.score = 0;
        root.speed = 5.8;
        root.spawnCooldown = 40;
        root.gameOver = false;
    }

    function padScore(n) {
        const s = String(Math.floor(n));
        return ("00000" + s).slice(-5);
    }

    Timer {
        id: gameLoop
        interval: 16
        repeat: true
        running: root.running && !root.gameOver
        onTriggered: {
            root.animTick = (root.animTick + 1) % 1000;

            if (root.dinoY > 0 || root.dinoVy !== 0) {
                root.dinoY += root.dinoVy;
                root.dinoVy += root.gravity;
                if (root.dinoY <= 0) {
                    root.dinoY = 0;
                    root.dinoVy = 0;
                }
            }

            root.groundOffset = (root.groundOffset + root.speed) % 32;
            root.cloudOffset = (root.cloudOffset + root.speed * 0.28) % Math.max(1, viewport.width + 120);

            root.score += 1;
            if (root.score > root.highScore)
                root.highScore = root.score;
            root.speed = Math.min(13.0, 5.8 + root.score / 220.0);

            root.spawnCooldown -= 1;
            if (root.spawnCooldown <= 0) {
                const isBird = root.score > 200 && Math.random() < 0.28;
                const count = isBird ? 1 : (1 + Math.floor(Math.random() * 3));
                const w = isBird ? 34 : (count === 1 ? 14 : (count === 2 ? 26 : 36));
                const h = isBird ? 20 : (count === 1 ? 34 : 30);
                const yOffset = isBird ? (Math.random() < 0.5 ? 36 : 60) : 0;
                const next = root.obstacles.slice();
                next.push({ x: viewport.width + 24, w: w, h: h, yOff: yOffset, count: count, kind: isBird ? "bird" : "cactus" });
                root.obstacles = next;
                root.spawnCooldown = Math.max(30, 62 - root.speed * 2.3 + Math.random() * 30);
            }

            const updated = [];
            const dinoLeft = root.dinoX + 6;
            const dinoRight = root.dinoX + root.dinoW - 8;
            const dinoBottom = root.dinoY + 2;
            const dinoTop = root.dinoY + root.dinoH - 6;

            for (let i = 0; i < root.obstacles.length; i++) {
                const obs = root.obstacles[i];
                const nx = obs.x - root.speed;
                if (nx + obs.w < -20)
                    continue;

                const obsLeft = nx + 2;
                const obsRight = nx + obs.w - 2;
                const obsBottom = obs.yOff;
                const obsTop = obs.yOff + obs.h - 2;

                if (dinoRight > obsLeft && dinoLeft < obsRight && dinoTop > obsBottom && dinoBottom < obsTop) {
                    root.gameOver = true;
                    root.running = false;
                }

                updated.push({ x: nx, w: obs.w, h: obs.h, yOff: obs.yOff, count: obs.count, kind: obs.kind });
            }
            root.obstacles = updated;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        // Top HUD
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                implicitWidth: titleRow.implicitWidth + 16
                implicitHeight: 24
                radius: 12
                color: Qt.rgba(Qt.color(config.primary).r, Qt.color(config.primary).g, Qt.color(config.primary).b, root.playFocused ? 0.36 : 0.22)
                border.width: 1
                border.color: root.playFocused ? config.primary : "#2effffff"

                Row {
                    id: titleRow
                    anchors.centerIn: parent
                    spacing: 6

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uea28"
                        color: config.secondary
                        pointSize: 14
                    }

                    Text {
                        renderType: Text.QtRendering
                        anchors.verticalCenter: parent.verticalCenter
                        text: "DINO RUN"
                        color: config.secondary
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.2
                    }
                }
            }

            Rectangle {
                visible: root.playFocused
                implicitWidth: focusHintText.implicitWidth + 12
                implicitHeight: 22
                radius: 11
                color: Qt.rgba(1, 1, 1, 0.08)
                border.width: 1
                border.color: "#22ffffff"

                Text {
                    id: focusHintText
                    renderType: Text.QtRendering
                    anchors.centerIn: parent
                    text: "SPACE / ↑"
                    color: config.text
                    opacity: 0.78
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                renderType: Text.QtRendering
                visible: root.highScore > 0
                text: "HI " + root.padScore(root.highScore)
                color: config.secondary
                opacity: 0.78
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 13
                font.bold: true
            }

            Text {
                renderType: Text.QtRendering
                text: root.padScore(root.score)
                color: config.text
                font.family: "CaskaydiaCove NF"
                font.pixelSize: 14
                font.bold: true
            }
        }

        // Game Viewport
        Rectangle {
            id: viewport
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 18
            color: Qt.rgba(1, 1, 1, 0.04)
            border.width: 1
            border.color: root.playFocused ? config.primary : "#28ffffff"
            clip: true

            Behavior on border.color { ColorAnimation { duration: 150 } }

            // Subtle ambient clouds
            Rectangle {
                x: viewport.width - (root.cloudOffset % (viewport.width + 120))
                y: 34
                width: 52
                height: 14
                radius: 7
                color: Qt.rgba(1, 1, 1, 0.10)
            }

            Rectangle {
                x: viewport.width - ((root.cloudOffset + viewport.width * 0.52) % (viewport.width + 120))
                y: 66
                width: 36
                height: 11
                radius: 5.5
                color: Qt.rgba(1, 1, 1, 0.08)
            }

            // Ground horizon line
            Rectangle {
                id: groundLine
                anchors.left: parent.left
                anchors.right: parent.right
                y: viewport.height - root.groundHeight
                height: 2
                color: Qt.rgba(1, 1, 1, 0.35)
            }

            // Scrolling ground pebbles
            Repeater {
                model: 20

                Rectangle {
                    required property int index
                    x: (index * 32) - root.groundOffset
                    y: viewport.height - root.groundHeight + 9 + ((index % 2) * 7)
                    width: (index % 3 === 0) ? 14 : 7
                    height: 2
                    radius: 1
                    color: Qt.rgba(1, 1, 1, 0.22)
                }
            }

            // Obstacles (Crisp Cactus Clusters & Birds)
            Repeater {
                model: root.obstacles

                Item {
                    id: obsItem
                    required property var modelData
                    x: modelData.x
                    y: viewport.height - root.groundHeight - modelData.h - modelData.yOff
                    width: modelData.w
                    height: modelData.h

                    // Cactus cluster (1, 2, or 3 slender cacti)
                    Row {
                        id: cactusRow
                        visible: obsItem.modelData.kind === "cactus"
                        anchors.bottom: parent.bottom
                        spacing: 4

                        Repeater {
                            model: obsItem.modelData.count

                            Item {
                                required property int index
                                readonly property real stemH: obsItem.height - (index === 1 ? 6 : 0)
                                width: 8
                                height: stemH
                                y: obsItem.height - height

                                // Main stem
                                Rectangle {
                                    anchors.fill: parent
                                    radius: 3
                                    color: config.secondary
                                }

                                // Left branch
                                Rectangle {
                                    x: -4
                                    y: parent.height * 0.32
                                    width: 5
                                    height: 3
                                    radius: 1.5
                                    color: config.secondary
                                }
                                Rectangle {
                                    x: -4
                                    y: parent.height * 0.16
                                    width: 3
                                    height: parent.height * 0.22
                                    radius: 1.5
                                    color: config.secondary
                                }

                                // Right branch
                                Rectangle {
                                    x: parent.width - 1
                                    y: parent.height * 0.42
                                    width: 5
                                    height: 3
                                    radius: 1.5
                                    color: config.secondary
                                }
                                Rectangle {
                                    x: parent.width + 1
                                    y: parent.height * 0.24
                                    width: 3
                                    height: parent.height * 0.24
                                    radius: 1.5
                                    color: config.secondary
                                }
                            }
                        }
                    }

                    // Flying Bird
                    Item {
                        visible: obsItem.modelData.kind === "bird"
                        anchors.fill: parent

                        Rectangle {
                            x: 6
                            y: 6
                            width: 22
                            height: 9
                            radius: 4
                            color: config.primary
                        }
                        // Beak
                        Rectangle {
                            x: 0
                            y: 8
                            width: 8
                            height: 4
                            radius: 2
                            color: config.secondary
                        }
                        // Flapping wing
                        Rectangle {
                            x: 13
                            y: (Math.floor(root.animTick / 8) % 2 === 0) ? -2 : 12
                            width: 10
                            height: 8
                            radius: 3
                            color: config.secondary
                        }
                    }
                }
            }

            // Crisp Pixel-Art T-Rex (always bright & visible, 2-frame leg animation)
            Item {
                id: dinoSprite
                readonly property color dinoColor: root.gameOver ? config.error : config.text
                readonly property int legFrame: (root.running && root.dinoY <= 1) ? (Math.floor(root.animTick / 6) % 2) : 0

                width: root.dinoW
                height: root.dinoH
                x: root.dinoX
                y: viewport.height - root.groundHeight - root.dinoH - root.dinoY

                // Head
                Rectangle { x: 18; y: 0; width: 20; height: 14; radius: 3; color: dinoSprite.dinoColor }
                // Snout jaw
                Rectangle { x: 24; y: 12; width: 12; height: 4; radius: 1.5; color: dinoSprite.dinoColor }
                // Eye cutout
                Rectangle { x: 24; y: 3; width: 3.5; height: 3.5; radius: 1.5; color: config.background }
                // Neck & Torso
                Rectangle { x: 12; y: 12; width: 14; height: 20; radius: 3; color: dinoSprite.dinoColor }
                Rectangle { x: 8; y: 18; width: 16; height: 14; radius: 3; color: dinoSprite.dinoColor }
                // Tail
                Rectangle { x: 0; y: 16; width: 10; height: 8; radius: 2; color: dinoSprite.dinoColor }
                Rectangle { x: 2; y: 12; width: 5; height: 6; radius: 2; color: dinoSprite.dinoColor }
                // Tiny arm
                Rectangle { x: 26; y: 20; width: 6; height: 3.5; radius: 1.5; color: dinoSprite.dinoColor }
                Rectangle { x: 29; y: 22; width: 3; height: 4; radius: 1; color: dinoSprite.dinoColor }
                // Left leg
                Rectangle {
                    x: 11
                    y: 31
                    width: 5
                    height: dinoSprite.legFrame === 1 ? 8 : 13
                    radius: 2
                    color: dinoSprite.dinoColor
                }
                // Right leg
                Rectangle {
                    x: 19
                    y: 31
                    width: 5
                    height: dinoSprite.legFrame === 0 && root.running && root.dinoY <= 1 ? 8 : 13
                    radius: 2
                    color: dinoSprite.dinoColor
                }
            }

            // Start / Game Over Overlay
            Rectangle {
                anchors.fill: parent
                visible: !root.running
                color: root.gameOver ? Qt.rgba(0, 0, 0, 0.42) : "transparent"

                Column {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -14
                    spacing: 10

                    Text {
                        renderType: Text.QtRendering
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.gameOver ? "GAME OVER" : "T-REX RUNNER"
                        color: root.gameOver ? config.error : config.text
                        font.family: "CaskaydiaCove NF"
                        font.pixelSize: root.gameOver ? 20 : 15
                        font.bold: true
                        font.letterSpacing: 1.6
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: playPillRow.implicitWidth + 24
                        height: 32
                        radius: 16
                        color: Qt.rgba(Qt.color(config.primary).r, Qt.color(config.primary).g, Qt.color(config.primary).b, 0.40)
                        border.width: 1
                        border.color: "#55ffffff"

                        Row {
                            id: playPillRow
                            anchors.centerIn: parent
                            spacing: 6

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.gameOver ? "\ue5d5" : "\ue037"
                                color: config.text
                                pointSize: 16
                            }

                            Text {
                                renderType: Text.QtRendering
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.gameOver ? "Play Again" : "Click or Space"
                                color: config.text
                                font.family: "Rubik"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: root.startOrJump()
            }
        }
    }
}
