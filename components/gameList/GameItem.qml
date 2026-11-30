import QtQuick 2.15
import QtQuick.Window 2.15
import QtGraphicalEffects 1.12

Item {
    id: gameItemRoot;

    // Region Badge: the short region label from the title's brackets, and the
    // room it takes at the right of the row
    readonly property string regionText: theme.regionBadge ? theme.regionOf(title) : '';
    readonly property real regionSpace: regionText !== '' ? regionBadgeItem.width + 8 : 0;

    // System Badge: the game's platform, on lists that mix platforms (All
    // Games, Last Played and Favorites)
    readonly property string systemText: typeof collections === 'undefined' ? '' : theme.systemLabelOf(collections);
    readonly property real systemSpace: systemText !== '' ? systemBadgeItem.width + 8 : 0;
    readonly property real badgeSpace: regionSpace + systemSpace;

    property bool showFavorite: {
        return favorite
            && theme.favoriteMarker !== 'off'
            && currentCollection
            && currentCollection.shortName !== 'favorites';
    }

    // tracked as a real QML property (rather than re-reading settings.get()
    // inline in the logo Image's "visible" binding) so toggling the setting
    // updates the game list immediately - see theme.qml's note on why a
    // direct binding to settings.get() never reacts to later changes
    property bool logoTitles: settings.get('logoTitles');

    // tracked the same way as logoTitles above, so the logo's shadow can
    // be toggled immediately alongside the box art / video shadow
    property bool logoDropShadow: settings.get('dropShadow');

    property bool showLogo: {
        // "assets" is a model role, so it re-reads whenever this delegate is
        // recycled or the list swaps models underneath it - and it can be
        // momentarily absent while that happens. GameGallery's equivalent
        // check already guarded the object before reaching into it; this one
        // and GameGrid's didn't.
        return logoTitles
            && assets
            && assets.logo !== undefined
            && assets.logo !== '';
    }

    function logoTitlesCallback(enabled) {
        logoTitles = enabled;
    }

    function logoDropShadowCallback(enabled) {
        logoDropShadow = enabled;
    }

    Component.onCompleted: {
        settings.addCallback('logoTitles', logoTitlesCallback);
        settings.addCallback('dropShadow', logoDropShadowCallback);
    }

    Component.onDestruction: {
        settings.removeCallback('logoTitles', logoTitlesCallback);
        settings.removeCallback('dropShadow', logoDropShadowCallback);
    }

    // Alternating Row Shading: every second row is a little darker (or
    // lighter on a dark theme)
    Rectangle {
        visible: theme.rowStripes && index % 2 === 1;
        anchors.fill: parent;
        color: theme.current.isDark ? '#ffffff' : '#000000';
        opacity: 0.035;
        radius: 4;
    }

    // thin line under each row (Divider Lines setting)
    Rectangle {
        visible: theme.dividers;
        color: theme.current.dividerColor;
        height: 1;
        opacity: 0.7;

        anchors {
            left: parent.left;
            right: parent.right;
            leftMargin: 12;
            rightMargin: 12;
            bottom: parent.bottom;
        }
    }

    MouseArea {

        cursorShape: Qt.PointingHandCursor;
        anchors.fill: parent;

        onClicked: {
            if (gamesListView.currentIndex === index) {
                onAcceptPressed();
            } else {
                const updated = updateGameIndex(index);
                if (updated) { sounds.nav(); }
            }
        }

        // a long press selects the game if it isn't already, then opens the
        // game menu (Launch / Favorite / Details)
        onPressAndHold: {
            if (gamesListView.currentIndex !== index) {
                const updated = updateGameIndex(index);
                if (updated) { sounds.nav(); }
            }

            openGameMenu();
        }
    }

    // Marquee title: behaves exactly like the plain elided Text this
    // replaces when the row is unselected or the title already fits, but
    // once a too-long title is focused it scrolls left to reveal the rest,
    // looping with a bullet separator - ported from Flat Ozone's
    // GameListView.qml gameMarqueeContainer.
    Item {
        id: gameTitleContainer;

        visible: !showLogo;
        clip: true;
        height: parent.height;

        property bool isSelected: active && gamesListView.currentIndex === index;
        // (no scrolling title with Reduce Motion, or when Long Titles is not
        // set to Scroll: it is cut with "..." or wrapped instead)
        readonly property bool wrapTitle: theme.longTitles === 'wrap';
        property bool needsScroll: theme.motionScale > 0 && theme.longTitles === 'scroll' && gameTitleText1.implicitWidth > gameTitleContainer.width;
        property real scrollOffset: 0;
        property real cycleWidth: gameTitleText1.implicitWidth + gameTitleSep.implicitWidth;

        anchors {
            left: parent.left;
            leftMargin: 12;
            right: parent.right;
            rightMargin: (showFavorite ? parent.height * .36 + 10 : 10) + badgeSpace;
        }

        Text {
            id: gameTitleText1;
            text: theme.displayTitle(title);
            verticalAlignment: Text.AlignVCenter;
            elide: gameTitleContainer.needsScroll && gameTitleContainer.isSelected ? Text.ElideNone : Text.ElideRight;
            width: {
                if (!gameTitleContainer.isSelected || gameTitleContainer.wrapTitle) return gameTitleContainer.width;
                if (gameTitleContainer.needsScroll) return implicitWidth;
                return theme.centerText ? Math.min(implicitWidth, gameTitleContainer.width) : gameTitleContainer.width;
            }
            height: parent.height;
            // Long Titles: Two Lines wraps a long title and shrinks it to fit
            wrapMode: gameTitleContainer.wrapTitle ? Text.WordWrap : Text.NoWrap;
            maximumLineCount: gameTitleContainer.wrapTitle ? 2 : 1;
            fontSizeMode: gameTitleContainer.wrapTitle ? Text.Fit : Text.FixedSize;
            minimumPixelSize: Math.max(1, gameItemRoot.height * .2);
            // List Text Alignment: a title that fits sits in the middle; one
            // that doesn't scrolls as usual when selected
            horizontalAlignment: theme.centerText ? Text.AlignHCenter : Text.AlignLeft;
            x: gameTitleContainer.needsScroll || !theme.centerText || !gameTitleContainer.isSelected
                ? -gameTitleContainer.scrollOffset
                : (gameTitleContainer.width - width) / 2;
            color: gameTitleContainer.isSelected
                ? theme.selectedText
                : theme.current.blurTextColor;

            font {
                pixelSize: gameItemRoot.height * .43;
                letterSpacing: -0.3;
                weight: theme.fontWeight;
            }
        }

        Text {
            id: gameTitleSep;
            text: "  •  ";
            verticalAlignment: Text.AlignVCenter;
            elide: Text.ElideNone;
            height: parent.height;
            x: gameTitleText1.implicitWidth - gameTitleContainer.scrollOffset;
            visible: gameTitleContainer.needsScroll;
            color: gameTitleContainer.isSelected
                ? theme.selectedText
                : theme.current.blurTextColor;

            font {
                pixelSize: gameItemRoot.height * .43;
                letterSpacing: -0.3;
                weight: theme.fontWeight;
            }
        }

        Text {
            id: gameTitleText2;
            text: theme.displayTitle(title);
            verticalAlignment: Text.AlignVCenter;
            elide: Text.ElideNone;
            height: parent.height;
            x: gameTitleText1.implicitWidth + gameTitleSep.implicitWidth - gameTitleContainer.scrollOffset;
            visible: gameTitleContainer.needsScroll;
            color: gameTitleContainer.isSelected
                ? theme.selectedText
                : theme.current.blurTextColor;

            font {
                pixelSize: gameItemRoot.height * .43;
                letterSpacing: -0.3;
                weight: theme.fontWeight;
            }
        }

        // Pauses 1s on the start of the title (scrollOffset reset instantly
        // via PropertyAction, not animated, so the loop restart is a plain
        // snap rather than a visible reverse-slide) before scrolling once
        // through, then repeats.
        SequentialAnimation {
            id: gameTitleMarqueeAnim;
            loops: theme.marqueeOnce ? 1 : Animation.Infinite;
            running: false;

            PropertyAction {
                target: gameTitleContainer;
                property: "scrollOffset";
                value: 0;
            }

            PauseAnimation { duration: 1000; }

            NumberAnimation {
                target: gameTitleContainer;
                property: "scrollOffset";
                from: 0;
                to: gameTitleContainer.cycleWidth;
                duration: gameTitleContainer.cycleWidth * theme.marqueeMs;
                easing.type: Easing.Linear;
            }
        }

        onIsSelectedChanged: {
            gameTitleContainer.scrollOffset = 0;
            gameTitleMarqueeAnim.stop();
            if (isSelected && needsScroll) {
                gameTitleMarqueeAnim.start();
            }
        }

        onNeedsScrollChanged: {
            if (isSelected && needsScroll) {
                gameTitleContainer.scrollOffset = 0;
                gameTitleMarqueeAnim.start();
            } else {
                gameTitleMarqueeAnim.stop();
                gameTitleContainer.scrollOffset = 0;
            }
        }
    }

    Image {
        id: gameLogo;

        visible: showLogo;
        source: showLogo ? assets.logo : '';
        fillMode: Image.PreserveAspectFit;
        horizontalAlignment: Image.AlignHCenter;
        verticalAlignment: Image.AlignVCenter;
        asynchronous: true;
        smooth: true;
        mipmap: true;
        height: parent.height * .78;
        // logos are drawn one row tall; decoding them at full size was the
        // expensive half of turning on "Replace Game Names with Logos"
        // x devicePixelRatio: decode at the final physical pixel size
        sourceSize.height: Math.round(height * Screen.devicePixelRatio);

        layer.enabled: logoDropShadow;
        layer.effect: DropShadow {
            color: theme.current.dropShadowColor;
            verticalOffset: 5;
            radius: 20;
            samples: 41;
            cached: true;
        }

        anchors {
            left: parent.left;
            leftMargin: 12;
            right: parent.right;
            rightMargin: (showFavorite ? parent.height * .36 + 10 : 10) + badgeSpace;
            verticalCenter: parent.verticalCenter;
        }
    }

    Text {
        visible: showFavorite;
        text: theme.favoriteMarker === 'star' ? glyphs.fullStar : glyphs.favorite;
        verticalAlignment: Text.AlignVCenter;
        color: (active && gamesListView.currentIndex === index)
            ? theme.selectedText
            : theme.current.blurTextColor;
        height: parent.height;

        font {
            family: glyphs.name;
            pixelSize: parent.height * .3;
        }

        anchors {
            verticalCenter: parent.verticalCenter;
            right: parent.right;
            rightMargin: 10;
        }
    }

    // the badge itself, left of the favorite mark
    Rectangle {
        id: regionBadgeItem;

        visible: regionText !== '';
        width: regionLabel.implicitWidth + parent.height * .24;
        height: parent.height * .4;
        radius: height * .3;
        color: 'transparent';
        border { width: 1; color: (active && gamesListView.currentIndex === index) ? theme.selectedText : theme.current.blurTextColor; }
        opacity: 0.8;

        anchors {
            verticalCenter: parent.verticalCenter;
            right: parent.right;
            rightMargin: (showFavorite ? parent.height * .36 + 10 : 10);
        }

        Text {
            id: regionLabel;

            text: regionText;
            anchors.centerIn: parent;
            color: (active && gamesListView.currentIndex === index) ? theme.selectedText : theme.current.blurTextColor;
            font { pixelSize: parent.height * .55; weight: Font.Bold; letterSpacing: .3; }
        }
    }

    // the platform badge, left of the region badge
    Rectangle {
        id: systemBadgeItem;

        visible: systemText !== '';
        width: systemLabel.implicitWidth + parent.height * .24;
        height: parent.height * .4;
        radius: height * .3;
        color: (active && gamesListView.currentIndex === index) ? theme.selectedText : theme.current.blurTextColor;
        opacity: 0.22;

        anchors {
            verticalCenter: parent.verticalCenter;
            right: parent.right;
            rightMargin: (showFavorite ? parent.height * .36 + 10 : 10) + regionSpace;
        }
    }

    Text {
        id: systemLabel;

        visible: systemText !== '';
        text: systemText;
        color: (active && gamesListView.currentIndex === index) ? theme.selectedText : theme.current.blurTextColor;
        font { pixelSize: systemBadgeItem.height * .55; weight: Font.Bold; letterSpacing: .3; }
        anchors.centerIn: systemBadgeItem;
    }
}
