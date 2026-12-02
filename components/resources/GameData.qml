import QtQuick 2.15

Item {
    // Pegasus exposes each `x-foo:` metadata line as game.extra.foo, and the
    // value is a QStringList, so read the first entry.
    function extraValue(game, key) {
        if (!game || !game.extra) return '';
        const value = game.extra[key];
        if (value === undefined || value === null) return '';
        if (typeof value === 'object') return value.length > 0 ? String(value[0]) : '';
        return String(value);
    }

    function playtimeText(seconds) {
        const hours = Number(seconds) / 3600;
        if (!isFinite(hours) || hours <= 0) return '';
        if (hours < 1) return '<1h';
        if (hours < 10) return String(Math.round(hours * 10) / 10).replace(/\.0$/, '') + 'h';
        return Math.round(hours) + 'h';
    }

    property string hltbText: {
        if (!currentGame) return '';

        const main = extraValue(currentGame, 'hltb-main');
        const extra = extraValue(currentGame, 'hltb-extra');
        const complete = extraValue(currentGame, 'hltb-100');
        const parts = [];

        if (main !== '') parts.push(playtimeText(main) + ' story');
        if (extra !== '') parts.push(playtimeText(extra) + ' +extra');
        if (complete !== '') parts.push(playtimeText(complete) + ' 100%');

        return parts.length > 0 ? 'HLTB ' + parts.join(' · ') : '';
    }

    property string raText: {
        if (!currentGame) return '';

        const count = Number(extraValue(currentGame, 'ra-count'));
        const points = Number(extraValue(currentGame, 'ra-points'));

        if (!isFinite(count) || count <= 0) return '';

        let text = 'RA ' + count + (count === 1 ? ' achievement' : ' achievements');
        if (isFinite(points) && points > 0) text += ' · ' + points + ' pts';
        return text;
    }

    property string genreText: {
        if (!currentGame) return '';
        if (!currentGame.genreList || currentGame.genreList.length === 0) { return ''; }

        const genre = currentGame.genreList[0] ?? '';
        const split = genre.split(',');

        // '' rather than null: this is a `property string`, so null would
        // be coerced anyway, and every other branch here returns ''
        if (split[0].length === 0) { return ''; }

        return split[0];
    }

    property string releaseDateText: {
        if (!currentGame) return '';
        if (!currentGame.releaseYear) return '';

        return 'Released ' + currentGame.releaseYear;
    }

    property string playersText: {
        if (!currentGame) return '';
        if (currentGame.players === 1) return '1 player';

        return currentGame.players + ' players';
    }

    property var ratingText: {
        if (!currentGame) return '';
        if (currentGame.rating === 0) return '';

        let stars = [];
        const rating = Math.round(currentGame.rating * 500) / 100;

        for (let i = 0; i < 5; i++) {
            if (rating - i <= 0) {
                stars.push(glyphs.emptyStar);
            } else if (rating - i < 1) {
                stars.push(glyphs.halfStar);
            } else {
                stars.push(glyphs.fullStar);
            }
        }

        return stars.join(' ');
    }

    property string developedByText: {
        if (!currentGame) return '';

        if (currentGame.developer) {
            return 'Dev\'d by ' + currentGame.developer;
        }

        if (currentGame.publisher) {
            return 'Pub\'d by ' + currentGame.publisher;
        }

        return '';
    }
}
