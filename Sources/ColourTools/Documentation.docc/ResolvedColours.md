# Resolved colours for drawing

Use ``ResolvedSRGBColour`` when a macOS drawing recipe needs a concrete RGBA snapshot, component-based equality and AppKit or Core Graphics output. This value was extracted from ViewKit’s QuickSlider so other renderers can use it without depending on BaseUI.

```swift
import ColourTools

let ink = ResolvedSRGBColour(red: 0.2, green: 0.4, blue: 0.8)
let translucentInk = ink.withAlpha(0.35)
let appKitColour = translucentInk.nsColour
let coreGraphicsColour = translucentInk.cgColour
```

## Choosing a colour model

Prefer ``RGBColour`` for serialisable model data, palette identity, editing and ColourTools’ existing conversion protocols. Prefer ``ResolvedSRGBColour`` for an identity-free rendering snapshot. It deliberately preserves the former slider value’s initialisers, exact `0.5` grey preset and clamped HSB input semantics; `HSVColour` instead wraps hue, and `RGBColour.grey` is a named web-colour preset.

The resolved value is `Equatable` and `Sendable`. Its initialisers clamp component values, but its public mutable properties do not enforce that range after construction. It is intended for ordinary finite, standard-range colour components, not extended-range or HDR storage.

## Framework resolution

The `Color` initialiser bridges through `NSColor`; it does not accept or resolve against a SwiftUI environment. Recreate snapshots when the relevant appearance changes. The `NSColor` initialiser requires a colour that supports conversion to RGB; pattern colours are not supported. The existing calibrated AppKit output and sRGB Core Graphics output are retained by this extraction.
