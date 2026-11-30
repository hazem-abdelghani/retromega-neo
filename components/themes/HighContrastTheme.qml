import QtQuick 2.15

// High contrast for accessibility: pure black, pure white and yellow only.
// Unselected text is white, the selected row is yellow on a dark bar, and
// dividers and outlines are solid white.

Item {
    // collection list
    property string titleColor: '#ffffff';
    property double bgOpacity: 0.7;

    property bool isDark: true;
    property string readableTextColor: '#ffffff';

    // shared
    property string bgColor: '#000000';
    property string dividerColor: '#ffffff';
    property string focusTextColor: '#ffff00';
    property string blurTextColor: '#ffffff';
    property string dropShadowColor: '#a0000000';

    // details
    property string detailsColor: '#ffffff';

    // settings
    property string highlightColor: '#2b2b2b';
    property string defaultAccent: '#ffd400';
    property string accentColor: defaultAccent;

    // name filter modal
    property string textInputBackgroundColor: '#000000';
    property string textInputBorderColor: '#ffffff';
    property string textInputPlaceholderColor: '#c0c0c0';

    // header
    property string defaultHeaderNameColor: '#ffffff';
    property string batteryColorLight: '#ffffff';
    property string batteryColorDark: '#ffffff';
    property string clockColorLight: '#ffffff';
    property string clockColorDark: '#ffffff';
    property string settingsColorLight: '#ffffff';
    property string settingsColorDark: '#ffffff';
    property string sortColorLight: '#ffffff';
    property string sortColorDark: '#ffffff';
    property string sortButtonColorLight: '#000000';
    property string sortButtonColorDark: '#ffffff';

    // footer
    property string buttonColor: '#ffd400';
    property string buttonLetterColor: '#000000';
    property string buttonLabelColor: '#ffffff';
    property string footerCountColor: '#ffffff';
}
