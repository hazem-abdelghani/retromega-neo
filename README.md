![Retro Mega Neo](.meta/logo/Retro-Mega-Neo-Logo.png)
# Retro Mega Neo

A clean, fast [Pegasus](https://pegasus-frontend.org) theme for handhelds, desktops and TVs. It works with a
touchscreen, a mouse and keyboard, or a gamepad, and it has four ways to browse your library.

Retro Mega Neo is a fork of [plaidman's RetroMega Next](https://github.com/plaidman/retromega-next), which was
itself a from-scratch rewrite of [David Fumberger's RetroMega](https://github.com/djfumberger/retromega). This
fork adds new display modes, touch and mouse features, eleven color themes, platform reordering and a lot of
performance and stability work. Everything that changed is in [CHANGELOG.md](CHANGELOG.md).

---

## At a glance

- **Four display modes**, switched on the fly in Settings: List, Sidebar, Grid and Gallery
- **Touch, mouse, keyboard and gamepad** all work everywhere - swipe, scroll, click, press and hold, or use the buttons
- **Eleven themes** - Light, Dark, Black, High Contrast, Sapphire, Ruby, Emerald, Amethyst, Amber, Aquamarine and Diamond - plus an
  accent color of your choice
- **Made for small screens** - big touch targets on request, three font sizes, and options that trade looks for
  speed on slow devices
- **Nearly everything is configurable** from one Settings screen (only background music needs a file edit)

---

## Install

1. Download the latest release and extract it into your Pegasus
   [theme directory](http://pegasus-frontend.org/docs/user-guide/installing-themes), in a folder of its own. The
   folder name doesn't matter - Pegasus finds the theme through the `theme.cfg` inside it.
2. Pick **Retro Mega Neo** in Pegasus's settings menu.

### Artwork

The theme shows the box front, screenshot, wheel (logo) and video of each game when they are available. To get
them, scrape your library with one of these:

- the official Pegasus [guide](https://pegasus-frontend.org/docs/), or this
  [video guide](https://www.youtube.com/watch?v=fGWve7YYwGQ)
- [Skraper](https://www.skraper.net/), which makes scraping easier on a desktop

Games without artwork still work - they show their name.

### HowLongToBeat and RetroAchievements

The game details can also show playtime estimates and achievement totals. They
are optional `x-` metadata fields:

```
x-hltb-main: 35970      # seconds, main story
x-hltb-extra: 191423    # seconds, main + extras
x-hltb-100: 546640      # seconds, completionist
x-ra-count: 338         # achievements
x-ra-points: 2785       # points
```

Add them with your scraper or metadata tool. Missing fields simply leave the
line out.

---

## Browse your way

| Display mode | What you get |
|--------------|--------------|
| **List** | A collection carousel, then a single-column game list with a large art preview. The default. |
| **Sidebar** | A console sidebar built into the game list, instead of a separate collection screen. |
| **Grid** | A multi-column grid of box art, in three card sizes. |
| **Gallery** | A horizontal coverflow strip with the current game enlarged in the middle. |

Also available:

- **All Games, Last Played and Favorites** collections, each of which can be hidden, and favorites can be pinned to
  the top of every list
- **Remember Last Game** per collection, and **Idle Screensaver**, which starts attract mode or a box art slideshow by itself
- **Favorites only** with one tap on the star in the header, and **back to top** with a double tap on it
- **Search** games by name
- **Reorder your platforms** however you like, from Settings
- **Cycle a game's preview** through every scraped art type
- **Attract mode** - watch random game videos and launch straight from them
- **Game details** - description, metadata and full-size art
- **Background music** and navigation sounds

---

## Touch, mouse and gamepad

The theme is built to be used with whatever you have in your hands.

**Touch**
- **Swipe Paging** - a swipe moves one item at a time, like paging through photos; the Collection Screen follows
  your finger
- **Long-press a game** for a menu with Launch, Favorite and Details
- tap the page dots to jump to a collection; the header and footer buttons are tappable too, and **Tap Target
  Size** makes them smaller or bigger

**Mouse and keyboard**
- the wheel scrolls the game list and Settings without moving the selection, steps through collections on the
  Collection Screen, and moves one game at a time in Gallery; clicking a game selects it and clicking again launches it
- in Settings, the selection follows the mouse, and the arrows beside a choice step it back or forward
- right-click goes back, and the cursor turns into a hand over anything you can click

**Gamepad**
- full control with button legends for **Switch**, **Xbox** and **PlayStation** pads, matching the buttons you
  actually have

The full list of controls is in [CONTROLS.md](CONTROLS.md).

---

## Make it yours

| Setting | Choices |
|---------|---------|
| **Theme** | Light, Dark, Black (true black for OLED), High Contrast (black, white and yellow), the colored Sapphire, Ruby, Emerald, Amethyst, Amber, Aquamarine and Diamond (silver) |
| **Accent Color** | Default, Blue, Green, Orange, Red, Purple, Pink or Yellow |
| **Font Color** | Default, Contrast, Silver, Blue, Green, Orange, Red, Purple, Pink or Yellow |
| **Selection Text Color** and **Background Blur** | Recolor the selected row's text; blur the current game's art behind the list |
| **Clock** and **Game Count** | Hide or trim the date or time, and change how the game count reads |
| **Font Size** and **Cards Size** | Three sizes each |
| **Portrait Layout** | For screens held upright: list above the art |
| **Overscan Margin** | 2% to 8% empty edge, for TVs that crop the picture |
| **Replace names with logos** | For both games and collections |
| **Cover Art Style** | Rounded, Square or CRT |
| **Row Density**, **List Text Alignment**, **Favorite Marker**, **Collection Icons** | Compact or spacious rows, centered titles, a heart or star for favorites, one-color collection icons |
| **Screen** options | **Dim Screen When Idle**, **Burn-in Protection** and **Reduce Motion**, for OLED and slow devices |
| **Highlight Style**, **Divider Lines**, **Artwork Fit** | Mark the selected row as a bar, underline or stripe, hide the thin lines, and choose how art fills its space |
| **Marquee Speed**, **Titles Starting with "The"**, **Volume Level** | Title scroll speed, "Legend of Zelda, The" style titles, and sound loudness |
| **Button Legend Position**, **Scrollbar** | Footer buttons left, center or right; a position bar while scrolling |
| **Clean Titles**, **Region Badge**, **Text Weight**, **Letter Headings** | Hide (USA)-style tags, show a region label, lighter text, and A/B/C headings in the list |
| **System Badge**, **Alternating Row Shading**, **Reduce Transparency** | A platform label in mixed lists, faint row stripes, and solid instead of see-through panels |
| **Type to Jump**, **Page Transitions** | Press a letter on a keyboard to jump; slide, fade or no transition for panels |
| **Long Titles**, **Confirm Before Launching** | Scroll, cut or wrap long titles; ask before a game launches |
| **Wrap Around Lists**, **Shoulder Button Jump** | Loop past the ends of a list; jump 1, 5 or 10 games with L1/R1 |
| **Auto Light/Dark** | Pick a Daytime Theme and Night Theme; switches on a schedule |
| **Artwork shadow** | On or off |

Settings are grouped into tabs (Layout, Titles, Colors, Cards, Display, Controls, Media and Library), and every setting is explained in [SETTINGS.md](SETTINGS.md).

---

## Running on a slow device

On a handheld or an older device, these help most:

- turn off **Artwork Drop Shadow**, set **Cover Art Style** to Square and turn on **Reduce Motion**
- turn on **Delayed Images**
- keep video previews off (**Video on Game List**, **Video on Game Details**)
- use **List** or **Sidebar** rather than Grid or Gallery on very large libraries

The theme already loads artwork only at the size it is drawn, so even large scraped images cost little memory.

---

## Guides

| Guide | What is in it |
|-------|---------------|
| [CONTROLS.md](CONTROLS.md) | Every screen's controls for a pad, touch and mouse |
| [SETTINGS.md](SETTINGS.md) | Every setting: a table of choices and defaults at a glance, then each one explained in full |
| [CUSTOMIZATION.md](CUSTOMIZATION.md) | Adding music, trimming the details screen, editing colors and button labels |
| [DEVICES.md](DEVICES.md) | Adding a system, with its device art, icon and logo |
| [CHANGELOG.md](CHANGELOG.md) | What changed in each version |

---

## Credits
- Retro Mega Neo - new display modes, touch, mouse and color themes, and performance work:
    - [Hazem Abdelghani](https://github.com/hazem-abdelghani/retromega-neo)
- Retro Mega Next - the from-scratch rewrite that Retro Mega Neo is built on, with its features:
    - [plaidman](https://github.com/plaidman/retromega-next)
- Retro Mega - the original theme and design:
    - [DJFumberger](https://github.com/djfumberger/retromega)
- device images:
    - [pineapple.graphics](https://forums.launchbox-app.com/files/file/3889-photoreal-controller-vectors-by-pineapple-graphics/)
- collection images:
    - [Dan Patrick](https://forums.launchbox-app.com/files/file/3402-v2-platform-logos-professionally-redrawn-official-versions-new-bigbox-defaults/)


## License
[![CC-BY-NC-SA](https://i.creativecommons.org/l/by-nc-sa/4.0/88x31.png)](http://creativecommons.org/licenses/by-nc-sa/4.0/)

---

## Screenshots

![Collection screen](.meta/screenshots/collections.png)
![Sidebar mode](.meta/screenshots/sidebar.png)
![Grid mode](.meta/screenshots/grid.png)
![Gallery mode](.meta/screenshots/gallery.png)
![List mode](.meta/screenshots/list.png)
![Dark theme](.meta/screenshots/darkmode.png)
![Settings](.meta/screenshots/settings.png)
