import "."
import QtQuick

Item {
    id: root

    property alias color: quote.color
    property alias maxWidth: quote.width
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
                    root.quotesList = [
                        { text: "What we think, we become.", author: "Buddha" },
                        { text: "Simplicity is the ultimate sophistication.", author: "Leonardo da Vinci" },
                        { text: "Well begun is half done.", author: "Aristotle" },
                        { text: "Focus is saying no to a hundred good ideas.", author: "Steve Jobs" },
                        { text: "Talk is cheap. Show me the code.", author: "Linus Torvalds" },
                        { text: "The only true wisdom is in knowing you know nothing.", author: "Socrates" }
                    ];
                    root.nextQuote();
                }
            };
            xhr.send();
        }
    }

    Column {
        id: quoteColumn
        anchors.centerIn: parent
        spacing: 12

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: quoteTagRow.implicitWidth + 16
            height: 24
            radius: 12
            color: Qt.rgba(Qt.color(config.primary).r, Qt.color(config.primary).g, Qt.color(config.primary).b, 0.20)
            border.width: 1
            border.color: "#28ffffff"

            Row {
                id: quoteTagRow
                anchors.centerIn: parent
                spacing: 5

                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\ue244"
                    color: config.secondary
                    pointSize: 14
                }

                Text {
                    renderType: Text.QtRendering
                    anchors.verticalCenter: parent.verticalCenter
                    text: "DAILY NOTE"
                    color: config.secondary
                    font.family: "CaskaydiaCove NF"
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.2
                }
            }
        }

        Text {
            id: quote

            renderType: Text.QtRendering
            width: 100
            text: ""
            color: config.text
            font.pixelSize: 21
            font.family: "Rubik"
            font.italic: true
            lineHeight: 1.42
            lineHeightMode: Text.ProportionalHeight
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(quote.width, author.implicitWidth + 28)
            height: 30
            radius: 15
            antialiasing: true
            color: Qt.rgba(1, 1, 1, 0.06)
            border.width: 1
            border.color: "#1effffff"

            Text {
                id: author

                renderType: Text.QtRendering
                anchors.centerIn: parent
                width: Math.min(quote.width - 16, implicitWidth)
                text: ""
                color: config.secondary
                font.pixelSize: 13
                font.family: "Rubik"
                font.weight: Font.Medium
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
