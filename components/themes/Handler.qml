import QtQuick 2.15

Item {
    property Item current: lightTheme;
    // the selected Controller Layout value, kept so the remapper can print
    // each physical button's own label even after a role has moved
    property string controllerLayout: 'switch';
    // true for both the Xbox and PlayStation layouts: they share the same
    // physical button positions and key events (see PlayStationButtons.qml),
    // so everything that depends on which button is where keys off this
    property bool xboxMode: false;
    // the Accent Color setting: 'default' keeps each theme's own accent
    property string accent: 'default';
    // Overscan Margin: the fraction of the screen's width and height left
    // empty on each side (0 = off). Applied by theme.qml's safe area
    property double overscan: 0;
    // tap target size: scales the header and footer, and how far past their
    // edges a tap still counts (tapReach, 0 = exactly the drawn button)
    property real tapScale: 1;
    property real tapReach: 0;
    // footer, header and background options (see the setters below)
    property string countStyle: 'slash';
    property string clockStyle: 'both';
    property bool clockSeconds: false;
    // 0 = off, otherwise how strongly the blurred artwork shows
    property real backgroundBlur: 0;
    // Row Density, List Text Alignment, Favorite Marker, Battery, Date Format,
    // Cover Art Style, Collection Icons, Reduce Motion
    property real rowScale: 1;
    property bool centerText: false;
    property string favoriteMarker: 'star';
    property string batteryStyle: 'icon';
    property string dateFormat: 'dmy';
    property string artStyle: 'rounded';
    property bool monoIcons: false;
    // multiplies every animation's duration: 0 with Reduce Motion
    property real motionScale: 1;
    // Burn-in Protection: the whole screen drifts by a few pixels
    property bool burnIn: false;
    property real burnShiftX: 0;
    property real burnShiftY: 0;
    property bool haptics: false;
    // Highlight Style ('bar', 'underline' or 'stripe'), Divider Lines,
    // Artwork Fit, Wrap Around Lists and the Shoulder Button Jump (0 = by
    // letter, otherwise that many games)
    property string highlightStyle: 'bar';
    property bool dividers: true;
    property string imageFit: 'fit';
    property bool wrapLists: false;
    property int jumpAmount: 0;
    // Scrolling Titles: milliseconds per pixel of a scrolling title, and
    // whether it scrolls once instead of for ever
    property int marqueeMs: 22;
    property bool marqueeOnce: false;
    // Long Titles: 'scroll', 'ellipsis' (cut with ...) or 'wrap' (two lines)
    property string longTitles: 'scroll';
    property bool confirmLaunch: false;
    // Clean Titles, Region Badge, Text Weight, Letter Headings, Type to Jump,
    // Page Transitions, and the slideshow's Slide Time and Slides From
    property bool cleanTitles: true;
    property bool regionBadge: false;
    // Font.Bold, Font.DemiBold or Font.Normal
    property int fontWeight: Font.Bold;
    property bool letterHeadings: false;
    property bool typeToJump: true;
    // Alternating Row Shading, System Badge, Reduce Transparency
    property bool rowStripes: false;
    property bool systemBadge: false;
    property bool solidPanels: false;
    // Portrait Layout: 'auto' uses the upright layout when the window is
    // taller than it is wide
    property string portraitMode: 'auto';
    readonly property bool portrait: portraitMode === 'always'
        || (portraitMode === 'auto' && root.height > root.width);
    property string transitionStyle: 'slide';
    property int slideMs: 7000;
    property string slideSource: 'all';
    property string articleStyle: 'off';
    property string legendAlign: 'left';
    // Volume Level: 1 is how loud the sounds and music have always been
    property real volumeScale: 1;
    property bool scrollIndicator: true;
    // the Selection Text Color choice ('' = the theme's own)
    property string selectionOverride: '';
    // text of the selected row: on a filled bar it is the bar's text color;
    // on the other styles there is no bar, so it is the theme's plain text
    readonly property string selectedText: selectionOverride !== ''
        ? selectionOverride
        : (highlightStyle === 'bar' ? current.focusTextColor : current.readableTextColor);
    property bool verticalMode: false;
    // true when Display Mode is set to Grid: the Game List screen shows a
    // multi-column grid of box art (see components/gameList/GameGrid.qml)
    // instead of List mode's single-column list + art preview. Mutually
    // exclusive with verticalMode - both are just parsed from the same
    // 'displayMode' setting value.
    property bool gridMode: false;
    // true when Display Mode is set to Gallery: the Game List screen shows
    // a horizontal coverflow of box art (see components/gameList/GameGallery.qml)
    // instead of List mode's single-column list + art preview. Mutually
    // exclusive with verticalMode/gridMode - all three are just parsed
    // from the same 'displayMode' setting value.
    property bool galleryMode: false;
    property double fontScale: 1.0;

    // Remappable buttons: the six non-protected controls. Each maps to the
    // theme role it fires. Accept/cancel and the d-pad/analog stick are
    // deliberately absent - the theme never remaps navigation.
    readonly property var remapSources: ['details', 'filters', 'prevPage', 'nextPage', 'pageUp', 'pageDown'];
    readonly property var remapRoles: ['details', 'filters', 'prevPage', 'nextPage', 'pageUp', 'pageDown'];
    readonly property var defaultButtonMap: ({
        details: 'details', filters: 'filters',
        prevPage: 'prevPage', nextPage: 'nextPage',
        pageUp: 'pageUp', pageDown: 'pageDown'
    });
    // physical button -> role. A permutation, so every role has one button.
    property var buttonMap: defaultButtonMap;

    function sourceFor(role) {
        for (const source in buttonMap) {
            if (buttonMap[source] === role) return source;
        }
        return role;
    }

    function keyMatches(event, source) {
        switch (source) {
            case 'details': return api.keys.isDetails(event);
            case 'filters': return api.keys.isFilters(event);
            case 'prevPage': return api.keys.isPrevPage(event);
            case 'nextPage': return api.keys.isNextPage(event);
            case 'pageUp': return api.keys.isPageUp(event);
            case 'pageDown': return api.keys.isPageDown(event);
        }
        return false;
    }

    // The components call these instead of api.keys.is* directly, so a
    // remapped button still fires the action the footer now prints for it.
    function isDetails(event) { return keyMatches(event, sourceFor('details')); }
    function isFilters(event) { return keyMatches(event, sourceFor('filters')); }
    function isPrevPage(event) { return keyMatches(event, sourceFor('prevPage')); }
    function isNextPage(event) { return keyMatches(event, sourceFor('nextPage')); }
    function isPageUp(event) { return keyMatches(event, sourceFor('pageUp')); }
    function isPageDown(event) { return keyMatches(event, sourceFor('pageDown')); }

    function validButtonMap(map) {
        if (!map || typeof map !== 'object') return false;

        for (const source of remapSources) {
            if (remapRoles.indexOf(map[source]) === -1) return false;
        }

        for (const role of remapRoles) {
            let count = 0;
            for (const source of remapSources) {
                if (map[source] === role) count++;
            }
            if (count !== 1) return false;
        }

        return true;
    }

    function setButtonRole(source, role) {
        if (buttonMap[source] === undefined) return;
        if (buttonMap[source] === role) return;

        // swap with whichever button currently owns the target role, so the
        // mapping stays a permutation instead of leaving a role with two
        // buttons and another with none
        const targetSource = sourceFor(role);
        const next = {};
        for (const key in buttonMap) next[key] = buttonMap[key];
        next[source] = role;
        next[targetSource] = buttonMap[source];

        buttonMap = next;
        api.memory.set('buttonMap', JSON.stringify(buttonMap));
    }

    function resetButtonMap() {
        const next = {};
        for (const key in defaultButtonMap) next[key] = defaultButtonMap[key];
        buttonMap = next;
        api.memory.set('buttonMap', JSON.stringify(buttonMap));
    }

    function loadButtonMap() {
        let stored = api.memory.get('buttonMap');

        if (typeof stored === 'string') {
            try {
                stored = JSON.parse(stored);
            } catch (error) {
                stored = undefined;
            }
        }

        if (validButtonMap(stored)) buttonMap = stored;
    }

    function setFontScale() {
        const size = settings.get('fontSize');

        if (size === 'small') {
            fontScale = 0.5;
        } else if (size === 'medium') {
            fontScale = 0.75;
        } else {
            fontScale = 1.0;
        }
    }

    // every theme, by the value the Theme setting stores; the second field
    // says which palette the Accent Color setting uses on it
    readonly property var themesByName: ({
        'light': lightTheme, 'dark': darkTheme, 'black': blackTheme,
        'sapphire': sapphireTheme, 'ruby': rubyTheme, 'emerald': emeraldTheme,
        'amethyst': amethystTheme, 'amber': amberTheme, 'aquamarine': aquamarineTheme,
        'diamond': diamondTheme, 'contrast': contrastTheme
    });

    // Theme and Auto Light/Dark both decide the theme: with a schedule set,
    // Light shows inside its hours and Dark outside them, otherwise the
    // chosen Theme is used
    property string chosenTheme: 'light';
    property string autoWindow: 'off';
    // which themes the schedule uses; both default to the built-in pair
    property string autoDayTheme: 'light';
    property string autoNightTheme: 'dark';

    function applyTheme() {
        let name = chosenTheme;

        if (autoWindow !== 'off') {
            const hours = autoWindow.split('-').map(Number);
            const hour = new Date().getHours();

            name = (hour >= hours[0] && hour < hours[1]) ? autoDayTheme : autoNightTheme;
        }

        current = themesByName[name] ?? lightTheme;
    }

    function setColorTheme(value) {
        chosenTheme = value;
        applyTheme();
    }

    function setAutoTheme(value) {
        autoWindow = value ?? 'off';
        applyTheme();
        autoThemeTimer.running = autoWindow !== 'off';
    }

    function setAutoDayTheme(value) {
        autoDayTheme = themesByName[value] ? value : 'light';
        applyTheme();
    }

    function setAutoNightTheme(value) {
        autoNightTheme = themesByName[value] ? value : 'dark';
        applyTheme();
    }

    // Burn-in Protection: every couple of minutes the layout steps to the
    // next of nine positions a few pixels apart, so no pixel is held on one
    // part of the picture for long
    readonly property var burnSteps: [[0, 0], [3, 0], [3, 3], [0, 3], [-3, 3], [-3, 0], [-3, -3], [0, -3], [3, -3]]
    property int burnStep: 0;

    Behavior on burnShiftX { NumberAnimation { duration: 2000 * theme.motionScale; } }
    Behavior on burnShiftY { NumberAnimation { duration: 2000 * theme.motionScale; } }

    Timer {
        interval: 120000;
        repeat: true;
        running: burnIn;
        onTriggered: {
            burnStep = (burnStep + 1) % burnSteps.length;
            burnShiftX = burnSteps[burnStep][0];
            burnShiftY = burnSteps[burnStep][1];
        }
    }

    Timer {
        id: autoThemeTimer;

        interval: 60000;
        repeat: true;
        onTriggered: applyTheme();
    }

    // Accent colours, one set per kind of background: the light theme gets
    // the deeper tones so they stay readable on white. Applied by assigning
    // each theme's own accentColor, which everything reads through
    // theme.current.accentColor, so no screen needs to know about this.
    readonly property var accentColorsLight: ({
        'blue': '#2f7bdb', 'green': '#2a9d6a', 'orange': '#d9731a', 'red': '#d03a33',
        'purple': '#7d4cdb', 'pink': '#d4489a', 'yellow': '#b8860b'
    });
    readonly property var accentColorsDark: ({
        'blue': '#5b9bf0', 'green': '#4cc38a', 'orange': '#f0953c', 'red': '#e5534b',
        'purple': '#a371f7', 'pink': '#e879b9', 'yellow': '#e3b341'
    });

    function setAccentColor(value) {
        accent = value ?? 'default';

        for (const name in themesByName) {
            const item = themesByName[name];
            const palette = item.isDark ? accentColorsDark : accentColorsLight;

            item.accentColor = palette[accent] ?? item.defaultAccent;
        }
    }

    // Font Color: recolors the plain text (titles, game names, details) but
    // not the text on the selection bar, which keeps its own contrast.
    // 'contrast' is white on the dark themes and black on the light ones.
    readonly property var fontColorsLight: ({
        'contrast': '#000000', 'silver': '#5c636c', 'blue': '#2f7bdb', 'green': '#2a9d6a',
        'orange': '#d9731a', 'red': '#d03a33', 'purple': '#7d4cdb', 'pink': '#d4489a', 'yellow': '#b8860b'
    });
    readonly property var fontColorsDark: ({
        'contrast': '#ffffff', 'silver': '#b8bec7', 'blue': '#8ab8f5', 'green': '#7fd9ae',
        'orange': '#f5b06b', 'red': '#f08a84', 'purple': '#c3a2fa', 'pink': '#f2a6d1', 'yellow': '#ecc965'
    });
    // each theme's own text colors, noted before the first change so
    // "Default" can put them back
    property var fontDefaults: ({});
    readonly property var fontKeys: ['titleColor', 'readableTextColor', 'detailsColor', 'blurTextColor', 'defaultHeaderNameColor'];

    function setFontColor(value) {
        const choice = value ?? 'default';

        for (const name in themesByName) {
            const item = themesByName[name];

            if (fontDefaults[name] === undefined) {
                const saved = {};
                for (const key of fontKeys) saved[key] = item[key];
                fontDefaults[name] = saved;
            }

            const color = (item.isDark ? fontColorsDark : fontColorsLight)[choice];

            for (const key of fontKeys) {
                if (color === undefined) {
                    item[key] = fontDefaults[name][key];
                } else if (key === 'blurTextColor' || key === 'detailsColor' || key === 'defaultHeaderNameColor') {
                    // the quieter text stays a little dimmer than the titles
                    item[key] = '#' + (key === 'blurTextColor' ? 'b3' : 'cc') + color.substring(1);
                } else {
                    item[key] = color;
                }
            }
        }
    }

    // Selection Text Color: the text on the selection bar. The bar itself
    // takes the theme's highlight (or the accent), so these are fixed
    // colors that read on dark bars; Black is for light ones.
    readonly property var selectionColors: ({
        'white': '#ffffff', 'black': '#000000', 'yellow': '#ffe066', 'orange': '#ffb454',
        'green': '#8fe6a8', 'cyan': '#7fe3f0', 'pink': '#ffa8d4'
    });
    property var selectionDefaults: ({});

    function setSelectionTextColor(value) {
        for (const name in themesByName) {
            const item = themesByName[name];

            if (selectionDefaults[name] === undefined) selectionDefaults[name] = item.focusTextColor;

            item.focusTextColor = selectionColors[value] ?? selectionDefaults[name];
        }

        selectionOverride = selectionColors[value] ?? '';
    }

    function setRowDensity(value) { rowScale = ({ 'compact': .82, 'spacious': 1.22 })[value] ?? 1; }
    function setTextAlign(value) { centerText = value === 'center'; }
    function setFavoriteMarker(value) { favoriteMarker = value ?? 'star'; }
    function setBatteryStyle(value) { batteryStyle = value ?? 'icon'; }
    function setDateFormat(value) { dateFormat = value ?? 'dmy'; }
    function setArtStyle(value) { artStyle = value ?? 'rounded'; }
    function setCollectionIcons(value) { monoIcons = value === 'mono'; }
    function setReduceMotion(value) { motionScale = value === true ? 0 : 1; }
    function setBurnIn(value) {
        burnIn = value === true;
        if (!burnIn) { burnShiftX = 0; burnShiftY = 0; }
    }
    function setHaptics(value) { haptics = value === true; }
    function setMarqueeSpeed(value) {
        marqueeMs = ({ 'slow': 40, 'fast': 11 })[value] ?? 22;
        marqueeOnce = value === 'once';
    }
    function setLongTitles(value) { longTitles = value ?? 'scroll'; }
    function setPortraitMode(value) { portraitMode = value ?? 'auto'; }
    function setRowStripes(value) { rowStripes = value === true; }
    function setSystemBadge(value) { systemBadge = value === true; }

    // Reduce Transparency: the see-through parts of the themes (the
    // translucent selection bars and logos, which use bgOpacity) become
    // solid. The blurred panels check solidPanels themselves.
    property var opacityDefaults: ({});

    function setSolidPanels(value) {
        solidPanels = value === true;

        for (const name in themesByName) {
            const item = themesByName[name];

            if (opacityDefaults[name] === undefined) opacityDefaults[name] = item.bgOpacity;

            item.bgOpacity = solidPanels ? 1 : opacityDefaults[name];
        }
    }

    function setCleanTitles(value) { cleanTitles = value !== false; }
    function setRegionBadge(value) { regionBadge = value === true; }
    function setTextWeight(value) { fontWeight = ({ 'semibold': Font.DemiBold, 'regular': Font.Normal })[value] ?? Font.Bold; }
    function setLetterHeadings(value) { letterHeadings = value === true; }
    function setTypeToJump(value) { typeToJump = value !== false; }
    function setPageTransition(value) { transitionStyle = value ?? 'slide'; }
    function setSlideSeconds(value) {
        const seconds = parseInt(value);
        slideMs = (isNaN(seconds) ? 7 : seconds) * 1000;
    }
    function setSlideSource(value) { slideSource = value ?? 'all'; }
    function setConfirmLaunch(value) { confirmLaunch = value === true; }
    function setArticleStyle(value) { articleStyle = value ?? 'off'; }
    function setLegendAlign(value) { legendAlign = value ?? 'left'; }
    function setVolumeLevel(value) { volumeScale = ({ 'low': .45, 'high': 1.5 })[value] ?? 1; }
    function setScrollIndicator(value) { scrollIndicator = value === true; }

    // Titles Starting with "The": 'end' shows "The Legend of Zelda" as
    // "Legend of Zelda, The"; 'front' shows "Legend of Zelda, The" as "The
    // Legend of Zelda". The sort key puts the list in the order it is shown.
    // Clean Titles: the text in brackets after a game's name - (USA),
    // (Rev A), [!] - is dropped. A title that is nothing but brackets is
    // left alone.
    function cleanedTitle(text) {
        const cleaned = text.replace(/\s*[\(\[][^\)\]]*[\)\]]/g, '').trim();
        return cleaned.length > 0 ? cleaned : text;
    }

    // Region Badge: a short label for the region in the title's brackets,
    // or '' when there is none
    readonly property var regionLabels: ({
        'usa': 'US', 'u': 'US', 'america': 'US', 'canada': 'CA', 'europe': 'EU', 'e': 'EU',
        'japan': 'JP', 'j': 'JP', 'world': 'WW', 'korea': 'KR', 'brazil': 'BR',
        'germany': 'DE', 'france': 'FR', 'spain': 'ES', 'italy': 'IT', 'australia': 'AU',
        'asia': 'AS', 'china': 'CN', 'taiwan': 'TW', 'netherlands': 'NL', 'sweden': 'SE',
        'russia': 'RU', 'uk': 'UK', 'hong kong': 'HK'
    });

    function regionOf(text) {
        if (!text) return '';

        const groups = text.match(/[\(\[][^\)\]]*[\)\]]/g);
        if (!groups) return '';

        for (const group of groups) {
            const parts = group.slice(1, -1).split(/[,\/]/);
            const labels = [];

            for (const part of parts) {
                const label = regionLabels[part.trim().toLowerCase()];
                if (label !== undefined && labels.indexOf(label) === -1) labels.push(label);
            }

            if (labels.length > 0) return labels.slice(0, 2).join('/');
        }

        return '';
    }

    // System Badge: the platform label of a game, on the lists that mix
    // platforms (All Games, Last Played and Favorites). "gameCollections" is
    // the game's own list of collections.
    function systemLabelOf(gameCollections) {
        if (!systemBadge) return '';

        const shortName = root.currentShortName;
        if (shortName !== 'allgames' && shortName !== 'recents' && shortName !== 'favorites') return '';
        if (!gameCollections || gameCollections.count === 0) return '';

        const collection = gameCollections.get(0);
        return collection && collection.shortName ? collectionData.getBadge(collection.shortName) : '';
    }

    function displayTitle(raw) {
        if (!raw) return raw;

        const text = cleanTitles ? cleanedTitle(raw) : raw;
        if (articleStyle === 'off') return text;

        if (articleStyle === 'end') {
            const m = /^(the|an|a)\s+(.+)$/i.exec(text);
            return m ? m[2] + ', ' + m[1] : text;
        }

        const m = /^(.+),\s*(the|an|a)$/i.exec(text);
        return m ? m[2] + ' ' + m[1] : text;
    }

    function sortKey(text) {
        return String(displayTitle(text) ?? '').toLowerCase();
    }

    function setHighlightStyle(value) { highlightStyle = value ?? 'bar'; }
    function setDividers(value) { dividers = value !== false; }
    function setImageFit(value) { imageFit = value ?? 'fit'; }
    function setWrapLists(value) { wrapLists = value === true; }
    function setJumpAmount(value) {
        const amount = parseInt(value);
        jumpAmount = isNaN(amount) ? 0 : amount;
    }

    function setCountStyle(value) { countStyle = value ?? 'slash'; }
    function setClockStyle(value) { clockStyle = value ?? 'both'; }
    function setClockSeconds(value) { clockSeconds = value === true; }

    // the three levels: how opaque the blurred artwork is over the background
    function setBackgroundBlur(value) {
        backgroundBlur = ({ 'subtle': .18, 'medium': .32, 'strong': .5 })[value] ?? 0;
    }

    function setOverscan(value) {
        const percent = parseInt(value);
        overscan = isNaN(percent) ? 0 : percent / 100;
    }

    function setTapTargets(value) {
        const sizes = {
            'smallest': [.8, 0],
            'smaller': [.87, 0],
            'small': [.94, 0],
            'large': [1.12, .5],
            'larger': [1.25, 1],
            'largest': [1.4, 1.4],
        };
        const size = sizes[value] || [1, 0];
        tapScale = size[0];
        tapReach = size[1];
    }

    // note the two names in play here: "controllerLayout" is the setting the
    // user picks, while "buttonGuide" is the label map it selects, which the
    // footers read as theme.buttonGuide.accept/cancel/etc
    readonly property var guideItems: ({
        'switch': switchButtons, 'xbox': xboxButtons, 'playstation': playStationButtons
    });
    readonly property var buttonGuide: {
        const guide = guideItems[controllerLayout] ?? switchButtons;
        const label = function (role) {
            return guide[sourceFor(role)] ?? guide[role];
        };

        return {
            accept: guide.accept,
            cancel: guide.cancel,
            details: label('details'),
            filters: label('filters'),
            prevPage: label('prevPage'),
            nextPage: label('nextPage'),
            pageUp: label('pageUp'),
            pageDown: label('pageDown')
        };
    }

    function setControllerLayout(value) {
        controllerLayout = value;
        xboxMode = (value === 'xbox' || value === 'playstation');
    }

    function setVerticalMode(value) {
        verticalMode = (value === 'sidebar');
    }

    function setGridMode(value) {
        gridMode = (value === 'grid');
    }

    function setGalleryMode(value) {
        galleryMode = (value === 'gallery');
    }

    Component.onCompleted: {
        loadButtonMap();

        settings.addCallback('colorTheme', setColorTheme);
        settings.addCallback('controllerLayout', setControllerLayout);
        settings.addCallback('fontSize', setFontScale);
        settings.addCallback('accentColor', setAccentColor);
        settings.addCallback('fontColor', setFontColor);
        settings.addCallback('selectionTextColor', setSelectionTextColor);
        settings.addCallback('countStyle', setCountStyle);
        settings.addCallback('autoTheme', setAutoTheme);
        settings.addCallback('autoDayTheme', setAutoDayTheme);
        settings.addCallback('autoNightTheme', setAutoNightTheme);
        settings.addCallback('rowDensity', setRowDensity);
        settings.addCallback('textAlign', setTextAlign);
        settings.addCallback('favoriteMarker', setFavoriteMarker);
        settings.addCallback('batteryStyle', setBatteryStyle);
        settings.addCallback('dateFormat', setDateFormat);
        settings.addCallback('artStyle', setArtStyle);
        settings.addCallback('collectionIcons', setCollectionIcons);
        settings.addCallback('reduceMotion', setReduceMotion);
        settings.addCallback('burnIn', setBurnIn);
        settings.addCallback('haptics', setHaptics);
        settings.addCallback('highlightStyle', setHighlightStyle);
        settings.addCallback('marqueeSpeed', setMarqueeSpeed);
        settings.addCallback('longTitles', setLongTitles);
        settings.addCallback('confirmLaunch', setConfirmLaunch);
        settings.addCallback('cleanTitles', setCleanTitles);
        settings.addCallback('rowStripes', setRowStripes);
        settings.addCallback('portraitMode', setPortraitMode);
        settings.addCallback('systemBadge', setSystemBadge);
        settings.addCallback('solidPanels', setSolidPanels);
        settings.addCallback('regionBadge', setRegionBadge);
        settings.addCallback('textWeight', setTextWeight);
        settings.addCallback('letterHeadings', setLetterHeadings);
        settings.addCallback('typeToJump', setTypeToJump);
        settings.addCallback('pageTransition', setPageTransition);
        settings.addCallback('slideSeconds', setSlideSeconds);
        settings.addCallback('slideSource', setSlideSource);
        settings.addCallback('articleStyle', setArticleStyle);
        settings.addCallback('legendAlign', setLegendAlign);
        settings.addCallback('volumeLevel', setVolumeLevel);
        settings.addCallback('scrollbar', setScrollIndicator);
        settings.addCallback('dividers', setDividers);
        settings.addCallback('imageFit', setImageFit);
        settings.addCallback('wrapLists', setWrapLists);
        settings.addCallback('jumpAmount', setJumpAmount);
        settings.addCallback('clockStyle', setClockStyle);
        settings.addCallback('clockSeconds', setClockSeconds);
        settings.addCallback('backgroundBlur', setBackgroundBlur);
        settings.addCallback('overscan', setOverscan);
        settings.addCallback('tapTargetSize', setTapTargets);
        settings.addCallback('displayMode', setVerticalMode);
        settings.addCallback('displayMode', setGridMode);
        settings.addCallback('displayMode', setGalleryMode);
    }

    LightTheme { id: lightTheme; }
    DarkTheme { id: darkTheme; }
    BlackTheme { id: blackTheme; }

    // the coloured themes: each is the Dark theme tinted from one hue
    HighContrastTheme { id: contrastTheme; }
    GemTheme { id: sapphireTheme; hue: .60; saturation: .75; }
    GemTheme { id: rubyTheme; hue: .99; saturation: .72; accentLightness: .6; }
    GemTheme { id: emeraldTheme; hue: .40; saturation: .65; accentSaturation: .55; accentLightness: .54; }
    GemTheme { id: amethystTheme; hue: .76; saturation: .55; accentLightness: .68; }
    GemTheme { id: amberTheme; hue: .11; saturation: .8; accentLightness: .52; }
    GemTheme { id: aquamarineTheme; hue: .49; saturation: .7; accentSaturation: .55; accentLightness: .52; }

    // Diamond: the Light theme in cool silver, with slate-grey selection bars
    LightTheme {
        id: diamondTheme;

        bgColor: '#dde1e6';
        highlightColor: '#3a424c';
        blurTextColor: '#2b3138';
        readableTextColor: '#2b3138';
        detailsColor: '#2b3138';
        textInputBackgroundColor: '#cdd2d8';
        textInputBorderColor: '#aeb5bd';
        textInputPlaceholderColor: '#9aa2ab';
        footerCountColor: '#8a929c';
        defaultAccent: '#7a8ca0';
    }


    SwitchButtons { id: switchButtons; }
    XboxButtons { id: xboxButtons; }
    PlayStationButtons { id: playStationButtons; }
}
