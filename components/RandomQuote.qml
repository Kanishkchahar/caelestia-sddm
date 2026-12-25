import "."
import QtQuick

Item {
    id: root

    property var themeColors: config
    readonly property bool reducedMotion: config.reducedMotion === "true"

    property alias color: quote.color
    property alias maxWidth: quote.width
    property bool centered: false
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
        if (quote.text === "" || reducedMotion) {
            quote.text = quotesList[idx].text;
            author.text = "" + quotesList[idx].author;
        } else {
            pendingQuote = quotesList[idx].text;
            pendingAuthor = "" + quotesList[idx].author;
            quoteFadeAnim.restart();
        }
    }

    SequentialAnimation {
        id: quoteFadeAnim
        ParallelAnimation {
            NumberAnimation { target: quoteColumn; property: "opacity"; to: 0; duration: 160; easing.type: Easing.InCubic }
            NumberAnimation { target: quoteMotion; property: "y"; to: -12; duration: 160; easing.type: Easing.InCubic }
        }
        ScriptAction {
            script: {
                quote.text = root.pendingQuote;
                author.text = root.pendingAuthor;
            }
        }
        PropertyAction { target: quoteMotion; property: "y"; value: 16 }
        ParallelAnimation {
            NumberAnimation { target: quoteColumn; property: "opacity"; to: 1; duration: 360; easing.type: Easing.OutCubic }
            NumberAnimation { target: quoteMotion; property: "y"; to: 0; duration: 480; easing.type: Easing.OutExpo }
        }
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
        transform: Translate { id: quoteMotion }
        anchors.left: root.centered ? undefined : parent.left
        anchors.horizontalCenter: root.centered ? parent.horizontalCenter : undefined
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Text {
            visible: !root.centered
            text: "A LITTLE PERSPECTIVE"
            color: root.themeColors.secondary
            opacity: 0.55
            font.family: "Rubik"
            font.pixelSize: 11
            font.letterSpacing: 3
        }
        Text {
            id: quote
            renderType: Text.QtRendering
            width: 770
            horizontalAlignment: root.centered ? Text.AlignHCenter : Text.AlignLeft
            color: root.themeColors.text
            font.pixelSize: root.centered ? (text.length > 100 ? 22 : 26) : (text.length > 120 ? 28 : 32)
            font.family: "serif"
            font.italic: true
            lineHeight: 1.2
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }
        Row {
            anchors.horizontalCenter: root.centered ? parent.horizontalCenter : undefined
            spacing: 12
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 22; height: 1
                color: root.themeColors.secondary
                opacity: 0.5
            }
            Text {
                id: author
                width: root.centered ? undefined : quote.width - 100
                color: root.themeColors.secondary
                opacity: 0.72
                font.pixelSize: 13
                font.family: "Rubik"
                elide: Text.ElideRight
            }
        }
    }
}
