import QtQuick 2.15

// Non-interactive row used to label a group of related settings
// (e.g. "Layout", "Sound") within the settings list: the title, then a line
// in the same colour running to the right edge.
Item {
    property string title: '';

    Text {
        id: label;

        text: title.toUpperCase();
        verticalAlignment: Text.AlignBottom;
        color: theme.current.accentColor;

        font {
            pixelSize: parent.height * .32;
            letterSpacing: 1.2;
            bold: true;
        }

        anchors {
            left: parent.left;
            leftMargin: 20;
            bottom: parent.bottom;
            bottomMargin: parent.height * .18;
        }
    }

    // the separator beside the title
    Rectangle {
        height: 1;
        color: theme.current.accentColor;

        anchors {
            left: label.right;
            leftMargin: 12;
            right: parent.right;
            rightMargin: 20;
            verticalCenter: label.verticalCenter;
        }
    }
}
