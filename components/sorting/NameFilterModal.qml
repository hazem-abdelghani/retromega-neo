import QtQuick 2.15
import QtGraphicalEffects 1.12

import '../footer' as Footer

Item {
    property var blurSource;
    property alias textInput: nameFilterTextInput;

    function focusKeyboard() {
        keyboard.focusKeyboard();
    }

    // background to lighten or darken the blur effect, since it's translucent
    Rectangle {
        color: theme.current.bgColor;
        anchors.fill: parent;

        MouseArea {
            anchors.fill: parent;
            onClicked: {
                onCancelPressed();
            }
        }
    }

    FastBlur {
        // (Reduce Transparency: a solid panel, no see-through blur)
        visible: !theme.solidPanels;
        width: safeArea.width;
        height: safeArea.height;
        radius: 80;
        opacity: .4;
        source: blurSource;
        cached: true;
    }

    Rectangle {
        radius: 10;
        height: parent.height * .78;
        width: parent.width * .7;
        color: theme.current.bgColor;
        border.color: theme.current.dividerColor;

        anchors {
            top: parent.top;
            topMargin: safeArea.height * .06;
            horizontalCenter: parent.horizontalCenter;
        }

        Text {
            id: modalTitle;

            text: 'Search';
            height: safeArea.height * .115;
            verticalAlignment: Text.AlignVCenter;
            color: theme.current.defaultHeaderNameColor

            font {
                pixelSize: parent.height * .11;
                letterSpacing: -0.3;
                bold: true;
            }

            anchors {
                top: parent.top;
                left: parent.left;
                leftMargin: 27;
            }
        }

        Rectangle {
            id: modalDividerTop;

            height: 1;
            color: theme.current.dividerColor;

            anchors {
                top: modalTitle.bottom;
                left: parent.left;
                leftMargin: 23;
                right: parent.right;
                rightMargin: 23;
            }
        }

        Rectangle {
            id: textBox;

            border.color: theme.current.textInputBorderColor;
            color: theme.current.textInputBackgroundColor;

            height: parent.height * .12;

            anchors {
                top: modalDividerTop.bottom;
                topMargin: 16;
                left: parent.left;
                leftMargin: 27;
                right: parent.right;
                rightMargin: 27;
            }

            Text {
                text: 'Type to search';
                verticalAlignment: Text.AlignVCenter;
                color: theme.current.textInputPlaceholderColor;
                visible: nameFilterTextInput.preeditText === '' && nameFilterTextInput.text === '';

                anchors {
                    fill: parent;
                    leftMargin: 10;
                }

                font {
                    pixelSize: parent.height * .6;
                    letterSpacing: -0.3;
                    bold: true;
                }
            }

            TextInput {
                id: nameFilterTextInput;

                text: nameFilter;
                readOnly: true;
                activeFocusOnPress: false;
                cursorVisible: false;
                verticalAlignment: Text.AlignVCenter;
                color: theme.current.defaultHeaderNameColor

                anchors {
                    fill: parent;
                    leftMargin: 10;
                }

                font {
                    pixelSize: parent.height * .6;
                    letterSpacing: -0.3;
                    bold: true;
                }
            }
        }

        VirtualKeyboard {
            id: keyboard;

            anchors {
                top: textBox.bottom;
                topMargin: 12;
                left: parent.left;
                leftMargin: 27;
                right: parent.right;
                rightMargin: 27;
                bottom: nameFilterModalFooter.top;
                bottomMargin: 12;
            }

            onCharacter: nameFilterTextInput.text = nameFilterTextInput.text + value
            onBackspace: nameFilterTextInput.text = nameFilterTextInput.text.slice(0, -1)
            onClear: nameFilterTextInput.clear()
            onSubmit: onAcceptPressed()
            onCancel: onCancelPressed()
        }

        Footer.Component {
            id: nameFilterModalFooter;

            total: 0;
            radius: 11;

            anchors {
                bottomMargin: 1;
                leftMargin: 1;
                rightMargin: 1;
            }

            // Only the order differs: Xbox (the default - see
            // settings/Handler.qml) leads with Accept, Nintendo-style pads
            // lead with Cancel. The printed letters come from
            // theme.buttonGuide either way, which already handles X and Y
            // being swapped between the two styles (see SwitchButtons.qml)
            buttons: theme.xboxMode ? [
                { title: 'Search', key: theme.buttonGuide.accept, square: false, sigValue: 'accept' },
                { title: 'Cancel', key: theme.buttonGuide.cancel, square: false, sigValue: 'cancel' },
                { title: 'Type', key: theme.buttonGuide.details, square: false, sigValue: 'type' },
                { title: 'Clear', key: theme.buttonGuide.filters, square: false, sigValue: 'clear' },
            ] : [
                { title: 'Cancel', key: theme.buttonGuide.cancel, square: false, sigValue: 'cancel' },
                { title: 'Search', key: theme.buttonGuide.accept, square: false, sigValue: 'accept' },
                { title: 'Type', key: theme.buttonGuide.details, square: false, sigValue: 'type' },
                { title: 'Clear', key: theme.buttonGuide.filters, square: false, sigValue: 'clear' },
            ];

            onFooterButtonClicked: {
                if (sigValue === 'accept') onAcceptPressed();
                if (sigValue === 'cancel') onCancelPressed();
                if (sigValue === 'type') keyboard.activateCurrent();
                if (sigValue === 'clear') onClearPressed();
            }
        }
    }
}
