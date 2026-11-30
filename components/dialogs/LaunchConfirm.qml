import QtQuick 2.15

// "Launch this game?" - asked before a game starts when Confirm Before
// Launching is on. Answers to a pad or keyboard (left/right to choose,
// accept, cancel), to the mouse and to a finger. theme.qml's launchGame() opens
// it and, on a yes, launches the game.
Item {
    id: dialog;

    anchors.fill: parent;
    visible: open;
    // above every screen
    z: 3000;

    property bool open: false;
    // 0 = Launch, 1 = Cancel
    property int selected: 0;
    property var game: null;

    signal confirmed(var game);

    function show(newGame) {
        game = newGame;
        selected = 0;
        open = true;
        // the keys go to this dialog while it is up
        forceActiveFocus();
    }

    function close() {
        open = false;
        // hand the keys back to whichever screen is showing
        safeArea.forceActiveFocus();
    }

    function choose(index) {
        const chosenGame = game;
        close();

        if (index === 0 && chosenGame) confirmed(chosenGame);
        else sounds.back();
    }

    Keys.onPressed: {
        event.accepted = true;
        if (event.isAutoRepeat) return;

        if (api.keys.isCancel(event)) {
            choose(1);
        } else if (api.keys.isAccept(event)) {
            choose(selected);
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
            selected = 0;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
            selected = 1;
        }
    }

    // dims the screen; a tap outside the box cancels, and so does a right-click
    Rectangle {
        anchors.fill: parent;
        color: '#000000';
        // (Reduce Transparency: nearly opaque)
        opacity: theme.solidPanels ? 0.95 : 0.6;

        MouseArea {
            anchors.fill: parent;
            acceptedButtons: Qt.LeftButton | Qt.RightButton;
            onClicked: choose(1);
        }
    }

    Rectangle {
        id: box;

        width: Math.min(parent.width * .8, Math.max(parent.width * .45, safeArea.height * .95));
        height: heading.height + titleText.height + buttons.height + safeArea.height * .16;
        radius: 12;
        color: theme.current.bgColor;
        border { width: 1; color: theme.current.dividerColor; }
        anchors.centerIn: parent;

        // swallows taps on the box itself
        MouseArea { anchors.fill: parent; }

        Text {
            id: heading;

            text: 'Launch this game?';
            color: theme.current.readableTextColor;
            width: parent.width - safeArea.height * .08;
            horizontalAlignment: Text.AlignHCenter;
            font { pixelSize: safeArea.height * .05; bold: true; letterSpacing: -0.3; }

            anchors {
                top: parent.top;
                topMargin: safeArea.height * .04;
                horizontalCenter: parent.horizontalCenter;
            }
        }

        Text {
            id: titleText;

            text: dialog.game ? theme.displayTitle(dialog.game.title) : '';
            color: theme.current.blurTextColor;
            width: parent.width - safeArea.height * .08;
            horizontalAlignment: Text.AlignHCenter;
            elide: Text.ElideRight;
            maximumLineCount: 2;
            wrapMode: Text.WordWrap;
            font { pixelSize: safeArea.height * .042; bold: true; letterSpacing: -0.3; }

            anchors {
                top: heading.bottom;
                topMargin: safeArea.height * .015;
                horizontalCenter: parent.horizontalCenter;
            }
        }

        Row {
            id: buttons;

            spacing: safeArea.height * .03;

            anchors {
                top: titleText.bottom;
                topMargin: safeArea.height * .04;
                horizontalCenter: parent.horizontalCenter;
            }

            Repeater {
                model: ['Launch', 'Cancel'];

                Rectangle {
                    readonly property bool current: dialog.selected === index;

                    width: (box.width - safeArea.height * .11) / 2;
                    height: safeArea.height * .09;
                    radius: 8;
                    color: current ? theme.current.highlightColor : 'transparent';
                    border { width: 1; color: current ? theme.current.accentColor : theme.current.dividerColor; }

                    Text {
                        anchors.centerIn: parent;
                        text: modelData;
                        color: current ? theme.selectedText : theme.current.blurTextColor;
                        font { pixelSize: safeArea.height * .042; bold: true; letterSpacing: -0.3; }
                    }

                    MouseArea {
                        anchors.fill: parent;
                        cursorShape: Qt.PointingHandCursor;
                        hoverEnabled: true;
                        onPositionChanged: dialog.selected = index;
                        onClicked: { dialog.selected = index; dialog.choose(index); }
                    }
                }
            }
        }
    }
}
