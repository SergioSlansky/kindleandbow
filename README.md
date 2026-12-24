<p align="center">
  <img src="docs/images/social-hero.jpg" alt="Silver + Pine — Make room for the magic. A vintage letterpress Christmas card." width="100%">
</p>

<h1 align="center">Silver + Pine</h1>

<p align="center"><strong>More giving. Less guessing.</strong></p>
<p align="center">A little Christmas gift planner for Mac.</p>
<p align="center">
  <a href="https://github.com/SergioSlansky/kindleandbow/releases/download/v1.9.3/Silver-and-Pine-1.9.3.dmg"><strong>Download for macOS</strong></a> ·
  <a href="#a-little-joy-in-the-details">Explore the app</a> ·
  <a href="#for-developers">Source &amp; credits</a>
</p>
<p align="center">macOS 14+ · Apple Silicon &amp; Intel · Free to download</p>

---

## Make room for the magic.

The tree is lit. There's a roll of wrapping paper on the dining table, a ribbon that never quite unknots, and a little pile of presents waiting to be wrapped.

Then comes that familiar December question: *What did I get for everyone?*

Gift giving should be about the people we love — finding something that makes them smile, keeping a surprise secret, and enjoying the anticipation. Not searching through old receipts, shopping carts, and scattered notes.

Silver + Pine is a quiet place for all of it. One list for the people you're celebrating, the gifts you've dreamed up, the gifts you've bought, and what you have left to spend. So when Christmas morning arrives, you can put the list away and be present.

## A little joy in the details

### Keep everyone close

Start with the people on your list. Add a budget, jot down thoughtful gift ideas, and see at a glance who's ready for Christmas and who still needs a little attention.

### Spend with intention

Give generously without losing track. Record what each gift costs, see how much you've actually spent, and keep an eye on each person's budget and your holiday total.

### A little help from Santa

Some presents come from a particularly special someone. Mark Santa gifts separately, so you can keep their magic organized alongside the rest of your list.

### The last gift is worth celebrating

Mark a gift bought, watch the list come together, and when a person's gifts are all ready, enjoy a small vintage snow-globe celebration.

<p align="center">
  <img src="Resources/WinterGlobe.png" alt="A vintage Christmas snow globe with a ribbon-wrapped red gift and evergreen trees." width="340">
</p>

## Made for the feeling of Christmas

Inspired by the warmth of mid-century holiday stationery, Silver + Pine brings pine-green leather, soft cream paper, heirloom-style illustrations, and expressive Fraunces typography to a native Mac app. Gentle motion and tactile details make checking a task off feel a little more like tying the final ribbon.

Your list stays on your Mac. No account, no backend, and no cloud sync — just you and your plans for the season.

---

## Install Silver + Pine

A little more magic is just a download away. No developer tools required.

### [Download Silver + Pine v1.9.3 for macOS](https://github.com/SergioSlansky/kindleandbow/releases/download/v1.9.3/Silver-and-Pine-1.9.3.dmg)

**Requires:** macOS 14 Sonoma or later. One universal installer for Apple Silicon and Intel Macs.

1. Download the DMG using the link above.
2. Open the downloaded disk image.
3. Drag **Silver + Pine.app** into your **Applications** folder.
4. Open Silver + Pine from Applications and start your list.

> **Early release:** This app is ad hoc signed, but not yet notarized by Apple. macOS may warn about or block it on first launch. You can also build the app locally from source using the instructions below.

[View release notes and checksum](https://github.com/SergioSlansky/kindleandbow/releases/latest)

## For developers

Silver + Pine is built in SwiftUI, with a Metal-rendered paper texture and bundled artwork and typography.

### Build from source

You'll need macOS 14 or later and the Xcode Command Line Tools. If the tools aren't installed, run:

```sh
xcode-select --install
```

Then clone the repository, build, and open the app:

```sh
git clone https://github.com/SergioSlansky/kindleandbow.git
cd kindleandbow
./scripts/build.sh
open "build/Silver + Pine.app"
```

The build uses your installed macOS SDK and creates an app for your Mac's architecture. If you have multiple SDKs installed, set `SDKROOT` to the path of a compatible SDK before building. The locally built app is ad hoc signed and not notarized.

### Tests

Run the model tests with:

```sh
./scripts/test.sh
```

The tests cover cost parsing, budget arithmetic, completion, Santa gift tracking, duplicate detection, and backward-compatible data decoding.

| Directory | Purpose |
| --- | --- |
| `Sources/` | SwiftUI views, data models, animations, and rendering |
| `Resources/` | Fonts, illustrations, icons, shaders, and licenses |
| `Tests/` | Model and money tests |
| `scripts/` | Build and test scripts |
| `docs/images/` | Marketing images |

### Credits & licensing

- Application code: [MIT License](LICENSE).
- Fraunces: [SIL Open Font License 1.1](Resources/OFL-Fraunces.txt).
- Paper texture: adapted from [Paper Shaders](https://github.com/paper-design/shaders) under [Apache 2.0](Resources/PaperShaders-LICENSE.txt); [adaptation notice](Resources/PaperShaders-NOTICE.txt).
- Seasonal illustrations and social preview artwork were generated for this project.

---

<p align="center"><em>Here's to thoughtful gifts, quiet moments, and a little more magic.</em></p>
