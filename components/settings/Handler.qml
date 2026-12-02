import QtQuick 2.15

Item {
    property var keys: [
        // Layout
        'displayMode', 'cardsSize', 'fontSize', 'portraitMode', 'rowDensity', 'textAlign', 'scrollbar', 'highlightStyle', 'dividers', 'rowStripes',
        // Titles
        'longTitles', 'marqueeSpeed', 'articleStyle', 'cleanTitles', 'regionBadge', 'systemBadge', 'textWeight', 'letterHeadings',
        // Colors
        'colorTheme', 'autoTheme', 'autoDayTheme', 'autoNightTheme', 'accentColor', 'fontColor', 'selectionTextColor',
        // Cards & Icons
        'artStyle', 'imageFit', 'dropShadow', 'backgroundBlur', 'favoriteMarker', 'collectionIcons', 'collectionLogos', 'logoTitles',
        // Screen
        'overscan', 'dimTimeout', 'burnIn', 'reduceMotion', 'solidPanels', 'pageTransition',
        // Header & Footer
        'legendAlign', 'countStyle', 'batteryStyle',
        // Date & Time
        'twentyFourHour', 'dateFormat', 'clockStyle', 'clockSeconds',
        // Controls
        'controllerLayout', 'tapTargetSize', 'haptics', 'swipePaging', 'wrapLists', 'jumpAmount', 'typeToJump', 'confirmLaunch',
        // Sound
        'bgMusic', 'navSounds', 'volumeLevel',
        // Media & Artwork
        'cycleArt', 'preferBox', 'screenshotPreview', 'gameListVideo', 'gameDetailsVideo', 'quietVideo', 'quickVideo', 'attractTitle', 'idleAttract', 'idleScreen', 'slideSeconds', 'slideSource', 'delayedImage',
        // Collections
        'favoritesOnTop', 'showAllGames', 'startOnAllGames', 'rememberGame', 'showRecents', 'showFavorites'
    ];

    // maps the first key of a group to the section title shown above it in
    // the settings list, so related settings are visually grouped together
    property var sections: {
        'displayMode': 'Layout',
        'longTitles': 'Titles',
        'colorTheme': 'Colors',
        'artStyle': 'Cards & Icons',
        'overscan': 'Screen',
        'countStyle': 'Header & Footer',
        'twentyFourHour': 'Date & Time',
        'controllerLayout': 'Controls',
        'bgMusic': 'Sound',
        'cycleArt': 'Media & Artwork',
        'favoritesOnTop': 'Collections',
    }

    function sectionTitle(key) { return sections[key]; }

    // one list for the Theme row and the two Auto Light/Dark theme rows
    readonly property var themeOptions: [
        'light', 'dark', 'black', 'contrast', 'sapphire', 'ruby', 'emerald', 'amethyst',
        'amber', 'aquamarine', 'diamond'
    ];
    readonly property var themeLabels: {
        'light': 'Light', 'dark': 'Dark', 'black': 'Black', 'contrast': 'High Contrast',
        'sapphire': 'Sapphire', 'ruby': 'Ruby', 'emerald': 'Emerald', 'amethyst': 'Amethyst',
        'amber': 'Amber', 'aquamarine': 'Aquamarine', 'diamond': 'Diamond'
    };

    // The Settings screen shows one tab at a time. Each tab gathers some of
    // the sections above; the last one also holds the Platforms row and the
    // reset row.
    property var tabs: [
        { title: 'Layout', sections: ['Layout'] },
        { title: 'Titles', sections: ['Titles'] },
        { title: 'Colors', sections: ['Colors'] },
        { title: 'Cards', sections: ['Cards & Icons'] },
        { title: 'Display', sections: ['Screen', 'Header & Footer', 'Date & Time'] },
        { title: 'Controls', sections: ['Controls'] },
        { title: 'Media', sections: ['Sound', 'Media & Artwork'] },
        { title: 'Library', sections: ['Collections'] }
    ];

    // the tab a section belongs to (-1 if none)
    function tabOfSection(sectionName) {
        for (let i = 0; i < tabs.length; i++) {
            if (tabs[i].sections.indexOf(sectionName) !== -1) return i;
        }

        return -1;
    }

    // most settings are simple on/off toggles; a key listed here instead
    // cycles through a fixed list of values (see "options" below) each time
    // it's activated, rendered as a labelled value rather than an on/off icon
    property var types: {
        'displayMode': 'select',
        'cardsSize': 'select',
        'fontSize': 'select',
        'colorTheme': 'select',
        'autoDayTheme': 'select',
        'autoNightTheme': 'select',
        'accentColor': 'select',
        'fontColor': 'select',
        'portraitMode': 'select',
        'textWeight': 'select',
        'pageTransition': 'select',
        'slideSeconds': 'select',
        'slideSource': 'select',
        'longTitles': 'select',
        'idleScreen': 'select',
        'marqueeSpeed': 'select',
        'articleStyle': 'select',
        'legendAlign': 'select',
        'volumeLevel': 'select',
        'highlightStyle': 'select',
        'imageFit': 'select',
        'jumpAmount': 'select',
        'autoTheme': 'select',
        'artStyle': 'select',
        'rowDensity': 'select',
        'textAlign': 'select',
        'favoriteMarker': 'select',
        'collectionIcons': 'select',
        'dimTimeout': 'select',
        'batteryStyle': 'select',
        'dateFormat': 'select',
        'selectionTextColor': 'select',
        'backgroundBlur': 'select',
        'countStyle': 'select',
        'clockStyle': 'select',
        'idleAttract': 'select',
        'overscan': 'select',
        'controllerLayout': 'select',
        'tapTargetSize': 'select',
        'cycleArt': 'select',
    }

    property var options: {
        'displayMode': ['list', 'sidebar', 'grid', 'gallery'],
        'cardsSize': ['small', 'medium', 'large'],
        'fontSize': ['large', 'medium', 'small'],
        'colorTheme': themeOptions,
        'autoDayTheme': themeOptions,
        'autoNightTheme': themeOptions,
        'accentColor': ['default', 'blue', 'green', 'orange', 'red', 'purple', 'pink', 'yellow'],
        'fontColor': ['default', 'contrast', 'silver', 'blue', 'green', 'orange', 'red', 'purple', 'pink', 'yellow'],
        'autoTheme': ['off', '6-18', '7-19', '8-20', '8-22'],
        'artStyle': ['rounded', 'square', 'crt'],
        'rowDensity': ['compact', 'normal', 'spacious'],
        'textAlign': ['left', 'center'],
        'favoriteMarker': ['star', 'heart', 'off'],
        'collectionIcons': ['original', 'mono'],
        'dimTimeout': ['off', '1', '2', '5', '10'],
        'batteryStyle': ['icon', 'both', 'percent', 'off'],
        'dateFormat': ['dmy', 'mdy', 'ymd'],
        'highlightStyle': ['bar', 'underline', 'stripe'],
        'imageFit': ['fit', 'fill', 'stretch'],
        'jumpAmount': ['letter', '1', '5', '10'],
        'marqueeSpeed': ['slow', 'normal', 'fast', 'once'],
        'articleStyle': ['off', 'end', 'front'],
        'legendAlign': ['left', 'center', 'right'],
        'volumeLevel': ['low', 'medium', 'high'],
        'longTitles': ['scroll', 'ellipsis', 'wrap'],
        'idleScreen': ['slideshow', 'attract'],
        'textWeight': ['bold', 'semibold', 'regular'],
        'pageTransition': ['slide', 'fade', 'none'],
        'slideSeconds': ['3', '5', '7', '15'],
        'slideSource': ['all', 'favorites', 'collection'],
        'portraitMode': ['auto', 'always', 'never'],
        'selectionTextColor': ['default', 'white', 'black', 'yellow', 'orange', 'green', 'cyan', 'pink'],
        'backgroundBlur': ['off', 'subtle', 'medium', 'strong'],
        'countStyle': ['slash', 'of', 'off'],
        'clockStyle': ['both', 'time', 'date', 'off'],
        'idleAttract': ['off', '1', '2', '5', '10'],
        'overscan': ['off', '2', '4', '6', '8'],
        'controllerLayout': ['switch', 'xbox', 'playstation'],
        'tapTargetSize': ['smallest', 'smaller', 'small', 'normal', 'large', 'larger', 'largest'],
        'cycleArt': ['all', 'common', 'boxes', 'screens'],
    }

    property var optionLabels: {
        'displayMode': { 'list': 'List', 'sidebar': 'Sidebar', 'grid': 'Grid', 'gallery': 'Gallery' },
        'cardsSize': { 'small': 'Small', 'medium': 'Medium', 'large': 'Large' },
        'fontSize': { 'large': 'Large', 'medium': 'Medium', 'small': 'Small' },
        'colorTheme': themeLabels,
        'autoDayTheme': themeLabels,
        'autoNightTheme': themeLabels,
        'fontColor': {
            'default': 'Default', 'contrast': 'Contrast', 'silver': 'Silver', 'blue': 'Blue', 'green': 'Green',
            'orange': 'Orange', 'red': 'Red', 'purple': 'Purple', 'pink': 'Pink', 'yellow': 'Yellow'
        },
        'autoTheme': { 'off': 'Off', '6-18': '6am - 6pm', '7-19': '7am - 7pm', '8-20': '8am - 8pm', '8-22': '8am - 10pm' },
        'artStyle': { 'rounded': 'Rounded', 'square': 'Square', 'crt': 'CRT' },
        'rowDensity': { 'compact': 'Compact', 'normal': 'Normal', 'spacious': 'Spacious' },
        'textAlign': { 'left': 'Left', 'center': 'Centered' },
        'favoriteMarker': { 'star': 'Star', 'heart': 'Heart', 'off': 'Hidden' },
        'collectionIcons': { 'original': 'Original', 'mono': 'Monochrome' },
        'dimTimeout': { 'off': 'Off', '1': '1 min', '2': '2 min', '5': '5 min', '10': '10 min' },
        'batteryStyle': { 'icon': 'Icon', 'both': 'Icon & %', 'percent': 'Percent Only', 'off': 'Hidden' },
        'dateFormat': { 'dmy': 'DD/MM/YYYY', 'mdy': 'MM/DD/YYYY', 'ymd': 'YYYY-MM-DD' },
        'highlightStyle': { 'bar': 'Filled Bar', 'underline': 'Underline', 'stripe': 'Stripe' },
        'imageFit': { 'fit': 'Fit', 'fill': 'Fill', 'stretch': 'Stretch' },
        'jumpAmount': { 'letter': 'By Letter', '1': '1 Game', '5': '5 Games', '10': '10 Games' },
        'marqueeSpeed': { 'slow': 'Slow', 'normal': 'Normal', 'fast': 'Fast', 'once': 'Once' },
        'articleStyle': { 'off': 'As Is', 'end': 'Name, The', 'front': 'The Name' },
        'legendAlign': { 'left': 'Left', 'center': 'Center', 'right': 'Right' },
        'volumeLevel': { 'low': 'Low', 'medium': 'Medium', 'high': 'High' },
        'longTitles': { 'scroll': 'Scroll', 'ellipsis': 'Cut with "..."', 'wrap': 'Two Lines' },
        'idleScreen': { 'slideshow': 'Slideshow', 'attract': 'Attract Mode' },
        'textWeight': { 'bold': 'Bold', 'semibold': 'Semi-bold', 'regular': 'Regular' },
        'pageTransition': { 'slide': 'Slide', 'fade': 'Fade', 'none': 'None' },
        'slideSeconds': { '3': '3 sec', '5': '5 sec', '7': '7 sec', '15': '15 sec' },
        'slideSource': { 'all': 'All Games', 'favorites': 'Favorites', 'collection': 'Collection' },
        'portraitMode': { 'auto': 'Auto', 'always': 'Always', 'never': 'Never' },
        'selectionTextColor': {
            'default': 'Default', 'white': 'White', 'black': 'Black', 'yellow': 'Yellow',
            'orange': 'Orange', 'green': 'Green', 'cyan': 'Cyan', 'pink': 'Pink'
        },
        'backgroundBlur': { 'off': 'Off', 'subtle': 'Subtle', 'medium': 'Medium', 'strong': 'Strong' },
        'countStyle': { 'slash': '1/420', 'of': '1 of 420', 'off': 'Hidden' },
        'clockStyle': { 'both': 'Time & Date', 'time': 'Time Only', 'date': 'Date Only', 'off': 'Hidden' },
        'idleAttract': { 'off': 'Off', '1': '1 min', '2': '2 min', '5': '5 min', '10': '10 min' },
        'accentColor': { 'default': 'Default', 'blue': 'Blue', 'green': 'Green', 'orange': 'Orange', 'red': 'Red', 'purple': 'Purple', 'pink': 'Pink', 'yellow': 'Yellow' },
        // percent of the screen's width and height left empty on each side
        'overscan': { 'off': 'Off', '2': '2%', '4': '4%', '6': '6%', '8': '8%' },
        'controllerLayout': { 'switch': 'Switch', 'xbox': 'Xbox', 'playstation': 'PlayStation' },
        'tapTargetSize': {
            'smallest': 'Smallest', 'smaller': 'Smaller', 'small': 'Small', 'normal': 'Normal',
            'large': 'Large', 'larger': 'Larger', 'largest': 'Largest'
        },
        // kept to roughly the width of "Sidebar"/"Gallery" - the value
        // column in SettingsItem is a fixed width and elides past that
        'cycleArt': { 'all': 'All Art', 'common': 'Common', 'boxes': 'Box Art', 'screens': 'Screens' },
    }

    // Some settings only do anything in certain Display Modes. Those rows stay
    // in the list and are grayed out instead of being hidden, so the list
    // never reshuffles underneath the selection (see SettingsScroll.qml).
    //
    // "mode" is optional: QML bindings pass the Display Mode in explicitly so
    // they re-evaluate when it changes, since get() reads a plain JS object
    // that doesn't notify. Plain JS callers can leave it out.
    function isRelevant(key, mode, allGamesShown) {
        const displayMode = mode ?? get('displayMode');

        // no battery, no Battery setting (a desktop, say)
        if (key === 'batteryStyle') {
            return !isNaN(api.device.batteryPercent);
        }

        // the Cycle Art button is only wired up on the single-column game
        // list (List and Sidebar) - Grid and Gallery pick art per card and
        // onFiltersPressed() returns early in both
        if (key === 'cycleArt') {
            return displayMode === 'list' || displayMode === 'sidebar';
        }

        // there's nothing to start on if the All Games collection itself is
        // switched off, so the row above this one disables it
        if (key === 'startOnAllGames') {
            return allGamesShown ?? get('showAllGames');
        }

        return true;
    }

    function type(key) { return types[key] ?? 'toggle'; }
    function title(key) { return titles[key]; }

    // Reset to Defaults: puts every setting back to the value it has on a
    // fresh install
    function resetAll() {
        for (const key of keys) {
            set(key, defaults[key]);
        }
    }

    function toggle(key) { set(key, !values[key]); }

    // step defaults to +1 (Accept's behaviour); Left/Right on the settings
    // screen pass -1/+1 so a multi-option row can be walked both ways instead
    // of only wrapping forward
    function cycle(key, step = 1) {
        const opts = options[key];
        if (opts === undefined) return;

        const currentIndex = opts.indexOf(get(key));

        // -1 means the stored value isn't one of the options at all, which
        // sanitized() should have caught - land on a real option either way
        // rather than letting the modulo below pick an arbitrary one
        const nextIndex = (currentIndex === -1)
            ? (step > 0 ? 0 : opts.length - 1)
            : (currentIndex + step + opts.length) % opts.length;

        set(key, opts[nextIndex]);
    }

    // activates a row the way Accept/tap does: toggles booleans, cycles selects
    function activate(key) {
        if (type(key) === 'select') {
            cycle(key);
        } else {
            toggle(key);
        }
    }

    function optionLabel(key) {
        const value = get(key);
        const labels = optionLabels[key];

        if (labels === undefined || labels[value] === undefined) return value;

        return labels[value];
    }

    // Settings that used to be stored under a different key, or as a plain
    // on/off boolean before becoming a named list of options. Consulted only
    // when the current key isn't in api.memory yet, so an existing install
    // keeps the choice it already made instead of quietly reverting.
    function migrated(key) {
        if (key === 'colorTheme') {
            const old = api.memory.get('darkMode');
            if (old === undefined || old === null) return undefined;

            return old ? 'dark' : 'light';
        }

        if (key === 'controllerLayout') {
            const old = api.memory.get('buttonGuide');
            if (old === undefined || old === null) return undefined;

            return old ? 'xbox' : 'switch';
        }

        return undefined;
    }

    // Rejects a stored value that's no longer one of the options - e.g. an
    // install carrying displayMode: 'classic', which is now called 'list'.
    // Without this the value survives in memory, matches nothing, and the
    // row's label renders as the raw string until it's cycled.
    function sanitized(key, value) {
        const opts = options[key];

        if (opts === undefined) return value;
        if (opts.indexOf(value) !== -1) return value;

        return defaults[key];
    }

    function get(key) {
        if (values[key] === null) {
            // ?? rather than ||: an on/off setting stored as false is a real
            // value and must not fall through to the default
            const stored = api.memory.get(key) ?? migrated(key) ?? defaults[key];
            set(key, sanitized(key, stored));
        }

        return values[key];
    }

    function saveAll() {
        for (const key of keys) {
            api.memory.set(key, get(key));
        }
    }

    function set(key, value) {
        if (values[key] === undefined) return;

        values[key] = value;
        callback(key);
    }

    function addCallback(key, callback) {
        if (callbacks[key] === undefined) return;

        callbacks[key].push(callback);
    }

    function removeCallback(key, callback) {
        if (callbacks[key] === undefined) return;

        const index = callbacks[key].indexOf(callback);
        if (index !== -1) {
            callbacks[key].splice(index, 1);
        }
    }

    function callback(key) {
        if (callbacks[key] === undefined) return;

        for (let i = 0; i < callbacks[key].length; i++) {
            try {
                callbacks[key][i](values[key]);
            } catch (e) {
                // one broken callback must not stop the rest from running, but
                // swallowing it outright hid real errors - a component whose
                // callback throws just goes quietly out of sync forever, with
                // nothing anywhere to say why. Reported and then carried on.
                console.warn('settings: callback for "' + key + '" threw:', e);
            }
        }
    }

    property var defaults: {
        'cycleArt': 'common',
        'screenshotPreview': true,
        'displayMode': 'list',
        'cardsSize': 'medium',
        'bgMusic': false,
        'navSounds': true,
        'colorTheme': 'light',
        'accentColor': 'default',
        'fontColor': 'default',
        'portraitMode': 'auto',
        'rowStripes': false,
        'systemBadge': false,
        'solidPanels': false,
        'textWeight': 'bold',
        'pageTransition': 'slide',
        'slideSeconds': '7',
        'slideSource': 'all',
        'cleanTitles': true,
        'regionBadge': false,
        'letterHeadings': false,
        'typeToJump': true,
        'longTitles': 'scroll',
        'idleScreen': 'slideshow',
        'confirmLaunch': false,
        'marqueeSpeed': 'normal',
        'articleStyle': 'off',
        'legendAlign': 'left',
        'volumeLevel': 'medium',
        'scrollbar': true,
        'highlightStyle': 'bar',
        'imageFit': 'fit',
        'jumpAmount': 'letter',
        'dividers': true,
        'wrapLists': false,
        'autoTheme': 'off',
        'autoDayTheme': 'light',
        'autoNightTheme': 'dark',
        'artStyle': 'rounded',
        'rowDensity': 'normal',
        'textAlign': 'left',
        'favoriteMarker': 'star',
        'collectionIcons': 'original',
        'dimTimeout': 'off',
        'batteryStyle': 'icon',
        'dateFormat': 'dmy',
        'burnIn': false,
        'reduceMotion': false,
        'haptics': false,
        'selectionTextColor': 'default',
        'backgroundBlur': 'off',
        'countStyle': 'slash',
        'clockStyle': 'both',
        'clockSeconds': false,
        'idleAttract': 'off',
        'rememberGame': false,
        'overscan': 'off',
        'controllerLayout': 'xbox',
        'tapTargetSize': 'normal',
        'twentyFourHour': false,
        'fontSize': 'medium',
        'preferBox': true,
        'gameListVideo': false,
        'gameDetailsVideo': false,
        'quietVideo': false,
        'quickVideo': false,
        'dropShadow': true,
        // on by default: this is how the cards have always looked, and the
        // setting exists to trade that away for speed, not the other way round
        // on by default: one collection/game/row per swipe, like paging
        // through photos. Off gives back free-scrolling flicks
        'swipePaging': true,
        'logoTitles': false,
        'attractTitle': true,
        'favoritesOnTop': false,
        'delayedImage': false,
        'showAllGames': true,
        'startOnAllGames': true,
        'showRecents': true,
        'showFavorites': true,
        'collectionLogos': false,
    }

    property var values: {
        'cycleArt': null,
        'screenshotPreview': null,
        'displayMode': null,
        'cardsSize': null,
        'bgMusic': null,
        'navSounds': null,
        'colorTheme': null,
        'accentColor': null,
        'fontColor': null,
        'portraitMode': null,
        'rowStripes': null,
        'systemBadge': null,
        'solidPanels': null,
        'textWeight': null,
        'pageTransition': null,
        'slideSeconds': null,
        'slideSource': null,
        'cleanTitles': null,
        'regionBadge': null,
        'letterHeadings': null,
        'typeToJump': null,
        'longTitles': null,
        'idleScreen': null,
        'confirmLaunch': null,
        'marqueeSpeed': null,
        'articleStyle': null,
        'legendAlign': null,
        'volumeLevel': null,
        'scrollbar': null,
        'highlightStyle': null,
        'imageFit': null,
        'jumpAmount': null,
        'dividers': null,
        'wrapLists': null,
        'autoTheme': null,
        'autoDayTheme': null,
        'autoNightTheme': null,
        'artStyle': null,
        'rowDensity': null,
        'textAlign': null,
        'favoriteMarker': null,
        'collectionIcons': null,
        'dimTimeout': null,
        'batteryStyle': null,
        'dateFormat': null,
        'burnIn': null,
        'reduceMotion': null,
        'haptics': null,
        'selectionTextColor': null,
        'backgroundBlur': null,
        'countStyle': null,
        'clockStyle': null,
        'clockSeconds': null,
        'idleAttract': null,
        'rememberGame': null,
        'overscan': null,
        'controllerLayout': null,
        'tapTargetSize': null,
        'twentyFourHour': null,
        'fontSize': null,
        'preferBox': null,
        'gameListVideo': null,
        'gameDetailsVideo': null,
        'quietVideo': null,
        'quickVideo': null,
        'dropShadow': null,
        'swipePaging': null,
        'logoTitles': null,
        'attractTitle': null,
        'favoritesOnTop': null,
        'delayedImage': null,
        'showAllGames': null,
        'startOnAllGames': null,
        'showRecents': null,
        'showFavorites': null,
        'collectionLogos': null,
    }

    property var callbacks: {
        'cycleArt': [],
        'screenshotPreview': [],
        'displayMode': [],
        'cardsSize': [],
        'bgMusic': [],
        'navSounds': [],
        'colorTheme': [],
        'accentColor': [],
        'fontColor': [],
        'portraitMode': [],
        'rowStripes': [],
        'systemBadge': [],
        'solidPanels': [],
        'textWeight': [],
        'pageTransition': [],
        'slideSeconds': [],
        'slideSource': [],
        'cleanTitles': [],
        'regionBadge': [],
        'letterHeadings': [],
        'typeToJump': [],
        'longTitles': [],
        'idleScreen': [],
        'confirmLaunch': [],
        'marqueeSpeed': [],
        'articleStyle': [],
        'legendAlign': [],
        'volumeLevel': [],
        'scrollbar': [],
        'highlightStyle': [],
        'imageFit': [],
        'jumpAmount': [],
        'dividers': [],
        'wrapLists': [],
        'autoTheme': [],
        'autoDayTheme': [],
        'autoNightTheme': [],
        'artStyle': [],
        'rowDensity': [],
        'textAlign': [],
        'favoriteMarker': [],
        'collectionIcons': [],
        'dimTimeout': [],
        'batteryStyle': [],
        'dateFormat': [],
        'burnIn': [],
        'reduceMotion': [],
        'haptics': [],
        'selectionTextColor': [],
        'backgroundBlur': [],
        'countStyle': [],
        'clockStyle': [],
        'clockSeconds': [],
        'idleAttract': [],
        'rememberGame': [],
        'overscan': [],
        'controllerLayout': [],
        'tapTargetSize': [],
        'twentyFourHour': [],
        'fontSize': [],
        'preferBox': [],
        'gameListVideo': [],
        'gameDetailsVideo': [],
        'quietVideo': [],
        'quickVideo': [],
        'dropShadow': [],
        'swipePaging': [],
        'logoTitles': [],
        'attractTitle': [],
        'favoritesOnTop': [],
        'delayedImage': [],
        'showAllGames': [],
        'startOnAllGames': [],
        'showRecents': [],
        'showFavorites': [],
        'collectionLogos': [],
    }

    property var titles: {
        'displayMode': 'Display Mode',
        'cardsSize': 'Cards Size',
        'bgMusic': 'Background Music',
        'navSounds': 'Navigation Sounds',
        'colorTheme': 'Theme',
        'accentColor': 'Accent Color',
        'fontColor': 'Font Color',
        'portraitMode': 'Portrait Layout',
        'rowStripes': 'Alternating Row Shading',
        'systemBadge': 'System Badge',
        'solidPanels': 'Reduce Transparency',
        'textWeight': 'Text Weight',
        'pageTransition': 'Page Transitions',
        'slideSeconds': 'Slide Time',
        'slideSource': 'Slides From',
        'cleanTitles': 'Clean Titles',
        'regionBadge': 'Region Badge',
        'letterHeadings': 'Letter Headings',
        'typeToJump': 'Type to Jump',
        'longTitles': 'Long Titles',
        'idleScreen': 'Screensaver Style',
        'confirmLaunch': 'Confirm Before Launching',
        'marqueeSpeed': 'Marquee Speed',
        'articleStyle': 'Titles Starting with "The"',
        'legendAlign': 'Button Legend Position',
        'volumeLevel': 'Volume Level',
        'scrollbar': 'Scrollbar',
        'highlightStyle': 'Highlight Style',
        'imageFit': 'Artwork Fit',
        'jumpAmount': 'Shoulder Button Jump',
        'dividers': 'Divider Lines',
        'wrapLists': 'Wrap Around Lists',
        'autoTheme': 'Auto Light/Dark',
        'autoDayTheme': 'Daytime Theme',
        'autoNightTheme': 'Night Theme',
        'artStyle': 'Cover Art Style',
        'rowDensity': 'Row Density',
        'textAlign': 'List Text Alignment',
        'favoriteMarker': 'Favorite Marker',
        'collectionIcons': 'Collection Icons',
        'dimTimeout': 'Dim Screen When Idle',
        'batteryStyle': 'Battery',
        'dateFormat': 'Date Format',
        'burnIn': 'Burn-in Protection',
        'reduceMotion': 'Reduce Motion',
        'haptics': 'Tactile Feedback',
        'selectionTextColor': 'Selection Text Color',
        'backgroundBlur': 'Background Blur',
        'countStyle': 'Game Count',
        'clockStyle': 'Clock',
        'clockSeconds': 'Show Seconds',
        'idleAttract': 'Idle Screensaver',
        'rememberGame': 'Remember Last Game',
        'overscan': 'Overscan Margin',
        'controllerLayout': 'Controller Layout',
        'tapTargetSize': 'Tap Target Size',
        'twentyFourHour': 'Use 24-Hour Format',
        'fontSize': 'Font Size',
        'cycleArt': 'Cycle Art Types',
        'screenshotPreview': 'Cards Screenshot Preview',
        'preferBox': 'Prefer Box to Poster',
        'gameListVideo': 'Video on Game List',
        'gameDetailsVideo': 'Video on Game Details',
        'quietVideo': 'Silent Videos',
        'quickVideo': 'Shorter Video Delay',
        'dropShadow': 'Artwork Drop Shadow',
        'swipePaging': 'Swipe Paging',
        'logoTitles': 'Replace Game Names with Logos',
        'attractTitle': 'Game Title on Attract Mode',
        'favoritesOnTop': 'Favorites on Top',
        'delayedImage': 'Delayed Images',
        'showAllGames': 'Show All Games Collection',
        'startOnAllGames': 'Start on All Games',
        'showRecents': 'Show Last Played Collection',
        'showFavorites': 'Show Favorites Collection',
        'collectionLogos': 'Replace Collection Names with Logos',
    }
}
