# Color Game for iOS

The native iOS app of [Color Game](https://colorgame.egenesio.com), written in SwiftUI. Every board hides one tile that's slightly lighter than the rest: find it before the 60 seconds run out.

The web game lives in [egenesi0/color-game](https://github.com/egenesi0/color-game); the Android app wraps it with Capacitor in [egenesi0/color-game-mobile](https://github.com/egenesi0/color-game-mobile). This app ships under the same bundle ID, `com.egenesio.colorgame`.

## Status

| Milestone | What | State |
| --- | --- | --- |
| M0 | `ColorEngine`: the game rules in Swift (boards, timer, scoring, stats, colorblind mode), with tests | done |
| M1 | App skeleton (home, play, game over, settings), CI screenshots, TestFlight | done |
| M2 | Look and feel: accent colours, themes, sounds, animations, Liquid Glass icon | done |
| M3 | Languages (en, it, fr, de, es, ja) | in progress |
| M4 | App Store release | |

## ColorEngine

A Swift package with no UIKit or SwiftUI, so it builds and tests on Linux too.

| File | What |
| --- | --- |
| `Board.swift` | grid sizes and colour gap per level, board generation (`generateLevel` in `js/script.js`) |
| `Game.swift` | one game: 60 seconds, +1 second per right tap, a wrong tap ends it |
| `Stats.swift` | best, games played, average |
| `Colorblind.swift` | the odd tile differs only in OKLab lightness (`native/colorblind.js` in color-game-mobile) |
| `Tones.swift` | the sounds, synthesised as WAV data (`native/sounds.js` in color-game-mobile) |
| `Random.swift` | a seedable generator for tests and screenshots |

## Development

No Mac needed for the engine: install the [Swift toolchain](https://www.swift.org/install/linux/) (6.2 or later) and run

```bash
swift test
```

The app needs Xcode 26 and [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
brew install xcodegen
cd App && xcodegen && open ColorGame.xcodeproj
```

## App icon

`App/Resources/AppIcon.icon` is an Icon Composer document: `icon.json` plus one SVG for the odd tile and one for the other eight. The system adds the glass, highlights and shadows and makes the dark, clear and tinted styles, so the SVGs stay flat. The App workflow renders every style into the **screenshots** artifact (`icon-*.png`).

## Languages

The texts are in `App/Resources/Localizable.xcstrings`: English is the key, with Italian, French, German, Spanish and Japanese next to it. The App workflow fails if a text in the code has no translation, or if the catalog has one the app no longer uses (`scripts/strings.sh`). iOS keeps the language per app, so Settings › Language opens the app's page in the Settings app.

## CI

| Workflow | When | What |
| --- | --- | --- |
| Engine | push to main, PRs | `swift test` on Linux and macOS |
| App | push to main, PRs | Simulator build and screenshots (artifact **screenshots**) |
| TestFlight | by hand | signed App Store build uploaded to TestFlight |

TestFlight needs the repository secrets `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_P8` (an App Store Connect API key with the Admin role).

## Credits

[Claude](https://claude.ai), Anthropic's AI assistant, is used to assist in the development of this project.
