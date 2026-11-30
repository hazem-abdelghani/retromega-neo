import QtQuick 2.15

// The selected row's marker, for the Highlight Style setting: a filled bar
// (the default), an underline, or a stripe on the leading edge. Used as the
// "highlight" of the lists, so it is positioned and sized by the list view.
Rectangle {
    id: mark;

    // the bar's own colour, and the colour of the underline and stripe
    property color barColor: theme.current.highlightColor;
    property color markColor: theme.current.accentColor;
    // the accent stripe some lists always draw, even on a filled bar
    property bool stripeOnBar: false;
    property real barRadius: 0;
    // false hides the underline and stripe (a list that is not focused)
    property bool markVisible: true;

    color: theme.highlightStyle === 'bar' ? barColor : 'transparent';
    radius: barRadius;

    // underline
    Rectangle {
        visible: mark.markVisible && theme.highlightStyle === 'underline';
        height: 3;
        color: mark.markColor;
        anchors {
            left: parent.left;
            right: parent.right;
            bottom: parent.bottom;
        }
    }

    // stripe on the leading edge
    Rectangle {
        visible: mark.markVisible && (theme.highlightStyle === 'stripe' || (theme.highlightStyle === 'bar' && mark.stripeOnBar));
        width: 4;
        color: mark.markColor;
        anchors {
            left: parent.left;
            top: parent.top;
            bottom: parent.bottom;
        }
    }
}
