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
```

For the size in this example, an English locale produces `Size: Width: 120.0, Height: 80.0`. The outer pair owns `Size: `, the size joins its two components with `, `, and each component owns its own label and pair separator.

Use the property for the standard preset, the preset method for common presentations, or the detailed overload to specify numeric precision, component labels and the delimiter between components.

```swift
let size = CGSize(width: 120, height: 80)
size.displayString
size.displayString(.concise)
size.displayString(using: .init(decimalPlaces: 1), labels: .abbreviated, delimiter: " × ")
// W: 120.0 × H: 80.0 in an English locale
```

Pass `labels: .omitted` to render just the component values. The delimiter still joins the components, so use `" x "` for spaced dimensions or `"x"` for compact dimensions. A surrounding ``Labeled`` can supply a title for the result.

```swift
let dimensions = size.displayString(using: .fromPreset(.concise), labels: .omitted, delimiter: " x ")
let output = DisplayString {
  Labeled("Dimensions", value: dimensions, separator: " ")
}
// Dimensions 120 x 80 in an English locale
```

`CGSize.attributedDisplayString(using:labels:delimiter:)` takes the same options and marks the inserted delimiter with ``DisplayRole/componentDelimiter``. Pass the attributed result to ``Labeled`` to give a view renderer access to the role. A plain-text renderer uses the characters of the same value.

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
- ``IndentedLines``
- ``Divider``

### Numeric Formatting

- ``FloatDisplayFormat``
- ``FloatDisplayPreset``
- ``FloatFormattable``
- ``DisplayPresetRenderable``
- ``SignDisplay``
- ``AbbreviableLabel``
