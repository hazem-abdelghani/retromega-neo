import QtQuick 2.15
import QtQuick.Window 2.15
import QtGraphicalEffects 1.12

Rectangle {
    property bool showDivider: true;
    property string shade: 'light';
    property bool showTitle: false;
    property bool showSettings: true;
    property string title: '';
    // the star beside the clock on the game list: tap to show only the
    // favorites of the collection, tap again to show every game
    property bool showFavoritesToggle: false;
    property bool favoritesActive: false;
    signal favoritesToggled();
    // a double tap or double click anywhere on the header (the game list
    // uses it to jump to the first game)
    signal doubleClicked();

    property bool showBattery: {
        return !isNaN(api.device.batteryPercent);
    }

    // tracked as a real QML property (rather than re-reading settings.get()
    // inline in the logo Image's "visible" binding) so toggling the setting
    // updates the header immediately - see theme.qml's note on why a direct
    // binding to settings.get() never reacts to later changes
    property bool collectionLogos: settings.get('collectionLogos');
    property bool logoDropShadow: settings.get('dropShadow');

    // only swap in a logo for the collection-name case (no explicit title
    // override, e.g. 'Settings'), and only when that collection has one
    property bool showLogo: {
        return title.length === 0
            && collectionLogos
            && collectionData.hasLogo(currentShortName);
    }

    function collectionLogosCallback(value) {
        collectionLogos = value;
    }

    function logoDropShadowCallback(value) {
        logoDropShadow = value;
    }

    Component.onCompleted: {
        settings.addCallback('collectionLogos', collectionLogosCallback);
        settings.addCallback('dropShadow', logoDropShadowCallback);
    }

    Component.onDestruction: {
        settings.removeCallback('collectionLogos', collectionLogosCallback);
        settings.removeCallback('dropShadow', logoDropShadowCallback);
    }

    property double titleWidth: {
        return safeArea.width - headerWidgets.width
            - (2 * headerWidgets.anchors.rightMargin)
            - headerTitle.anchors.leftMargin;
    }

    color: 'transparent';
    // Tap Target Size resizes the header, which scales the clock and icons
    // in it with it, and widens their hit areas
    height: safeArea.height * .115 * theme.fontScale * theme.tapScale;

    anchors {
        left: parent.left;
        right: parent.right;
        top: parent.top;
    }

    MouseArea {
        anchors.fill: parent;
        z: -1;
        acceptedButtons: Qt.LeftButton;
        onDoubleClicked: parent.doubleClicked();
    }

    // divider
    Rectangle {
        height: 1;
        color: theme.current.dividerColor;
        // (Divider Lines setting)
        visible: showDivider && theme.dividers;

        anchors {
            bottom: parent.bottom;
            left: parent.left;
            leftMargin: 22;
            right: parent.right;
            rightMargin: 22;
        }
    }

    Text {
        id: headerTitle;

        visible: showTitle && !showLogo;
        text: title.length > 0
            ? title
            : (currentCollection ? currentCollection.name : '');
        color: title.length > 0
            ? theme.current.defaultHeaderNameColor
            : collectionData.getColor(currentShortName);
        opacity: theme.current.bgOpacity;
        width: titleWidth;
        elide: Text.ElideRight;

        anchors {
            left: parent.left;
            leftMargin: parent.height * .30;
            verticalCenter: parent.verticalCenter;
        }

        font {
            pixelSize: parent.height * .33;
            letterSpacing: -0.3;
            bold: true;
        }
    }

    Image {
        id: headerLogo;

        visible: showTitle && showLogo;
        source: showLogo ? '../../assets/images/collections/' + collectionData.getCollectionImage(currentShortName) + '.png' : '';
        width: titleWidth;
        height: parent.height * .55;
        fillMode: Image.PreserveAspectFit;
        horizontalAlignment: Image.AlignLeft;
        verticalAlignment: Image.AlignVCenter;
        opacity: theme.current.bgOpacity;
        asynchronous: true;
        smooth: true;
        mipmap: true;
        // decoded at the height it's drawn at (x devicePixelRatio) rather than
        // the source's full size - see CollectionItem's collectionLogo.
        // Deliberately not bound to titleWidth, which moves as the title changes
        sourceSize.height: Math.round(parent.height * .55 * Screen.devicePixelRatio);

        // Collection Icons: see CollectionItem.qml
        layer.enabled: logoDropShadow || theme.monoIcons;
        layer.effect: theme.monoIcons ? monoEffect : shadowEffect;

        Component {
            id: shadowEffect;

            DropShadow {
                color: '#30000000';
                verticalOffset: 5;
                radius: 20;
                samples: 41;
                cached: true;
            }
        }

        Component {
            id: monoEffect;

            ColorOverlay { color: theme.current.readableTextColor; }
        }

        anchors {
            left: parent.left;
            leftMargin: parent.height * .30;
            verticalCenter: parent.verticalCenter;
        }
    }

    Row {
        id: headerWidgets;

        property string shade: parent.shade;
        spacing: parent.height * .30;
        height: parent.height;

        anchors {
            right: parent.right;
            rightMargin: parent.height * .30;
        }

        // the Search button used to live here; it now lives in each screen's
        // footer beside Attract (Collection Screen) or Details (Game List),
        // matching the physical L2/R2 pairing
        Clock {
            id: clock;

            shade: parent.shade;
            height: parent.height;
            opacity: 0.5;
        }

        Battery {
            id: battery;

            visible: showBattery && (theme.batteryStyle === 'icon' || theme.batteryStyle === 'both');
            // dimming now happens per-part inside Battery.qml: the outline and
            // terminal stay at half opacity to match the clock beside them,
            // while the fill renders its charging/low colors at full strength
            opacity: 1.0;
            shade: parent.shade;
            height: parent.height * .25;
            width: parent.height * .55;
            anchors.verticalCenter: parent.verticalCenter;
        }

        // Favorites toggle (game list only)
        Text {
            visible: showFavoritesToggle;
            text: favoritesActive ? glyphs.fullStar : glyphs.emptyStar;
            opacity: favoritesActive ? 1 : 0.5;
            color: favoritesActive
                ? theme.current.accentColor
                : (parent.shade === 'light' ? theme.current.settingsColorLight : theme.current.settingsColorDark);
            anchors.verticalCenter: parent.verticalCenter;

            font {
                family: glyphs.name;
                pixelSize: parent.height * .33;
            }

            MouseArea {
                cursorShape: Qt.PointingHandCursor;
                anchors.fill: parent;
                anchors.margins: -parent.parent.height * .2 * theme.tapReach;
                onClicked: favoritesToggled();
            }
        }

        // Battery setting: the charge as a number, with or without the icon
        Text {
            visible: showBattery && (theme.batteryStyle === 'both' || theme.batteryStyle === 'percent');
            text: isNaN(api.device.batteryPercent) ? '' : Math.round(api.device.batteryPercent * 100) + '%';
            opacity: 0.5;
            color: parent.shade === 'light'
                ? theme.current.batteryColorLight
                : theme.current.batteryColorDark;
            anchors.verticalCenter: parent.verticalCenter;

            font {
                pixelSize: parent.height * .2;
                bold: true;
                letterSpacing: -0.2;
            }
        }

        Text {
            id: settingsIcon;

            visible: showSettings
            text: glyphs.settings;
            opacity: 0.5;
            color: parent.shade === 'light'
                ? theme.current.settingsColorLight
                : theme.current.settingsColorDark;
            anchors.verticalCenter: parent.verticalCenter;

            font {
                family: glyphs.name;
                pixelSize: parent.height * .33;
            }

            MouseArea {

                cursorShape: Qt.PointingHandCursor;
                anchors.fill: parent;
                // reaches past the icon: it is only a third of the header tall
                anchors.margins: -parent.parent.height * .2 * theme.tapReach;
                onClicked: {
                    if (currentView === 'settings') {
                        // same exit path as the B button, so tapping the icon
                        // to close Settings also lands on the Collection Screen
                        settingsComponent.onCancelPressed();
                    } else {
                        // no previousView bookkeeping - Settings always exits
                        // to the Collection Screen and never reads it back
                        currentView = 'settings';
                        sounds.forward();
                    }
                }
            }
        }
    }
}
