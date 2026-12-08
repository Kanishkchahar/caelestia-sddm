import "."
import QtQuick

Item {
    id: root

    property alias color: quote.color
    property alias maxWidth: quote.width
    property bool hovered: false
    property var quotesList: []
    property int currentIndex: -1
    property string pendingQuote: ""
    property string pendingAuthor: ""

    function nextQuote() {
        if (!quotesList || quotesList.length === 0)
            return;
        let idx = Math.floor(Math.random() * quotesList.length);
        if (quotesList.length > 1 && idx === currentIndex)
            idx = (idx + 1) % quotesList.length;
        currentIndex = idx;
        if (quote.text === "") {
            quote.text = quotesList[idx].text;
            author.text = "— " + quotesList[idx].author;
        } else {
            pendingQuote = quotesList[idx].text;
            pendingAuthor = "— " + quotesList[idx].author;
            quoteFadeAnim.restart();
        }
    }

    SequentialAnimation {
        id: quoteFadeAnim
        NumberAnimation { target: quoteColumn; property: "opacity"; to: 0.0; duration: 140; easing.type: Easing.OutQuad }
        ScriptAction {
            script: {
                quote.text = root.pendingQuote;
                author.text = root.pendingAuthor;
            }
        }
        NumberAnimation { target: quoteColumn; property: "opacity"; to: 1.0; duration: 220; easing.type: Easing.InOutQuad }
    }

    anchors.fill: parent

    Item {
        Component.onCompleted: {
            const xhr = new XMLHttpRequest();
            xhr.open("GET", Qt.resolvedUrl("../config/quotes.json"));
            xhr.onreadystatechange = function () {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    try {
                        if (xhr.responseText) {
                            const data = JSON.parse(xhr.responseText);
                            if (data && data.length > 0) {
                                root.quotesList = data;
                                root.nextQuote();
                                return;
                            }
                        }
                    } catch (e) {
                        console.log("Quotes fallback used:", e);
                    }
                    quote.text = "What we think, we become.";
                    author.text = "— Buddha";
                }
            };
            xhr.send();
        }
    }

    Column {
        id: quoteColumn
        anchors.centerIn: parent
        spacing: 10

        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\ue244"
            color: config.secondary
            opacity: 0.65
            pointSize: 22
        }

        Text {
            id: quote

            width: 100
            text: ""
            color: config.text
            font.pointSize: 13
            font.family: "Rubik"
            font.italic: true
            lineHeight: 1.32
            lineHeightMode: Text.ProportionalHeight
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 32
            height: 1.5
            radius: 1
            color: config.secondary
            opacity: 0.45
        }

        Text {
            id: author

            width: quote.width
            text: ""
            color: config.secondary
            font.pointSize: 11
            font.family: "CaskaydiaCove NF"
            font.bold: true
            font.letterSpacing: 1
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "click for next"
            color: config.text
            opacity: root.hovered ? 0.45 : 0.0
            font.pointSize: 8
            font.family: "CaskaydiaCove NF"
            font.letterSpacing: 1

            Behavior on opacity {
                NumberAnimation { duration: 180 }
            }
        }
    }
}
