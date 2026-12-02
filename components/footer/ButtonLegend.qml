import QtQuick 2.15
import QtQuick.Window 2.15

Item {
    property string key: 'X';
    property string title: 'Title';
    property bool square: false;
    readonly property bool isSymbol: key.indexOf('ps:') === 0;
    // a trigger/bumper drawn on a remapped action keeps its own oblong shape,
    // even though the action's footer entry was built with square: false/true
    readonly property bool isWideKey: ['LB', 'RB', 'LT', 'RT', 'L', 'R', 'ZL', 'ZR', 'L1', 'R1', 'L2', 'R2'].indexOf(key) !== -1;
    // shape follows the physical key, not the footer entry's original button
    readonly property bool isSquareShape: isWideKey;
    property double fontSize: {
        return footer.height * .24;
    }
    property double squareWidth: {
        return footer.height * .54;
    }

    height: footer.height * .4;
    width: icon.width + outerText.width + 4;

    // button background
    Rectangle {
        id: icon;

        height: parent.height;
        width: isSquareShape ? squareWidth : parent.height;
        radius: isSquareShape ? .2 * squareWidth : parent.height;
        // the PlayStation symbols are drawn for a mid-gray button, as on the pad
        color: isSymbol ? '#636363' : theme.current.buttonColor;
        anchors.verticalCenter: parent.verticalCenter;

        // PlayStation face buttons ('ps:cross' and friends, see
        // themes/PlayStationButtons.qml) are drawn as their coloured shapes
        // rather than as text, which would depend on the system font
        Canvas {
            id: symbol;

            visible: isSymbol;
            // the shapes fill most of the button, as on a real pad
            width: parent.height;
            height: width;
            // drawn at the physical pixel size, so it stays crisp on
            // high-density screens
            canvasSize: Qt.size(Math.max(1, Math.round(width * Screen.devicePixelRatio)),
                                Math.max(1, Math.round(height * Screen.devicePixelRatio)));
            renderTarget: Canvas.Image;
            anchors.centerIn: parent;

            // Drawn on a 400 x 400 grid with the origin in the middle, in the
            // proportions of the real symbols: thick even strokes, sharp
            // corners and flat ends
            onPaint: {
                const ctx = getContext('2d');
                const w = canvasSize.width;
                const h = canvasSize.height;

                ctx.reset();
                ctx.clearRect(0, 0, w, h);
                ctx.scale(w / 400, h / 400);
                ctx.translate(200, 200);
                ctx.lineWidth = 37;
                ctx.lineJoin = 'miter';
                ctx.miterLimit = 10;
                ctx.lineCap = 'butt';

                if (symbolName === 'cross') {
                    ctx.strokeStyle = '#80d8ff';
                    ctx.beginPath();
                    ctx.moveTo(-112, -112);
                    ctx.lineTo(112, 112);
                    ctx.moveTo(112, -112);
                    ctx.lineTo(-112, 112);
                    ctx.stroke();
                } else if (symbolName === 'circle') {
                    ctx.strokeStyle = '#ff5757';
                    ctx.beginPath();
                    ctx.arc(0, 0, 125.5, 0, Math.PI * 2);
                    ctx.stroke();
                } else if (symbolName === 'square') {
                    ctx.strokeStyle = '#ff85ab';
                    ctx.beginPath();
                    ctx.rect(-99.5, -99.5, 199, 199);
                    ctx.stroke();
                } else if (symbolName === 'triangle') {
                    ctx.strokeStyle = '#6df2b0';
                    // the outline's corners pulled in about the middle, so the
                    // stroke (drawn centred on the path) ends up inside them
                    const k = .78;
                    const cy = 8.75;
                    ctx.beginPath();
                    ctx.moveTo(0, cy + k * (-153 - cy));
                    ctx.lineTo(k * 150, cy + k * (93 - cy));
                    ctx.lineTo(-k * 150, cy + k * (93 - cy));
                    ctx.closePath();
                    ctx.stroke();
                }
            }

            onCanvasSizeChanged: requestPaint()
            onSymbolNameChanged: requestPaint()
            property string symbolName: isSymbol ? key.substring(3) : '';
        }

        // button inner text
        Text {
            visible: !isSymbol;
            text: key;
            color: theme.current.buttonLetterColor;

            font {
                pixelSize: fontSize;
                letterSpacing: -0.3;
                bold: true;
            }

            anchors {
                verticalCenter: parent.verticalCenter;
                horizontalCenter: parent.horizontalCenter;
            }
        }
    }

    // button outer text
    Text {
        id: outerText;

        text: title;
        color: theme.current.buttonLabelColor;

        font {
            pixelSize: fontSize;
            letterSpacing: -0.3;
            bold: true;
        }

        anchors {
            verticalCenter: parent.verticalCenter;
            left: icon.right;
            leftMargin: footer.height * .07;
        }
    }
}
