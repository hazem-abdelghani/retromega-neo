import QtQuick 2.15
import QtQuick.Window 2.15

// One layer of the slideshow: a picture centred in the screen, which can be
// zoomed a little (see Component.qml)
Image {
    property real zoom: 1;
    property real boxWidth: 100;
    property real boxHeight: 100;

    anchors.centerIn: parent;
    width: boxWidth;
    height: boxHeight;
    fillMode: Image.PreserveAspectFit;
    asynchronous: true;
    smooth: true;
    mipmap: true;
    cache: false;
    sourceSize.height: Math.round(boxHeight * Screen.devicePixelRatio);
    scale: zoom;
}
