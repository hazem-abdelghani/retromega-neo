import QtQuick 2.15
import QtQuick.Window 2.15
import QtGraphicalEffects 1.12

import '../media' as Media
import '../swipe' as Swipe

// Grid layout for the Game List screen (Display Mode: Grid), showing box
// art in a multi-column grid instead of List mode's single-column list +
// large art preview. Concept and card styling (rounded art, focus border,
// bottom title overlay) adapted from Beacon Lite's GameGridView.qml, but
// rebuilt on this theme's own data model, colors and settings instead of
// Beacon's ThemeManager/FontManager/utils.js.

Item {
    id: gameGridRoot;

    property alias gridView: grid;
    property alias letter: skipLetter.letter;
    property bool active: true;

    // sets the flashed letter and (re)runs the flash, even when it's the same
    // letter as last time - see SkipLetter.qml
    function flashLetter(value) {
        skipLetter.letter = value;
        skipLetter.flash();
    }

    // see GameScroll.qml's note: only the Display Mode's own layout carries a
    // model, so the other two aren't building delegates behind it
    readonly property bool modeActive: theme.gridMode;

    // Grid is the one Display Mode with a viewport that can move
    // independently of the selection: the GridView below is `interactive`,
    // so a swipe scrolls the view without touching currentIndex, and the
    // selected card can end up completely off screen. Key/pad navigation
    // can't cause this - setting currentIndex scrolls the view along to keep
    // the current item in view - so this only ever goes false after a touch
    // scroll. Reported up to gameList/Component.qml, where the Screenshot
    // Preview panel uses it to get out of the way: that panel is about the
    // selected game specifically, so it has no business floating over the
    // grid while the card it belongs to isn't visible.
    //
    // Vertical only - the grid never scrolls sideways. Any overlap at all
    // counts as on screen, so the panel doesn't blink out while a card is
    // half-way past the edge.
    readonly property bool currentItemOnScreen: {
        const item = grid.currentItem;
        // a GridView keeps the current delegate alive even once it scrolls
        // out of the visible range, so a null here means there's no
        // selection at all (empty collection) rather than one that's merely
        // off screen - and either way there's nothing to preview
        if (!item) return false;

        const top = item.y - grid.contentY;
        return (top + item.height) > 0 && top < grid.height;
    }

    onModeActiveChanged: {
        if (!modeActive) return;

        grid.currentIndex = currentGameIndex;
        if (currentGameIndex >= 0) {
            grid.positionViewAtIndex(currentGameIndex, GridView.Contain);
        }
    }

    // tracked as a real QML property (rather than re-reading settings.get()
    // inline) so toggling the setting updates the grid immediately - see
    // theme.qml's note on why a direct binding to settings.get() never
    // reacts to later changes
    property string cardsSize: settings.get('cardsSize');
    function cardsSizeCallback(value) { cardsSize = value; }

    // maps the "Cards Size" setting to a column count - more columns means
    // smaller cards, fewer columns means bigger cards, since cell size is
    // always derived from the available width divided by this number
    readonly property var columnsBySize: { 'small': 7, 'medium': 5, 'large': 4 };
    // (two fewer columns in Portrait Layout, where the screen is narrow)
    readonly property int columns: Math.max(2, (columnsBySize[cardsSize] ?? 5) - (theme.portrait ? 2 : 0));

    // tracked as a real QML property (rather than re-reading settings.get()
    // inline in each cell's image source binding) so toggling the setting
    // updates the grid immediately - see theme.qml's note on why a direct
    // binding to settings.get() never reacts to later changes
    property bool preferBox: settings.get('preferBox');

    function preferBoxCallback(value) { preferBox = value; }

    // tracked the same way as preferBox/cardsSize above, so toggling either
    // setting updates the grid immediately - mirrors GameItem.qml's/
    // GameGallery.qml's own logoTitles/logoDropShadow handling
    property bool logoTitles: settings.get('logoTitles');
    property bool logoDropShadow: settings.get('dropShadow');

    // Rounding a card's corners means masking its art, and a mask costs an
    // offscreen texture plus a shader pass per card - so a screenful of cards
    // is a screenful of both. Turning this off drops the mask entirely and
    // draws the art square, which is the cheaper way to render the grid on a
    // slower device.
    // (Cover Art Style: Square draws no mask, Rounded and CRT do)
    readonly property bool roundedCards: theme.artStyle !== 'square';
    readonly property bool crt: theme.artStyle === 'crt';

    function logoTitlesCallback(value) { logoTitles = value; }
    function logoDropShadowCallback(value) { logoDropShadow = value; }

    Component.onCompleted: {
        settings.addCallback('preferBox', preferBoxCallback);
        settings.addCallback('cardsSize', cardsSizeCallback);
        settings.addCallback('logoTitles', logoTitlesCallback);
        settings.addCallback('dropShadow', logoDropShadowCallback);

        grid.currentIndex = currentGameIndex;
        // positionViewAtIndex(-1) warns and does nothing useful; -1 is the
        // "empty collection" index (see theme.qml's updateGameIndex)
        if (currentGameIndex >= 0) {
            grid.positionViewAtIndex(currentGameIndex, GridView.Contain);
        }
    }

    Component.onDestruction: {
        settings.removeCallback('preferBox', preferBoxCallback);
        settings.removeCallback('cardsSize', cardsSizeCallback);
        settings.removeCallback('logoTitles', logoTitlesCallback);
        settings.removeCallback('dropShadow', logoDropShadowCallback);
    }

    property var imageAssetTypes: [
        'boxFront', 'poster', 'screenshot', 'boxBack', 'logo', 'titlescreen',
        'marquee', 'steam', 'banner', 'tile', 'cartridge', 'boxSpine',
        'boxFull', 'bezel', 'panel', 'cabinetLeft', 'cabinetRight', 'background'
    ];

    // picks the best available art for a grid cell, respecting the
    // 'Prefer Box to Poster' setting before falling back to the first
    // available asset type - mirrors GameScroll's getDefaultImageType()
    function imageFor(assets) {
        if (assets === undefined) return '';

        const primary = preferBox ? 'boxFront' : 'poster';
        const secondary = preferBox ? 'poster' : 'boxFront';

        if (assets[primary]) return assets[primary];
        if (assets[secondary]) return assets[secondary];

        for (let i = 0; i < imageAssetTypes.length; i++) {
            if (assets[imageAssetTypes[i]]) return assets[imageAssetTypes[i]];
        }

        return '';
    }

    Text {
        visible: gameCount() === 0;
        text: nameFilter !== '' ? ('No Games With "' + nameFilter + '"') : 'No Games';
        anchors.centerIn: parent;
        color: theme.current.blurTextColor;
        opacity: 0.5;

        font {
            pixelSize: parent.height * .065;
            letterSpacing: -0.3;
            bold: true;
        }
    }

    GridView {
        id: grid;

        visible: gameCount() > 0;
        model: gameGridRoot.modeActive ? currentGameList : null;
        reuseItems: true;
        // swipe to scroll (tap-to-select still works via the delegate's
        // MouseArea below): a longer swipe scrolls further, like the grid in
        // a photo gallery app. Not affected by the Swipe Paging setting
        interactive: true;
        // never less than a pixel: while the screen is still being laid out
        // the grid is briefly a negative width, and cells with no size make
        // the grid build a delegate for every game before the layout settles
        // (see GameScroll.qml's note on the same thing)
        cellWidth: Math.max(1, Math.floor(width / gameGridRoot.columns));
        cellHeight: Math.max(1, Math.floor(cellWidth * 1.32));
        cacheBuffer: cellHeight * 2;

        anchors {
            fill: parent;
            leftMargin: 16;
            rightMargin: 16;
            topMargin: 16;
            bottomMargin: 16;
        }

        delegate: Item {
            id: cell;

            width: grid.cellWidth;
            height: grid.cellHeight;

            readonly property bool isCurrent: GridView.isCurrentItem && gameGridRoot.active;

            // The card is sized from its art's aspect ratio, and the Behaviors
            // below smooth that out - but a recycled delegate arrives still
            // wearing the previous game's dimensions, so those Behaviors turned
            // every reuse into a visible morph as the list scrolled. Suppressed
            // from the moment the delegate is handed new content until that
            // content's art has actually resolved, so the card just snaps to
            // its new shape.
            property bool animateSize: true;

            GridView.onReused: animateSize = false;
            readonly property bool showFavorite: {
                return favorite
                    && currentCollection
                    && currentCollection.shortName !== 'favorites';
            }
            // mirrors GameItem.qml's/GameGallery.qml's showLogo check
            readonly property bool showLogo: {
                return gameGridRoot.logoTitles
                    && assets
                    && assets.logo !== undefined
                    && assets.logo !== '';
            }

            Item {
                id: art;

                // the outer cell stays a fixed size (GridView needs uniform
                // tiles for row/column keyboard navigation), but the card
                // itself is sized to match the actual box art's aspect
                // ratio and centered in the slot - so horizontal art (e.g.
                // some arcade/PC boxes) renders as a wide card instead of
                // being force-fit into a tall portrait frame
                readonly property real maxWidth: cell.width - 20;
                readonly property real maxHeight: cell.height - 20;
                // fallback ratio (matches this grid's old fixed 1:1.32
                // frame) used until the image finishes loading and reports
                // its real dimensions
                // implicit size rather than sourceSize: sourceSize now reports
                // the decode bound requested below, not the art's own
                // dimensions, while implicitWidth/implicitHeight still carry
                // the loaded image's real (aspect-preserving) size
                // (Fit sizes the card to its art; Fill and Stretch give every
                // card the same shape and make the art cover it)
                readonly property real aspect: (theme.imageFit === 'fit' && gridImage.status === Image.Ready && gridImage.implicitHeight > 0)
                    ? (gridImage.implicitWidth / gridImage.implicitHeight)
                    : (1 / 1.32);

                width: (maxWidth / maxHeight > aspect) ? (maxHeight * aspect) : maxWidth;
                height: (maxWidth / maxHeight > aspect) ? maxHeight : (maxWidth / aspect);
                anchors.centerIn: parent;

                Behavior on width { enabled: cell.animateSize; NumberAnimation { duration: 150 * theme.motionScale; } }
                Behavior on height { enabled: cell.animateSize; NumberAnimation { duration: 150 * theme.motionScale; } }

                Rectangle {
                    id: cardBg;
                    anchors.fill: parent;
                    radius: 10;
                    color: theme.current.highlightColor;
                    opacity: 0.35;
                }

                Text {
                    opacity: gridImage.status === Image.Ready ? 0 : 1;
                    anchors.centerIn: parent;
                    text: title ? title.charAt(0).toUpperCase() : '';
                    color: theme.current.blurTextColor;

                    Behavior on opacity { NumberAnimation { duration: 150 * theme.motionScale; } }

                    font {
                        pixelSize: parent.height * .22;
                        bold: true;
                    }
                }

                Image {
                    id: gridImage;
                    anchors.fill: parent;
                    source: gameGridRoot.imageFor(assets);
                    fillMode: theme.imageFit === 'fill' ? Image.PreserveAspectCrop
                        : (theme.imageFit === 'stretch' ? Image.Stretch : Image.PreserveAspectFit);
                    asynchronous: true;
                    smooth: true;
                    cache: true;
                    // drawn directly when the corners aren't rounded; the
                    // masked copy below stands in for it when they are.
                    // Ready-or-not is opacity rather than this visible line,
                    // so the letter above and the art here can crossfade
                    // instead of one instantly replacing the other.
                    visible: !gameGridRoot.roundedCards;
                    opacity: status === Image.Ready ? 1 : 0;
                    // decode to roughly the size it's drawn at rather than
                    // whatever the scraper produced. Bound to the grid's cell
                    // size, which only changes with Cards Size or the window,
                    // so this never re-triggers a load while scrolling
                    // x devicePixelRatio: the final physical pixel size, so
                    // art is only ever scaled down
                    // 20px smaller each way: the card is drawn inside that
                    // much margin (see art.maxWidth/maxHeight above)
                    sourceSize.width: Math.round((grid.cellWidth - 20) * Screen.devicePixelRatio);
                    sourceSize.height: Math.round((grid.cellHeight - 20) * Screen.devicePixelRatio);

                    // releases the size-animation suppression above once this
                    // delegate's new art has settled one way or the other
                    onStatusChanged: {
                        if (status !== Image.Loading) cell.animateSize = true;
                    }

                    Behavior on opacity { NumberAnimation { duration: 150 * theme.motionScale; } }
                }

                // Loader rather than just hiding these: a ShaderEffect claims
                // its source and mask items as texture providers whether or
                // not it's visible, so an invisible OpacityMask would still
                // be paying for the mask's offscreen texture. No separate
                // fade needed here either - this samples gridImage as its
                // source, so gridImage's own opacity Behavior above already
                // carries through into the masked result automatically.
                Loader {
                    anchors.fill: parent;
                    active: gameGridRoot.roundedCards;
                    visible: gridImage.status === Image.Ready;

                    sourceComponent: Component {
                        Item {
                            Rectangle {
                                id: gridMask;
                                anchors.fill: parent;
                                radius: gameGridRoot.crt ? 22 : 10;
                                visible: false;
                            }

                            OpacityMask {
                                anchors.fill: parent;
                                source: gridImage;
                                maskSource: gridMask;
                            }
                        }
                    }
                }

                Loader {
                    anchors.fill: parent;
                    active: gameGridRoot.crt;
                    visible: gridImage.status === Image.Ready;

                    sourceComponent: Media.CrtFrame { radius: 22; }
                }

                Rectangle {
                    anchors {
                        left: parent.left;
                        right: parent.right;
                        bottom: parent.bottom;
                    }
                    height: parent.height * .4;
                    radius: 10;
                    opacity: cell.isCurrent ? 1 : 0;

                    gradient: Gradient {
                        GradientStop { position: 0.0; color: '#00000000'; }
                        GradientStop { position: 1.0; color: '#cc000000'; }
                    }

                    Behavior on opacity { NumberAnimation { duration: 120 * theme.motionScale; } }
                }

                Rectangle {
                    anchors.fill: parent;
                    radius: 10;
                    color: 'transparent';
                    border {
                        width: 3;
                        color: collectionData.getColor(currentShortName);
                    }
                    opacity: cell.isCurrent ? 1 : 0;

                    Behavior on opacity { NumberAnimation { duration: 120 * theme.motionScale; } }
                }

                // Marquee title: only ever shown for the current card (same
                // as the 2-line wrap it replaces), so there's no separate
                // "selected" state to key off - it's static, single-line and
                // right-elided when the title fits, or scrolls left (after a
                // 1s pause) when it doesn't.
                Item {
                    id: gridTitleContainer;

                    visible: cell.isCurrent && !cell.showLogo;
                    clip: true;
                    height: gridTitleText1.implicitHeight;

                    // (no scrolling title with Reduce Motion: it is just elided)
                    property bool needsScroll: theme.motionScale > 0 && theme.longTitles === 'scroll' && gridTitleText1.implicitWidth > gridTitleContainer.width;
                    property real scrollOffset: 0;
                    property real cycleWidth: gridTitleText1.implicitWidth + gridTitleSep.implicitWidth;
                    // recycled delegates swap games under the same cell, so
                    // this restarts the animation on a new title even when
                    // needsScroll doesn't change (two long titles in a row)
                    property string trackedTitle: title;

                    anchors {
                        left: parent.left;
                        right: parent.right;
                        bottom: parent.bottom;
                        margins: 8;
                    }

                    Text {
                        id: gridTitleText1;
                        text: theme.displayTitle(title);
                        color: '#ffffff';
                        elide: gridTitleContainer.needsScroll ? Text.ElideNone : Text.ElideRight;
                        // Long Titles: Two Lines wraps instead of cutting
                        wrapMode: theme.longTitles === 'wrap' ? Text.WordWrap : Text.NoWrap;
                        maximumLineCount: theme.longTitles === 'wrap' ? 2 : 1;
                        horizontalAlignment: Text.AlignHCenter;
                        width: gridTitleContainer.needsScroll ? implicitWidth : gridTitleContainer.width;
                        x: -gridTitleContainer.scrollOffset;

                        font {
                            pixelSize: art.height * .075;
                            weight: theme.fontWeight;
                        }
                    }

                    Text {
                        id: gridTitleSep;
                        text: "  •  ";
                        color: '#ffffff';
                        visible: gridTitleContainer.needsScroll;
                        x: gridTitleText1.implicitWidth - gridTitleContainer.scrollOffset;

                        font {
                            pixelSize: art.height * .075;
                            weight: theme.fontWeight;
                        }
                    }

                    Text {
                        id: gridTitleText2;
                        text: theme.displayTitle(title);
                        color: '#ffffff';
                        visible: gridTitleContainer.needsScroll;
                        x: gridTitleText1.implicitWidth + gridTitleSep.implicitWidth - gridTitleContainer.scrollOffset;

                        font {
                            pixelSize: art.height * .075;
                            weight: theme.fontWeight;
                        }
                    }

                    SequentialAnimation {
                        id: gridTitleMarqueeAnim;
                        loops: theme.marqueeOnce ? 1 : Animation.Infinite;
                        running: false;

                        PropertyAction {
                            target: gridTitleContainer;
                            property: "scrollOffset";
                            value: 0;
                        }

                        PauseAnimation { duration: 1000; }

                        NumberAnimation {
                            target: gridTitleContainer;
                            property: "scrollOffset";
                            from: 0;
                            to: gridTitleContainer.cycleWidth;
                            duration: gridTitleContainer.cycleWidth * theme.marqueeMs;
                            easing.type: Easing.Linear;
                        }
                    }

                    onVisibleChanged: {
                        gridTitleContainer.scrollOffset = 0;
                        gridTitleMarqueeAnim.stop();
                        if (visible && needsScroll) {
                            gridTitleMarqueeAnim.start();
                        }
                    }

                    onNeedsScrollChanged: {
                        if (visible && needsScroll) {
                            gridTitleContainer.scrollOffset = 0;
                            gridTitleMarqueeAnim.start();
                        } else {
                            gridTitleMarqueeAnim.stop();
                            gridTitleContainer.scrollOffset = 0;
                        }
                    }

                    onTrackedTitleChanged: {
                        gridTitleMarqueeAnim.stop();
                        gridTitleContainer.scrollOffset = 0;
                        if (visible && needsScroll) {
                            gridTitleMarqueeAnim.start();
                        }
                    }
                }

                Image {
                    id: gridLogo;

                    visible: cell.isCurrent && cell.showLogo;
                    source: cell.showLogo ? assets.logo : '';
                    fillMode: Image.PreserveAspectFit;
                    horizontalAlignment: Image.AlignHCenter;
                    verticalAlignment: Image.AlignBottom;
                    asynchronous: true;
                    smooth: true;
                    mipmap: true;
                    height: parent.height * .3;
                    // logos were decoded at their full scraped size; bound to
                    // the cell (not this card's animating size) so it never
                    // reloads while scrolling
                    sourceSize.height: Math.round(grid.cellHeight * .3 * Screen.devicePixelRatio);

                    layer.enabled: gameGridRoot.logoDropShadow;
                    layer.effect: DropShadow {
                        color: theme.current.dropShadowColor;
                        verticalOffset: 5;
                        radius: 20;
                        samples: 41;
                        cached: true;
                    }

                    anchors {
                        left: parent.left;
                        right: parent.right;
                        bottom: parent.bottom;
                        margins: 8;
                    }
                }

                // System Badge and Region Badge, at the top-right of the cover
                // (to the left of the favorite mark when there is one)
                BadgeRow {
                    systemText: typeof collections === 'undefined' ? '' : theme.systemLabelOf(collections);
                    regionText: theme.regionBadge ? theme.regionOf(title) : '';
                    pill: Math.max(12, parent.height * .075);

                    anchors {
                        top: parent.top;
                        topMargin: 8;
                        right: parent.right;
                        rightMargin: 8 + ((cell.showFavorite && theme.favoriteMarker !== 'off') ? parent.height * .09 + 8 : 0);
                    }
                }

                Text {
                    // shown on every favorited card, the same way List mode
                    // marks every favorited row. It used to be gated on
                    // isCurrent, which made the grid the only view where you
                    // couldn't see your favorites at a glance.
                    visible: cell.showFavorite && theme.favoriteMarker !== 'off';
                    text: theme.favoriteMarker === 'star' ? glyphs.fullStar : glyphs.favorite;
                    color: '#ffffff';
                    style: Text.Outline;
                    styleColor: '#99000000';

                    anchors {
                        top: parent.top;
                        right: parent.right;
                        margins: 8;
                    }

                    font {
                        family: glyphs.name;
                        pixelSize: parent.height * .09;
                    }
                }

            }

            MouseArea {

                cursorShape: Qt.PointingHandCursor;
                anchors.fill: parent;

                onClicked: {
                    if (grid.currentIndex === index) {
                        onAcceptPressed();
                    } else {
                        const updated = updateGameIndex(index);
                        if (updated) { sounds.nav(); }
                    }
                }

                // a long press selects the game if it isn't already, then opens
                // the game menu (Launch / Favorite / Details)
                onPressAndHold: {
                    if (grid.currentIndex !== index) {
                        const updated = updateGameIndex(index);
                        if (updated) { sounds.nav(); }
                    }

                    openGameMenu();
                }
            }
        }
    }

    // Scroll Indicator
    Swipe.ScrollThumb {
        target: grid;

        anchors {
            right: grid.right;
            rightMargin: 2;
            top: grid.top;
            bottom: grid.bottom;
        }
    }

    SkipLetter {
        id: skipLetter;

        anchors.centerIn: grid;
    }
}
