# Silver + Pine

A native macOS Christmas gift planner, formerly Kindle and Bow. Keep track of the people on your list, gifts to buy, Santa gifts, and holiday spending.

## Features

- Add and manage recipients, with optional individual budgets.
- Track gifts as bought or need to buy, including their costs and Santa classification.
- See each recipient's progress, spending, and budget, with totals in the sidebar.
- Celebrate completed lists with a vintage snow-globe animation.
- Enjoy a pine-green rail, cream paper texture, and Fraunces typography.

Gift lists are stored locally using macOS UserDefaults. No backend or account is required; the app does not sync across devices. The source repository contains no personal gift lists.

## Build and run

Requires macOS 14 or later and the Xcode Command Line Tools (install with `xcode-select --install` if needed). No external package installation is required.

```sh
./scripts/build.sh
open "build/Silver + Pine.app"
```

The build uses the installed macOS SDK and creates an app for the current Mac's architecture. If multiple SDKs are installed, set `SDKROOT` to the path of a compatible SDK before running the scripts. The app is ad hoc signed for local use, not notarized for distribution.

## Tests

```sh
./scripts/test.sh
```

The tests exercise budget arithmetic, cost parsing, Santa gifts, completion, duplicate detection and backward-compatible data decoding.

## Project structure

- `Sources/` — SwiftUI app, data models, visual components, animations and Metal rendering.
- `Resources/` — bundled typography, artwork, app icon, shader and third-party license notices.
- `Tests/` — data-model and money tests.
- `scripts/` — repeatable build and test scripts.

## Credits and licensing

The original application code is covered by the repository's MIT license. Fraunces is distributed under the SIL Open Font License 1.1 (see `Resources/OFL-Fraunces.txt`). The adapted paper texture shader is based on [Paper Shaders](https://github.com/paper-design/shaders), licensed under Apache 2.0; its license and adaptation notice are included in `Resources/`. The celebratory artwork was generated for the project.
