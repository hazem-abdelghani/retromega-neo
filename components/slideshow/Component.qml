import QtQuick 2.15

// Screensaver Style: Slideshow. Box art of random games, one at a time on a
// black screen, crossfading slowly. Any key, touch, click or a real mouse
// movement leaves it. Started by theme.qml's idle timer (Idle Screensaver).
Item {
    id: slideshow;

    anchors.fill: parent;

    // how long each picture stays
    readonly property int holdMs: theme.slideMs;
    // which of the two layers is showing
    property bool aOnTop: true;
    property string shownTitle: '';
    property string pendingTitle: '';
    property var pendingImage: null;

    function leave() {
        // back to the screen the slideshow started from
        currentView = slideshowReturnView;
    }

    // the number of games to pick from, and the game at a position, for
    // Slides From: all games, only favorites, or the collection the slideshow
    // started from
    function sourceCount() {
        if (theme.slideSource === 'favorites') return allFavorites.count;
        if (theme.slideSource === 'collection' && currentCollection) return currentCollection.games.count;

        return api.allGames.count;
    }

    function sourceGame(position) {
        if (theme.slideSource === 'favorites') {
            return api.allGames.get(allFavorites.mapToSource(position));
        }

        if (theme.slideSource === 'collection' && currentCollection) {
            // the Favorites and Last Played collections hold proxy models
            if (currentShortName === 'favorites') return api.allGames.get(allFavorites.mapToSource(position));
            if (currentShortName === 'recents') return api.allGames.get(filterLastPlayed.mapToSource(position));

            return currentCollection.games.get(position);
        }

        return api.allGames.get(position);
    }

    // a random game that has a picture, or null when none was found
    function pickGame() {
        const count = sourceCount();
        if (count === 0) return null;

        for (let tries = 0; tries < 60; tries++) {
            const game = sourceGame(Math.floor(Math.random() * count));
            const assets = game ? game.assets : null;
            if (!assets) continue;

            const path = assets.boxFront || assets.poster || assets.screenshot || assets.titlescreen;
            if (path) return { path: path, title: game.title };
        }

        return null;
    }

    // loads the next picture into the layer that is hidden; it is shown once
    // it has loaded
    function advance() {
        const pick = pickGame();
        if (!pick) return;

        const target = aOnTop ? imageB : imageA;
        pendingImage = target;
        pendingTitle = pick.title;
        target.source = pick.path;
    }

    function imageReady(image) {
        if (pendingImage !== image) return;

        pendingImage = null;
        shownTitle = pendingTitle;
        aOnTop = image === imageA;
        image.zoom = 1;
        zoomAnimation.target = image;
        if (theme.motionScale > 0) zoomAnimation.restart();
    }

    onVisibleChanged: {
        if (visible) {
            aOnTop = true;
            imageA.source = '';
            imageB.source = '';
            shownTitle = '';
            advance();
            slideTimer.restart();
        } else {
            slideTimer.stop();
            zoomAnimation.stop();
        }
    }

    Keys.onPressed: {
        event.accepted = true;
        if (!event.isAutoRepeat) leave();
    }

    Timer {
        id: slideTimer;

        interval: slideshow.holdMs;
        repeat: true;
        onTriggered: slideshow.advance();
    }

    Rectangle {
        anchors.fill: parent;
        color: '#000000';
    }

    Slide {
        id: imageA;

        boxWidth: slideshow.width * .8;
        boxHeight: slideshow.height * .8;
        opacity: slideshow.aOnTop ? 1 : 0;
        Behavior on opacity { NumberAnimation { duration: 1500 * theme.motionScale; } }
        onStatusChanged: if (status === Image.Ready) slideshow.imageReady(imageA);
    }

    Slide {
        id: imageB;

        boxWidth: slideshow.width * .8;
        boxHeight: slideshow.height * .8;
        opacity: slideshow.aOnTop ? 0 : 1;
        Behavior on opacity { NumberAnimation { duration: 1500 * theme.motionScale; } }
        onStatusChanged: if (status === Image.Ready) slideshow.imageReady(imageB);
    }

    // a very slow drift towards the picture while it is on screen
    NumberAnimation {
        id: zoomAnimation;

        property: 'zoom';
        from: 1;
        to: 1.07;
        duration: slideshow.holdMs + 1500;
        // (none with Reduce Motion)
        running: false;
    }

    Text {
        text: slideshow.shownTitle ? theme.displayTitle(slideshow.shownTitle) : '';
        color: '#ffffff';
        opacity: 0.55;
        elide: Text.ElideRight;
        width: parent.width * .8;
        horizontalAlignment: Text.AlignHCenter;
        font { pixelSize: slideshow.height * .035; bold: true; letterSpacing: -0.3; }

        anchors {
            bottom: parent.bottom;
            bottomMargin: slideshow.height * .035;
            horizontalCenter: parent.horizontalCenter;
        }
    }

    // a touch or click leaves; the mouse has to really move (a few pixels of
    // jitter does not)
    MouseArea {
        anchors.fill: parent;
        hoverEnabled: true;
        property real startX: -1;
        property real startY: -1;

        onPressed: slideshow.leave();
        onPositionChanged: {
            if (startX < 0) {
                startX = mouse.x;
                startY = mouse.y;
                return;
            }

            if (Math.abs(mouse.x - startX) + Math.abs(mouse.y - startY) > 40) slideshow.leave();
        }
        onVisibleChanged: { startX = -1; startY = -1; }
    }
}
