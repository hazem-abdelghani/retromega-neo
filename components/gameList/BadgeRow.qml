import QtQuick 2.15

// The platform and region labels drawn over the top-right corner of a box
// art card (Grid and Gallery): System Badge and Region Badge. White text on a
// dark pill, so they read on any picture. Nothing is drawn when both are empty.
Row {
    id: badges;

    property string systemText: '';
    property string regionText: '';
    // the height of one pill
    property real pill: 18;

    visible: systemText !== '' || regionText !== '';
    spacing: Math.max(2, pill * .2);
    layoutDirection: Qt.RightToLeft;

    Repeater {
        // right to left: the platform sits in the corner, the region beside it
        model: [badges.systemText, badges.regionText].filter(function (text) { return text !== ''; });

        Rectangle {
            width: label.implicitWidth + badges.pill * .6;
            height: badges.pill;
            radius: height * .3;
            color: '#99000000';

            Text {
                id: label;

                text: modelData;
                color: '#ffffff';
                anchors.centerIn: parent;
                font { pixelSize: badges.pill * .58; weight: Font.Bold; letterSpacing: .3; }
            }
        }
    }
}
