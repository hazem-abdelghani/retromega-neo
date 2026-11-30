import QtQuick 2.15
import QtMultimedia 5.9

Item {
    property var videos: [];

    Playlist {
        id: bgPlaylist;

        playbackMode: Playlist.Loop;

        // To add your own, drop the .mp3
        // files into assets/music and give each one a line here,
        // alongside these:
        //     PlaylistItem { source: '../../assets/music/whatever.mp3'; }
        // Removing every line leaves the playlist empty, which is a
        // supported state - the Background Music setting then just has
        // nothing to play (see the itemCount guards further down).
        // (The theme ships without music files, so the list starts empty.
        // Two lines pointing at files that were not there made Windows retry
        // them hundreds of times a second until Pegasus crashed.)
    }

    // Volume Level scales the music: 0.3 is the usual level, 0.05 while a
    // video is playing
    function volumeCheck() {
        const scale = theme.volumeScale;

        if (settings.get('quietVideo') === true) {
            bgMusic.volume = Math.min(1, 0.3 * scale);
            return;
        }

        for (let i = 0; i < videos.length; i++) {
            if (videos[i].playbackState === MediaPlayer.PlayingState) {
                bgMusic.volume = Math.min(1, 0.05 * scale);
                return;
            }
        }

        bgMusic.volume = Math.min(1, 0.3 * scale);
    }

    Connections {
        target: theme;

        function onVolumeScaleChanged() { volumeCheck(); }
    }

    function registerVideo(video) {
        videos.push(video);
    }

    // volumeCheck() walks this list on every video start and stop, so a player
    // that's gone needs to come back out of it rather than being left behind
    function unregisterVideo(video) {
        const index = videos.indexOf(video);
        if (index !== -1) {
            videos.splice(index, 1);
        }
    }

    property bool isPlaying: {
        return bgMusic.playbackState === Audio.PlayingState;
    }

    Component.onCompleted: {
        volumeCheck();
        bgMusicTimer.start();

        settings.addCallback('bgMusic', function (enabled) {
            // an empty playlist is a valid state (see the note above the
            // PlaylistItems), so don't spin the player up over one
            if (enabled && bgPlaylist.itemCount > 0 && !giveUp) {
                bgPlaylist.shuffle();
                bgMusic.play();
            } else {
                bgMusic.stop();
            }
        });
    }

    Connections {
        target: Qt.application;
        function onStateChanged() {
            if (settings.get('bgMusic') === false) return;
            if (bgPlaylist.itemCount === 0 || giveUp) return;

            if (Qt.application.state === Qt.ApplicationActive) {
                if (!isPlaying) bgMusic.play();
            } else {
                if (isPlaying) bgMusic.pause();
            }
        }
    }

    // Music files that will not load (missing, or in a format this machine
    // cannot play) make the looping playlist skip from one to the next at
    // full speed. When every item has failed in a row, give up and stop
    // instead of spinning.
    property int failedInARow: 0;
    property bool giveUp: false;

    function mediaFailed() {
        failedInARow++;

        if (failedInARow >= Math.max(1, bgPlaylist.itemCount)) {
            giveUp = true;
            bgMusic.stop();
        }
    }

    Audio {
        id: bgMusic;

        volume: 0.3;
        playlist: bgPlaylist;

        onStatusChanged: {
            if (status === Audio.InvalidMedia) mediaFailed();
            else if (status === Audio.Loaded || status === Audio.Buffered) failedInARow = 0;
        }


        Behavior on volume {
            NumberAnimation { duration: 250; easing.type: Easing.InOutQuad; }
        }
    }

    Timer {
        id: bgMusicTimer;

        interval: 300;
        repeat: false;
        onTriggered: {
            if (bgPlaylist.itemCount > 0 && !giveUp && settings.get('bgMusic')) {
                bgPlaylist.shuffle();
                bgMusic.play();
            }
        }
    }
}
