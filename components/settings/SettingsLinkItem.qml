import QtQuick 2.15

// A settings row that opens another screen instead of changing a value -
// currently just the "Platforms" row under the Reorder heading, which slides
// out PlatformsPane.qml. Styled like SettingsItem but with a chevron in the
// value column instead of a toggle glyph or an option label.
Item {
    property string title: '';
    // the symbol on the right: a chevron for a row that opens a panel, a
    // circular arrow for a Reset row
    property string glyph: '\u203A';
    property real glyphSize: .5;
    // a Reset row waiting for its confirming press
    property bool warn: false;

    readonly property bool isCurrent: active && settingsListView.currentIndex === index;

    MouseArea {
        anchors.fill: parent;
        cursorShape: Qt.PointingHandCursor;
        // the selection follows the mouse - see SettingsItem.qml
        hoverEnabled: true;
        onPositionChanged: settingsListView.hoverSelect(index);

        onClicked: {
            let muteSound = false;

            if (settingsListView.currentIndex !== index) {
                settingsListView.currentIndex = index;
                sounds.nav();
                muteSound = true;
            }

            onAcceptPressed(muteSound);
        }
    }

    Text {
        text: title;
        verticalAlignment: Text.AlignVCenter;
        color: warn ? '#e5534b' : (isCurrent ? theme.selectedText : theme.current.blurTextColor);
        height: parent.height;

        font {
            pixelSize: parent.height * .43;
            letterSpacing: -0.3;
            weight: theme.fontWeight;
        }

        anchors {
            left: parent.left;
            leftMargin: 20;
            right: chevron.left;
            rightMargin: 20;
        }
    }

    Text {
        id: chevron;

        text: glyph;
        verticalAlignment: Text.AlignVCenter;
        horizontalAlignment: Text.AlignRight;
        color: warn ? '#e5534b' : theme.current.accentColor;
        height: parent.height;
        width: parent.height * .6;

        font {
            pixelSize: parent.height * glyphSize;
            bold: true;
        }

        anchors {
            right: parent.right;
            rightMargin: 20;
        }
    }
}
