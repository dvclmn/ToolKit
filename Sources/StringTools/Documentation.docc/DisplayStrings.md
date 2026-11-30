# Display Strings

Compose debug-friendly text from small renderable blocks.

## Overview

``DisplayString`` joins top-level blocks with its line separator. A ``Labeled`` pairs one label with one value. That value can itself contain labelled components.

```swift
let output = DisplayString(format: .init(decimalPlaces: 1)) {
  Labeled("Size", value: CGSize(width: 120, height: 80))
  Indented("State") {
    Labeled("Enabled", value: true.displayAs(.yesNo))
    Divider()
  }
}

let text = output.text
let blocks = output.renderedBlocks // Two strings. The indented section occupies one entry.
```

For the size in this example, an English locale produces `Size: Width: 120.0, Height: 80.0`. The outer pair owns `Size: `, the size joins its two components with `, `, and each component owns its own label and pair separator.

## Formatting component values

Use the property for the standard preset, the preset method for common presentations, or the detailed overload to specify numeric precision, component labels and the delimiter between components.

```swift
let size = CGSize(width: 120, height: 80)
size.displayString
size.displayString(.concise)
size.displayString(using: .init(decimalPlaces: 1), componentLabels: .abbreviated, delimiter: " × ")
// W: 120.0 × H: 80.0 in an English locale
```

Pass `componentLabels: .omitted` to render just the component values. The delimiter still joins the components, so use `" x "` for spaced dimensions or `"x"` for compact dimensions. A surrounding ``Labeled`` can supply a title for the result.

```swift
let dimensions = size.attributedDisplayString(using: .fromPreset(.concise), componentLabels: .omitted, delimiter: " x ")
let output = DisplayString {
  Labeled("Dimensions", value: dimensions, separator: " ")
}
// Dimensions 120 x 80 in an English locale
```

The attributed size marks the inserted delimiter, including any surrounding spaces, with ``DisplayRole/componentDelimiter``. A renderer can inspect `run[DisplayRoleAttribute.self]` to style that run even if the same characters occur in a label or number. Passing the attributed value into ``Labeled`` preserves the runs for a structured renderer such as ViewKit’s InfoBar. Reading ``DisplayString/text`` gives the plain characters.

Pass the size itself as the value when it should inherit the surrounding numeric format. Passing a formatted `String` or `AttributedString` fixes the digits, component labels and delimiter at the point of formatting.

## Choosing which labels to show

``Labeled/componentLabelStyle(_:)`` controls the labels *inside* a pair’s value. For example, `Labeled("Dimensions", value: size).componentLabelStyle(.omitted)` keeps the outer “Dimensions” label and renders the width and height as numbers. To hide “Dimensions” and its separator, apply ``Labeled/labelsHidden()``. A structured renderer can still read the outer label for accessibility.

Use ``DisplayGroup`` to give several blocks a common label presentation. The builder inserts each child at the group’s position. A group adds no output block or separator of its own.

```swift
let output = DisplayString {
  DisplayGroup {
    Labeled("Zoom", icon: .symbol("magnifyingglass"), value: "75%")
    Labeled("Layers", value: 3).labelDisplay(.titleOnly)
  }
  .labelDisplay(.iconOnly)
}
```

A view renderer can use the group’s icon-only preference for Zoom. Layers keeps its explicit title-only preference. Both labels appear in plain text. Group defaults also reach labelled blocks inside ``Indented``, and a preference set by an inner group takes precedence. Applying ``DisplayGroup/labelsHidden()`` hides every descendant block’s outer label, including those with their own display preference.

## Percentages

Use `value.displayString(.percent)` for a ratio. With an English locale, `0.5` renders as `50%`, `1.0` as `100%`, and `2.0` as `200%`. Foundation supplies the locale's number formatting and percent sign placement. The preset shows up to two fractional digits and omits trailing zeroes.

Pass a ``FloatDisplayFormat`` to `displayString(using:)` to choose the precision. For a canvas zoom label, pass the scale directly. Actual size has a scale of `1.0`, regardless of the permitted zoom range.

```swift
let scale = 1.123
scale.displayString(using: .percent(maxFractionDigits: 0))  // 112%
scale.displayString(using: .percent(maxFractionDigits: 1))  // 112.3%
scale.displayString(using: .percent(fractionDigits: 2...2)) // 112.30%
```

Use `value.toPercentString(within: range)` for progress through a range. For example, `15.0.toPercentString(within: 10...20)` displays `50%`. Here the bounds define 0% and 100%.

## Topics

### Building Output

- ``DisplayString``
- ``DisplayStringBuilder``
- ``DisplayBlock``
- ``DisplayFragment``

### Blocks

- ``Labeled``
- ``Indented``
- ``DisplayGroup``
- ``Divider``

### Attributed Output

- ``DisplayRole``
- ``DisplayRoleAttribute``

### Numeric Formatting

- ``FloatDisplayFormat``
- ``FloatDisplayPreset``
- ``FloatFormattable``
- ``DisplayPresetRenderable``
- ``SignDisplay``
- ``AbbreviableLabel``
