# Display Strings

Compose debug-friendly text from small renderable blocks.

## Overview

``DisplayString`` is a lightweight tree for text output. Top-level
``DisplayBlock`` values handle labels, indentation, dividers, and plain text,
while ``FloatDisplayFormat`` controls numeric rendering.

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

Composite geometry values conform to ``FloatComponentsLabeled`` so they can
render as labelled numeric components. Use ``DisplayPresetRenderable`` for quick
preset-based output and ``FloatDisplayFormat`` when a call site needs explicit
control over decimal places, grouping, integer length, or sign display.

## Percentages

Use `value.displayString(.percent)` for a ratio. With an English locale, `0.5` renders as `50%`, `1.0` as `100%`, and `2.0` as `200%`. Foundation supplies the locale's number formatting and percent sign placement. The preset shows up to two fractional digits and omits trailing zeroes.

Pass a ``FloatDisplayFormat`` to `render(using:)` to choose the precision. For a canvas zoom label, pass the scale directly. Actual size has a scale of `1.0`, regardless of the permitted zoom range.

```swift
let scale = 1.123
scale.render(using: .percent(maxFractionDigits: 0))  // 112%
scale.render(using: .percent(maxFractionDigits: 1))  // 112.3%
scale.render(using: .percent(fractionDigits: 2...2)) // 112.30%
```

Use `value.toPercentString(within: range)` for progress through a range. For example, `15.0.toPercentString(within: 10...20)` displays `50%`. Here the bounds define 0% and 100%.

## Topics

### Building Output

- ``DisplayString``
- ``DisplayStringBuilder``
- ``DisplayBlock``
- ``DisplayFragment``
- ``DisplayFragmentRenderable``

### Blocks

- ``Labeled``
- ``Indented``
- ``IndentedLines``
- ``Divider``

### Numeric Formatting

- ``FloatDisplayFormat``
- ``FloatDisplayPreset``
- ``FloatFormattable``
- ``FloatComponentsLabeled``
- ``DisplayPresetRenderable``
- ``SignDisplay``
- ``AbbreviableLabel``
