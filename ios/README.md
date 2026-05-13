# Overlord Prototype (iOS / SwiftUI)

Native SwiftUI port of the Live Notes / glasses metaball prototype. Lives alongside the React/Vite web prototype at the workspace root.

## Requirements

- macOS with Xcode 15+ (iOS 17.0 deployment target).
- Optional: [XcodeGen](https://github.com/yonaskolb/XcodeGen) for one-shot project generation.

## Build & run

### Recommended: XcodeGen

```sh
brew install xcodegen        # one-time
cd ios
xcodegen                     # regenerates OverlordPrototype.xcodeproj from project.yml
open OverlordPrototype.xcodeproj
```

In Xcode: pick an iPhone simulator (e.g. iPhone 16 Pro) and hit Run.

### Manual fallback (no XcodeGen)

1. Open Xcode > File > New > Project > iOS > App.
2. Product Name: `OverlordPrototype`. Interface: SwiftUI. Language: Swift. Storage: None. Tests: off.
3. Save it inside `ios/`, replacing the auto-created `OverlordPrototype/` if Xcode made one.
4. Delete Xcode's stub `ContentView.swift` and `OverlordPrototypeApp.swift`.
5. Drag every file under `ios/OverlordPrototype/` (including the `Components/` folder and `Assets.xcassets`) into the Xcode project, choosing "Create groups".
6. In the target settings: Deployment Target = iOS 17.0; Status bar style = hidden.
7. Run.

## Tuning

The prototype exposes a debug overlay (DEBUG builds only) with two sliders that mirror the web version:

- **Bounce** -- feeds into the spring response/damping in `HeaderMetaballView`.
- **Goo** -- scales the metaball blur radius and alpha-threshold cutoff in `HeaderMetaballView`.

The geometry constants in `HeaderMetaballView.swift` (`pillHeight = 44`, `finalPillWidth = 256`, `circleRadius = 22`, `finalGap = 10`) match the Figma `5:5680` spec at native scale.
