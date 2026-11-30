import QtQuick 2.15

// Scroll Indicator: a thin bar on the edge of a list that shows where in the
// list you are. It appears while the list is moving and fades a moment after.
// It only draws: it takes no clicks and no touches, so it can never get in the
// way of scrolling.
Item {
    id: thumbRoot;

    // the ListView or GridView it follows
    property Flickable target: null;

    readonly property bool needed: target !== null && target.visibleArea.heightRatio < 1;
    property bool shown: false;

    width: 4;
    visible: theme.scrollIndicator && needed && opacity > 0;
    opacity: shown ? 1 : 0;
    enabled: false;

    Behavior on opacity { NumberAnimation { duration: 250 * theme.motionScale; } }

    function flash() {
        if (!theme.scrollIndicator) return;

        shown = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer;

        interval: 900;
        onTriggered: thumbRoot.shown = false;
    }

    Connections {
        target: thumbRoot.target;

        function onContentYChanged() { thumbRoot.flash(); }
    }

    Rectangle {
        width: parent.width;
        radius: width / 2;
        color: theme.current.readableTextColor;
        opacity: .55;
        height: Math.max(24, (thumbRoot.target ? thumbRoot.target.visibleArea.heightRatio : 1) * thumbRoot.height);
        y: thumbRoot.target
            ? Math.max(0, Math.min(thumbRoot.height - height, thumbRoot.target.visibleArea.yPosition * thumbRoot.height))
            : 0;
    }
}
