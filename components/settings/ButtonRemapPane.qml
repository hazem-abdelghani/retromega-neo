import QtQuick 2.15

// Slide-in panel for remapping the six non-protected buttons. Accept starts
// listening, then the next controller button pressed is assigned to the
// highlighted action. Accept/cancel and the d-pad/analog stick are not
// remappable; they stay where the pad puts them.
Item {
    id: remapRoot;

    property bool open: false;
    property string captureRole: '';

    readonly property bool capturing: captureRole !== '';
    readonly property var roles: theme.remapRoles;
    readonly property var roleLabels: ({
        details: 'Favorite / More',
        filters: 'Settings / Art',
        prevPage: 'Jump Back',
        nextPage: 'Jump Forward',
        pageUp: 'Details',
        pageDown: 'Search'
    });
    readonly property var actionOrder: [
        'pageUp', 'pageDown', 'prevPage', 'nextPage', 'details', 'filters'
    ];
    readonly property var psLabels: ({
        'ps:cross': 'Cross', 'ps:circle': 'Circle',
        'ps:square': 'Square', 'ps:triangle': 'Triangle'
    });

    property double itemHeight: {
        return remapListView.height * .12 * theme.fontScale;
    }
    readonly property double headerHeight: (height - 24) * .12 * theme.fontScale * .62;

    function buttonFor(role) {
        const label = theme.buttonGuide[role] ?? '';
        return psLabels[label] ?? label;
    }

    function load() {
        captureRole = '';
        remapListView.currentIndex = 0;
        remapListView.positionViewAtBeginning();
    }

    function moveCurrent(step) {
        const index = Math.max(0, Math.min(actionOrder.length - 1, remapListView.currentIndex + step));
        if (index === remapListView.currentIndex) return false;

        remapListView.currentIndex = index;
        return true;
    }

    function currentRole() {
        return actionOrder[remapListView.currentIndex] ?? '';
    }

    function startCaptureCurrent() {
        captureRole = currentRole();
        sounds.forward();
    }

    function cancelCapture() {
        if (!capturing) return;
        captureRole = '';
        sounds.back();
    }

    function sourceOf(event) {
        if (api.keys.isDetails(event)) return 'details';
        if (api.keys.isFilters(event)) return 'filters';
        if (api.keys.isPrevPage(event)) return 'prevPage';
        if (api.keys.isNextPage(event)) return 'nextPage';
        if (api.keys.isPageUp(event)) return 'pageUp';
        if (api.keys.isPageDown(event)) return 'pageDown';
        return '';
    }

    function handleCapture(event) {
        if (!capturing) return;

        if (api.keys.isCancel(event)) {
            cancelCapture();
            return;
        }

        const source = sourceOf(event);
        if (source === '') return;

        const role = captureRole;
        captureRole = '';
        theme.setButtonRole(source, role);
        sounds.nav();
    }

    Rectangle {
        color: theme.current.bgColor;
        anchors.fill: parent;
    }

    Rectangle {
        width: 1;
        color: theme.current.dividerColor;
        opacity: 0.7;

        anchors {
            top: parent.top;
            bottom: parent.bottom;
            left: parent.left;
        }
    }

    SettingsSectionHeader {
        title: 'Remap Buttons';
        height: remapRoot.headerHeight;

        anchors {
            top: parent.top;
            left: parent.left;
            leftMargin: 20;
            right: parent.right;
            rightMargin: 20;
        }
    }

    Text {
        id: note;

        text: remapRoot.capturing
            ? 'Press a controller button…'
            : 'A/B and navigation stay fixed.';
        color: theme.current.blurTextColor;
        opacity: 0.6;
        elide: Text.ElideRight;

        font {
            pixelSize: remapRoot.height * .032 * theme.fontScale;
            letterSpacing: -0.2;
            bold: true;
        }

        anchors {
            top: parent.top;
            topMargin: 12 + remapRoot.headerHeight;
            left: parent.left;
            leftMargin: 20;
            right: parent.right;
            rightMargin: 20;
        }
    }

    ListView {
        id: remapListView;

        model: remapRoot.actionOrder;
        delegate: remapDelegate;
        clip: true;
        highlightMoveDuration: 0;
        preferredHighlightBegin: itemHeight - 12;
        preferredHighlightEnd: height - (itemHeight + 12);
        highlightRangeMode: ListView.ApplyRange;

        anchors {
            left: parent.left;
            leftMargin: 20;
            top: note.bottom;
            topMargin: 8;
            bottom: parent.bottom;
            bottomMargin: 12;
            right: parent.right;
            rightMargin: 20;
        }

        highlight: Rectangle {
            color: theme.current.highlightColor;
            radius: 0;
            width: remapListView.width;

            Rectangle {
                width: 4;
                color: theme.current.accentColor;

                anchors {
                    left: parent.left;
                    top: parent.top;
                    bottom: parent.bottom;
                }
            }
        }
    }

    Component {
        id: remapDelegate;

        Item {
            width: remapListView.width;
            height: Math.max(1, remapRoot.itemHeight);

            readonly property bool isCurrent: remapListView.currentIndex === index;
            readonly property bool isCapturing: remapRoot.capturing && remapRoot.captureRole === modelData;

            Text {
                text: remapRoot.roleLabels[modelData] ?? modelData;
                verticalAlignment: Text.AlignVCenter;
                color: isCurrent ? theme.current.focusTextColor : theme.current.blurTextColor;
                height: parent.height;

                font {
                    pixelSize: parent.height * .4;
                    letterSpacing: -0.3;
                    bold: true;
                }

                anchors {
                    left: parent.left;
                    leftMargin: 20;
                    right: valueText.left;
                    rightMargin: 12;
                }
            }

            Text {
                id: valueText;

                text: isCapturing ? 'Press…' : remapRoot.buttonFor(modelData);
                verticalAlignment: Text.AlignVCenter;
                horizontalAlignment: Text.AlignRight;
                color: isCapturing ? theme.current.accentColor : theme.current.blurTextColor;
                height: parent.height;

                font {
                    pixelSize: parent.height * .34;
                    letterSpacing: -0.3;
                    bold: true;
                }

                anchors {
                    right: parent.right;
                    rightMargin: 20;
                }
            }
        }
    }
}
