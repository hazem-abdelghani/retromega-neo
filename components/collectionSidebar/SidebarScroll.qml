import QtQuick 2.15

import '../themes' as Themes

Item {
    property alias sidebarListView: sidebarListView;
    property bool sidebarFocused: true;
    // rows are a bit tighter now that the console name matches the game
    // title's font size instead of being 2x as large
    property double itemHeight: {
        return sidebarListView.height * .12 * theme.fontScale;
    }

    Component.onCompleted: {
        // see CollectionScroll.qml - -1 means there's no collection to show
        if (currentCollectionIndex >= 0) {
            sidebarListView.positionViewAtIndex(currentCollectionIndex, ListView.Center);
        }
    }

    ListView {
        id: sidebarListView;

        model: allCollections;
        delegate: lvSidebarDelegate;
        currentIndex: currentCollectionIndex;
        clip: true;
        highlightMoveDuration: 150 * theme.motionScale;
        highlightRangeMode: ListView.ApplyRange;
        preferredHighlightBegin: itemHeight;
        preferredHighlightEnd: height - itemHeight;

        anchors {
            top: parent.top;
            topMargin: 12;
            bottom: parent.bottom;
            bottomMargin: 12;
            left: parent.left;
            right: parent.right;
        }

        // No onCurrentIndexChanged re-centering here. ApplyRange plus the
        // preferredHighlightBegin/End above already keep the selected console
        // a row clear of either edge and scroll only when it needs to, which
        // is how the game list beside it behaves. Calling
        // positionViewAtIndex(Center) on every change overrode that outright -
        // the range settings never got to do anything, and every single step
        // yanked the whole list so the selection stayed pinned to the middle.

        highlight: Themes.RowHighlight {
            stripeOnBar: true;
            markVisible: sidebarFocused;
            width: sidebarListView.width;
            opacity: sidebarFocused ? 1 : 0.5;
        }
    }

    Component {
        id: lvSidebarDelegate;

        SidebarItem {
            width: sidebarListView.width;
            // see GameScroll.qml: never a zero or negative height
            height: Math.max(1, itemHeight);
        }
    }
}
