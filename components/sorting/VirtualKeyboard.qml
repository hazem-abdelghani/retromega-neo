import QtQuick 2.15

// Controller-friendly character grid for the search screen. It owns focus and
// appends directly to the search TextInput; the system input method is hidden
// so it does not cover the grid.
FocusScope {
    id: root;

    signal character(string value);
    signal backspace();
    signal clear();
    signal submit();
    signal cancel();

    readonly property int columns: 10;
    readonly property var keys: [
        { label: '1', value: '1' }, { label: '2', value: '2' }, { label: '3', value: '3' }, { label: '4', value: '4' }, { label: '5', value: '5' }, { label: '6', value: '6' }, { label: '7', value: '7' }, { label: '8', value: '8' }, { label: '9', value: '9' }, { label: '0', value: '0' },
        { label: 'Q', value: 'q' }, { label: 'W', value: 'w' }, { label: 'E', value: 'e' }, { label: 'R', value: 'r' }, { label: 'T', value: 't' }, { label: 'Y', value: 'y' }, { label: 'U', value: 'u' }, { label: 'I', value: 'i' }, { label: 'O', value: 'o' }, { label: 'P', value: 'p' },
        { label: 'A', value: 'a' }, { label: 'S', value: 's' }, { label: 'D', value: 'd' }, { label: 'F', value: 'f' }, { label: 'G', value: 'g' }, { label: 'H', value: 'h' }, { label: 'J', value: 'j' }, { label: 'K', value: 'k' }, { label: 'L', value: 'l' }, { label: '-', value: '-' },
        { label: 'Z', value: 'z' }, { label: 'X', value: 'x' }, { label: 'C', value: 'c' }, { label: 'V', value: 'v' }, { label: 'B', value: 'b' }, { label: 'N', value: 'n' }, { label: 'M', value: 'm' }, { label: ',', value: ',' }, { label: '.', value: '.' }, { label: "'", value: "'" },
        { label: 'Space', value: ' ' }, { label: '⌫', action: 'backspace' }, { label: 'Clear', action: 'clear' }, { label: 'Search', action: 'submit' }
    ];

    function focusKeyboard() {
        forceActiveFocus();
        if (typeof Qt.inputmethod !== 'undefined') Qt.inputmethod.hide();
    }

    function move(dx, dy) {
        const index = keyGrid.currentIndex;
        const row = Math.floor(index / columns);
        const column = index % columns;
        const nextRow = row + dy;
        const nextColumn = column + dx;

        if (nextRow < 0 || nextRow > 4 || nextColumn < 0 || nextColumn >= columns) return;

        const next = nextRow * columns + nextColumn;
        if (next >= keys.length) return;

        keyGrid.currentIndex = next;
        sounds.nav();
    }

    function activate(index) {
        const key = keys[index];
        if (key === undefined) return;

        if (key.action === 'backspace') backspace();
        else if (key.action === 'clear') clear();
        else if (key.action === 'submit') submit();
        else character(key.value);
    }

    function activateCurrent() {
        activate(keyGrid.currentIndex);
    }

    Keys.onUpPressed: { event.accepted = true; move(0, -1); }
    Keys.onDownPressed: { event.accepted = true; move(0, 1); }
    Keys.onLeftPressed: { event.accepted = true; move(-1, 0); }
    Keys.onRightPressed: { event.accepted = true; move(1, 0); }

    Keys.onPressed: {
        if (event.isAutoRepeat) return;

        if (event.key === Qt.Key_Backspace) {
            event.accepted = true;
            backspace();
            return;
        }

        if (event.key === Qt.Key_Escape) {
            event.accepted = true;
            cancel();
            return;
        }

        // physical keyboard characters type directly; gamepad events have no text
        if (event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
            event.accepted = true;
            character(event.text);
            return;
        }

        if (api.keys.isAccept(event)) {
            event.accepted = true;
            submit();
            return;
        }

        if (theme.isDetails(event)) {
            event.accepted = true;
            activateCurrent();
            return;
        }

        if (theme.isFilters(event)) {
            event.accepted = true;
            clear();
            return;
        }
    }

    GridView {
        id: keyGrid;

        anchors.fill: parent;
        cellWidth: width / root.columns;
        cellHeight: height / 5;
        model: root.keys;
        currentIndex: 0;
        interactive: false;
        clip: true;
        boundsBehavior: Flickable.StopAtBounds;

        delegate: Item {
            width: keyGrid.cellWidth;
            height: keyGrid.cellHeight;

            Rectangle {
                anchors.fill: parent;
                anchors.margins: 3;
                radius: 5;
                color: keyGrid.currentIndex === index
                    ? theme.current.highlightColor
                    : theme.current.textInputBackgroundColor;
                border.width: 1;
                border.color: theme.current.textInputBorderColor;

                Text {
                    text: modelData.label;
                    color: keyGrid.currentIndex === index
                        ? theme.selectedText
                        : theme.current.defaultHeaderNameColor;
                    elide: Text.ElideRight;
                    horizontalAlignment: Text.AlignHCenter;
                    verticalAlignment: Text.AlignVCenter;
                    anchors.fill: parent;
                    anchors.margins: 2;

                    font {
                        pixelSize: parent.height * .34;
                        letterSpacing: -0.2;
                        bold: true;
                    }
                }

                MouseArea {
                    anchors.fill: parent;
                    cursorShape: Qt.PointingHandCursor;
                    onClicked: {
                        keyGrid.currentIndex = index;
                        root.activate(index);
                    }
                }
            }
        }
    }
}
