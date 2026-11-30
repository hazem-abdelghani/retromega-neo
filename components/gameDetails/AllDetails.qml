import QtQuick 2.15

import '../media' as Media

Item {
    property alias video: gameDetailsVideo;

    // get rid of newlines for the short description
    // also some weird kerning on periods and commas for some reason
    property var introDescText: {
        if (!currentGame || !currentGame.description) return '';

        return currentGame.description
            .replace(/\n/g, ' ')
            .replace(/ {2,}/g, ' ')
            .replace(/\. {1,}/g, '.  ')
            .replace(/, {1,}/g, ',  ');
    }

    property var hasMoreButton: {
        if (!currentGame) return false;
        if (currentGame.description) return true;
        return false;
    }

    property string imgSrc: {
        if (!currentGame || !currentGame.assets) return '';
        // see ScreenshotPreview.qml - an absent asset can come back undefined
        return currentGame.assets.screenshot ?? '';
    }

    // named so it can be handed back to removeCallback() below
    function gameDetailsVideoCallback() { gameDetailsVideo.switchVideo(); }

    Component.onCompleted: {
        gameDetailsVideo.switchVideo();
        settings.addCallback('gameDetailsVideo', gameDetailsVideoCallback);
    }

    Component.onDestruction: {
        settings.removeCallback('gameDetailsVideo', gameDetailsVideoCallback);
    }

    // Portrait Layout stacks the details: the picture across the top, then
    // the facts, then the description; otherwise the facts are on the left
    GameMetadata {
        id: metadataBlock;

        width: theme.portrait ? parent.width - 50 : parent.width / 2 - 50;
        height: theme.portrait ? parent.height * .2 : undefined;
        pixelSize: parent.height * (theme.portrait ? .04 : .055);

        anchors {
            top: theme.portrait ? detailsDivider.bottom : parent.top;
            topMargin: theme.portrait ? 10 : 25;
            bottom: theme.portrait ? undefined : detailsDivider.top;
            bottomMargin: parent.height * .035;
            left: parent.left;
            leftMargin: 25;
        }
    }

    Media.GameImage {
        id: gameDetailsScreenshot;

        width: theme.portrait ? parent.width : parent.width / 2;
        height: parent.height * (theme.portrait ? .4 : .675);
        x: theme.portrait ? 0 : parent.width / 2;
        imageSource: imgSrc;
    }

    Media.GameVideo {
        id: gameDetailsVideo;

        width: theme.portrait ? parent.width : parent.width / 2;
        height: parent.height * (theme.portrait ? .4 : .675);
        x: theme.portrait ? 0 : parent.width / 2;
        settingKey: 'gameDetailsVideo';
        validView: 'gameDetails';

        onVideoToggled: {
            gameDetailsScreenshot.videoPlaying = videoPlaying;
        }
    }

    Text {
        text: gameData.ratingText;
        color: theme.current.detailsColor;
        opacity: 0.5;
        width: theme.portrait ? parent.width : parent.width / 2;
        height: parent.height * (theme.portrait ? .4 : .65);
        x: theme.portrait ? 0 : parent.width / 2;
        verticalAlignment: Text.AlignBottom;
        horizontalAlignment: Text.AlignHCenter;

        font {
            family: glyphs.name;
            pixelSize: parent.height * .04;
        }
    }

    Rectangle {
        id: detailsDivider;

        height: 1;
        color: theme.current.dividerColor;

        anchors {
            top: gameDetailsScreenshot.bottom;
            left: parent.left;
            leftMargin: 22;
            right: parent.right;
            rightMargin: 22;
        }
    }

    Text {
        id: introDesc;

        text: introDescText;
        wrapMode: Text.WordWrap;
        horizontalAlignment: Text.AlignJustify;
        verticalAlignment: Text.AlignVCenter;
        color: theme.current.detailsColor;
        lineHeight: 1.3;
        elide: Text.ElideRight;

        font {
            pixelSize: parent.height * .04 * theme.fontScale;
            letterSpacing: -0.1;
            bold: true;
        }

        anchors {
            top: theme.portrait ? metadataBlock.bottom : detailsDivider.bottom;
            topMargin: 10;
            bottom: parent.bottom;
            bottomMargin: 10;
            left: parent.left;
            leftMargin: 30;
            right: parent.right;
            rightMargin: 30;
        }

        MouseArea {
            anchors.fill: parent;

            onClicked: {
                detailsButtonClicked('more');
            }
        }
    }

    MoreButton {
        pixelSize: parent.height * .04 * theme.fontScale;
        visible: hasMoreButton;

        anchors {
            right: parent.right;
            rightMargin: 30;
            bottom: introDesc.bottom;
            bottomMargin: parent.height * .01;
        }
    }
}
