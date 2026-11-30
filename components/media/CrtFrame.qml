import QtQuick 2.15

// The "CRT" Cover Art Style: a dark plastic bezel around the art, the
// curved inner edge of a tube, and a soft glare across the glass. Drawn on
// top of a card, so it costs a few plain rectangles and no offscreen texture.
Item {
    id: frame;

    // matches the radius of the mask the art is clipped with
    property real radius: 22;
    readonly property real bezel: Math.max(3, Math.min(width, height) * .035);

    // bezel
    Rectangle {
        anchors.fill: parent;
        radius: frame.radius;
        color: 'transparent';
        border.width: frame.bezel;
        border.color: '#1c1c1c';
    }

    // the edge of the glass, a little darker where the tube curves away
    Rectangle {
        anchors.fill: parent;
        anchors.margins: frame.bezel;
        radius: Math.max(2, frame.radius - frame.bezel);
        color: 'transparent';
        border.width: frame.bezel * .8;
        border.color: '#40000000';
    }

    // glare
    Rectangle {
        anchors {
            left: parent.left;
            top: parent.top;
            right: parent.right;
            margins: frame.bezel * 1.6;
        }
        height: parent.height * .38;
        radius: frame.radius * .6;

        gradient: Gradient {
            GradientStop { position: 0.0; color: '#26ffffff'; }
            GradientStop { position: 1.0; color: '#00ffffff'; }
        }
    }
}
