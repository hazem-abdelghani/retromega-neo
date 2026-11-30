import QtQuick 2.15

// The row of tabs across the top of the Settings screen: Look, Colors,
// Display, Controls, Media and Library. Tap or click one, or step through them
// with the shoulder buttons.
Item {
    id: tabBar;

    // which tab is showing, and the signal asking for another
    property int current: 0;
    signal picked(int index);

    Row {
        anchors {
            fill: parent;
            leftMargin: 20;
            rightMargin: 20;
        }

        Repeater {
            model: settings.tabs;

            Item {
                readonly property bool selected: index === tabBar.current;

                width: (tabBar.width - 40) / settings.tabs.length;
                height: tabBar.height;

                MouseArea {
                    anchors.fill: parent;
                    cursorShape: Qt.PointingHandCursor;
                    hoverEnabled: true;
                    onClicked: {
                        if (!parent.selected) sounds.nav();
                        tabBar.picked(index);
                    }
                }

                Text {
                    text: modelData.title;
                    anchors.centerIn: parent;
                    width: parent.width - 8;
                    horizontalAlignment: Text.AlignHCenter;
                    elide: Text.ElideRight;
                    fontSizeMode: Text.HorizontalFit;
                    minimumPixelSize: 8;
                    color: parent.selected ? theme.current.accentColor : theme.current.blurTextColor;
                    font { pixelSize: tabBar.height * .42; weight: theme.fontWeight; letterSpacing: -0.2; }
                }

                // the line under the tab being shown
                Rectangle {
                    visible: parent.selected;
                    height: 3;
                    color: theme.current.accentColor;
                    anchors {
                        left: parent.left;
                        right: parent.right;
                        bottom: parent.bottom;
                        leftMargin: parent.width * .12;
                        rightMargin: parent.width * .12;
                    }
                }
            }
        }
    }

    // thin line under the whole bar
    Rectangle {
        visible: theme.dividers;
        height: 1;
        color: theme.current.dividerColor;
        opacity: 0.7;
        anchors {
            left: parent.left;
            right: parent.right;
            bottom: parent.bottom;
            leftMargin: 20;
            rightMargin: 20;
        }
    }
}
