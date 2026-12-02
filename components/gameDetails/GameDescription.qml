import QtQuick 2.15
import QtGraphicalEffects 1.12

Item {
    property var blurSource;
    // true while the panel is on screen; only then does pointer/wheel input
    // scroll instead of doing nothing
    property bool active: false;

    readonly property double maxContentY: Math.max(
        -flickable.topMargin,
        flickable.contentHeight - flickable.height + flickable.bottomMargin
    );

    function resetFlickable() {
        flickable.contentY = -flickable.topMargin;
        edgeDirection = 0;
    }

    function scrollBy(delta) {
        flickable.contentY = Math.max(
            -flickable.topMargin,
            Math.min(flickable.contentY + delta, maxContentY)
        );
    }

    function scrollUp() {
        scrollBy(-fullDesc.font.pixelSize);
    }

    function scrollDown() {
        scrollBy(fullDesc.font.pixelSize);
    }

    function scrollPage(direction) {
        scrollBy(direction * flickable.height * .9);
    }

    // right stick is a pointer on this box: pointer movement scrolls
    // proportionally, and holding it at the top or bottom edge keeps scrolling
    property int edgeDirection: 0;
    property double lastPointerY: -1;

    Timer {
        interval: 120;
        repeat: true;
        running: active && edgeDirection !== 0;
        onTriggered: scrollBy(edgeDirection * fullDesc.font.pixelSize * .4);
    }

    // solves some kerning issues with period and commas
    property var descText: {
        // description as well as currentGame: a game scraped without one
        // leaves it undefined, and .replace() below would throw on it. This
        // binding re-evaluates every time the selection moves, not only while
        // the full description is on screen, so it has to tolerate any game
        if (!currentGame || !currentGame.description) return '';

        return currentGame.description
            .replace(/\. {1,}/g, '.  ')
            .replace(/, {1,}/g, ',  ');
    }

    property var fullDescText: {
        if (filenames === '') return descText;
        return descText + "\n\n" + filenames;
    }

    // this screen is constructed before any game is selected, and
    // collectionList's onAcceptPressed() deliberately sets currentGame back
    // to null, so this has to tolerate both states the same way descText does
    property var filenames: {
        if (!currentGame) return '';
        if (!currentGame.files || currentGame.files.count === 0) return '';

        if (currentGame.files.count === 1) {
            return 'file: ' + currentGame.files.get(0).path;
        }

        const files = [];
        for (let i = 0; i < currentGame.files.count; i++) {
            files.push(currentGame.files.get(i).path);
        }

        return "files:\n  - " + files.join("\n  - ");
    }

    // background to lighten or darken the blur effect, since it's translucent
    Rectangle {
        color: theme.current.bgColor;
        anchors.fill: parent;
    }

    FastBlur {
        // (Reduce Transparency: a solid panel, no see-through blur)
        visible: !theme.solidPanels;
        width: safeArea.width;
        height: safeArea.height;
        radius: 80;
        opacity: .4;
        source: blurSource;
        cached: true;
    }

    Flickable {
        id: flickable;

        contentWidth: fullDesc.width;
        contentHeight: fullDesc.height;
        flickableDirection: Flickable.VerticalFlick;
        anchors.fill: parent;
        clip: true;
        bottomMargin: 40;
        leftMargin: 40;
        rightMargin: 40;
        topMargin: 40;

        Behavior on contentY {
            PropertyAnimation { easing.type: Easing.OutCubic; duration: 150 * theme.motionScale; }
        }

        Text {
            id: fullDesc;

            width: safeArea.width - flickable.leftMargin - flickable.rightMargin;
            text: fullDescText;
            wrapMode: Text.WordWrap;
            lineHeight: 1.2;
            color: theme.current.detailsColor;
            horizontalAlignment: Text.AlignJustify;

            font {
                pixelSize: safeArea.height * .045 * theme.fontScale;
                letterSpacing: -0.35;
                bold: true;
            }
        }
    }

    MouseArea {
        anchors.fill: parent;
        hoverEnabled: true;

        onEntered: lastPointerY = mouseY;

        onPositionChanged: {
            if (!active) {
                edgeDirection = 0;
                lastPointerY = mouseY;
                return;
            }

            if (lastPointerY >= 0) scrollBy((mouseY - lastPointerY) * .5);
            lastPointerY = mouseY;

            const margin = height * .12;
            edgeDirection = mouseY < margin ? -1 : (mouseY > height - margin ? 1 : 0);
        }

        onExited: {
            edgeDirection = 0;
            lastPointerY = -1;
        }

        onWheel: {
            if (!active) return;

            if (wheel.angleDelta.y > 0) scrollUp();
            else scrollDown();

            wheel.accepted = true;
            edgeDirection = 0;
        }

        onClicked: {
            detailsButtonClicked('less');
        }
    }
}
