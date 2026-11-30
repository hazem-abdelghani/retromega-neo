import QtQuick 2.15

Rectangle {
    id: footer;

    property var buttons: [];
    property int index;
    property int total;

    signal footerButtonClicked(string sigValue);

    // Tap Target Size resizes the footer, which scales the buttons in it
    // with it, and widens each button's hit area below
    height: safeArea.height * .115 * theme.fontScale * theme.tapScale;
    color: theme.current.bgColor;

    anchors {
        left: parent.left;
        right: parent.right;
        bottom: parent.bottom;
    }

    // divider (Divider Lines setting)
    Rectangle {
        height: 1;
        color: theme.current.dividerColor;
        visible: theme.dividers;

        anchors {
            top: parent.top;
            left: parent.left;
            leftMargin: 22;
            right: parent.right;
            rightMargin: 22;
        }
    }

    // button guide
    Row {
        id: buttonRow;

        spacing: parent.height * .27;

        // Button Legend Position: against the left edge, in the middle, or
        // against the right edge
        // The buttons shrink to fit when the footer is narrower than they are
        // (a narrow window, or Portrait Layout), instead of running off the edge
        readonly property real fit: Math.min(1, (footer.width - 48) / Math.max(1, width));
        scale: fit;
        transformOrigin: Item.Left;

        x: theme.legendAlign === 'right' ? footer.width - width * fit - 24
            : (theme.legendAlign === 'center' ? (footer.width - width * fit) / 2 : 24);

        anchors.verticalCenter: parent.verticalCenter;

        Repeater {
            model: buttons;

            // each individual button
            ButtonLegend {
                title: modelData.title;
                key: modelData.key;
                square: modelData.square;
                visible: modelData.visible ?? true;

                MouseArea {

                    cursorShape: Qt.PointingHandCursor;
                    anchors.fill: parent;
                    // reaches past the button, into the gap around it
                    anchors.margins: -footer.height * .12 * theme.tapReach;
                    onClicked: {
                        footerButtonClicked(modelData.sigValue);
                    }
                }
            }
        }
    }

    // the game count shrinks to fit the room left beside the buttons, and
    // only disappears when even a small version of it would not fit. It sits
    // on the right, unless the buttons are on the right: then it moves to
    // the left edge
    readonly property bool countOnLeft: theme.legendAlign === 'right';
    readonly property real countRoom: countOnLeft
        ? buttonRow.x - 26 - 12
        : footer.width - 26 - (buttonRow.x + buttonRow.width * buttonRow.fit) - 12;

    TextMetrics {
        id: smallCount;

        text: theme.countStyle === 'of' ? index + ' of ' + total : index + '/' + total;
        font { pixelSize: Math.max(1, footer.height * .2); bold: true; }
    }

    Text {
        id: countText;

        text: theme.countStyle === 'of' ? index + ' of ' + total : index + '/' + total;
        color: theme.current.footerCountColor;
        visible: total > 0 && theme.countStyle !== 'off' && footer.countRoom >= smallCount.advanceWidth;
        width: Math.max(1, footer.countRoom);
        horizontalAlignment: footer.countOnLeft ? Text.AlignLeft : Text.AlignRight;
        fontSizeMode: Text.HorizontalFit;
        minimumPixelSize: Math.max(1, footer.height * .2);
        x: footer.countOnLeft ? 26 : footer.width - 26 - width;

        anchors.verticalCenter: parent.verticalCenter;

        font {
            pixelSize: parent.height * .33;
            letterSpacing: -0.3;
            bold: true;
        }
    }
}
