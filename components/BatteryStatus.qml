pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel

Item {
    id: root
    property var themeColors: config
    property url supplyDirectory: "file:///sys/class/power_supply"
    width: notices.width
    height: notices.height

    FolderListModel {
        id: supplies
        folder: root.supplyDirectory
        showFiles: false
        showDirs: true
        showDotAndDotDot: false
    }
    Column {
        id: notices
        spacing: 0
        Repeater {
            model: supplies
            delegate: Text {
                id: notice
                required property url fileUrl
                property int percentage: -1
                property bool systemBattery: false
                property bool charging: false
                readonly property bool low: systemBattery && percentage >= 0 && percentage <= 20
                objectName: "batteryNotice"
                visible: low
                height: low ? implicitHeight + 6 : 0
                text: low ? "Battery " + percentage + "% · " + (charging ? "Charging" : "Connect charger") : ""
                font.family: "Rubik"
                font.pixelSize: 13
                color: root.themeColors.error

                function refresh() {
                    const request = new XMLHttpRequest();
                    request.open("GET", fileUrl + "/uevent");
                    request.onreadystatechange = function() {
                        if (request.readyState !== XMLHttpRequest.DONE) return;
                        const fields = {};
                        for (const line of request.responseText.split("\n")) {
                            const separator = line.indexOf("=");
                            if (separator > 0) fields[line.slice(0, separator)] = line.slice(separator + 1).trim();
                        }
                        const capacity = Number(fields.POWER_SUPPLY_CAPACITY);
                        notice.systemBattery = fields.POWER_SUPPLY_TYPE === "Battery"
                            && fields.POWER_SUPPLY_SCOPE !== "Device"
                            && fields.POWER_SUPPLY_PRESENT !== "0";
                        notice.percentage = Number.isFinite(capacity) && capacity >= 0 && capacity <= 100 ? Math.round(capacity) : -1;
                        notice.charging = fields.POWER_SUPPLY_STATUS === "Charging" || fields.POWER_SUPPLY_STATUS === "Full";
                    };
                    request.send();
                }
                Component.onCompleted: refresh()
                Timer { interval: 30000; running: true; repeat: true; onTriggered: notice.refresh() }
            }
        }
    }
}
