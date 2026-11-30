import QtQuick 2.15

Item {
    id: clockRoot;

    property string shade: 'light';
    property string shadeColor: {
        return shade === 'light'
            ? theme.current.clockColorLight
            : theme.current.clockColorDark;
    }

    // Clock setting: time and date, either one, or neither
    visible: theme.clockStyle !== 'off';
    width: visible ? clockColumn.width : 0;

    Connections {
        target: theme;
        function onClockSecondsChanged() { clockTimer.restart(); }
        function onDateFormatChanged() { clockTimer.restart(); }
    }

    // named rather than passed inline, so it can be handed back to
    // removeCallback() below - matches every other component here
    function twentyFourHourCallback() { clockTimer.restart(); }

    Component.onCompleted: {
        clockTimer.start();
        settings.addCallback('twentyFourHour', twentyFourHourCallback);
    }

    Component.onDestruction: {
        settings.removeCallback('twentyFourHour', twentyFourHourCallback);
    }

    // Re-aligns itself to the next minute boundary after every tick rather
    // than free-running on a fixed 30s period. The old timer could show a
    // time up to 30 seconds stale (and drifted further with each restart);
    // this updates the moment the minute actually changes, while still
    // waking the device only once a minute instead of once a second.
    Timer {
        id: clockTimer;

        interval: 1000;
        repeat: true;
        triggeredOnStart: true;

        onTriggered: {
            const now = new Date();

            const seconds = theme.clockSeconds ? ':ss' : '';
            let format = 'hh:mm' + seconds;

            if (!settings.get('twentyFourHour')) {
                format = 'h:mm' + seconds + ' AP';
            }

            clockText.text = Qt.formatTime(now, format);
            // the order comes from Date Format, whatever twentyFourHour says
            // above, which only governs the time
            dateText.text = Qt.formatDate(now, ({ 'mdy': 'MM/dd/yyyy', 'ymd': 'yyyy-MM-dd' })[theme.dateFormat] ?? 'dd/MM/yyyy');

            // assigning interval restarts the timer, which is what re-aligns
            // it; the small offset keeps us just past the boundary rather
            // than racing it
            if (theme.clockSeconds) {
                // tick on the second instead of the minute
                interval = 1000 - now.getMilliseconds() + 20;
                return;
            }

            interval = ((59 - now.getSeconds()) * 1000) + (1000 - now.getMilliseconds()) + 200;
        }
    }

    // Column rather than the single centered Text this used to be, so the
    // date can sit under the time - both centered as a pair, which pushes
    // the time up slightly from where it used to sit alone.
    Column {
        id: clockColumn;

        spacing: clockRoot.height * .03;
        anchors.verticalCenter: clockRoot.verticalCenter;

        Text {
            id: clockText;

            visible: theme.clockStyle === 'both' || theme.clockStyle === 'time';

            text: '00:00';
            color: clockRoot.shadeColor;
            anchors.horizontalCenter: parent.horizontalCenter;

            font {
                pixelSize: clockRoot.height * .33;
                letterSpacing: -0.3;
                bold: true;
            }

            MouseArea {

                cursorShape: Qt.PointingHandCursor;
                anchors.fill: parent;
                // reaches past the time, which is a third of the header tall
                anchors.margins: -clockRoot.height * .2 * theme.tapReach;
                onClicked: {
                    settings.toggle('twentyFourHour');
                }
            }
        }

        Text {
            id: dateText;

            visible: theme.clockStyle === 'both' || theme.clockStyle === 'date';

            text: '00/00/0000';
            color: clockRoot.shadeColor;
            anchors.horizontalCenter: parent.horizontalCenter;

            font {
                // on its own, the date takes the time's place
                pixelSize: clockRoot.height * (theme.clockStyle === 'date' ? .26 : .16);
                letterSpacing: -0.2;
                bold: true;
            }
        }
    }
}
