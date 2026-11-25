//
//  Model+Labeled.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/10/2025.
//

import AppKit

/// A label-and-value pair.
///
/// `Labeled` can be used as a standalone ``DisplayBlock`` such as
/// `"Dimensions: 260 x 410"`, or as an individual component inside
/// ``FloatComponentsLabeled`` such as `"W 260"`.
///
/// Separator ownership:
/// - The separator between this label and its value (`separator`, default `" "`) lives here.
/// - The separator between a top-level block label and its content (e.g. `": "`) is supplied
///   by the `DisplayBlock` rendering layer.
/// - the delimiter between labelled numeric components (e.g. `" x "`) lives on `FloatComponentsLabeled`.

// TODO: An alternate doc comment, need to compare and choose
/// A labelled value and the separator used between its label and value.
///
/// A Labeled value can be wrapped in a display block or represent one numeric
/// component of a composite value. Its separator applies within the pair.
///  The composite renderer supplies the delimiter between its rendered components.
public struct Labeled: Sendable {

  /// The label displayed before the value.
  public let label: AbbreviableLabel

  /// The label displayed before the value.
  @available(*, deprecated, renamed: "label")
  public var key: AbbreviableLabel { label }

  /// The optional value displayed after the label.
  public let value: DisplayFragment?

  /// Separator between the label text and the value,
  /// e.g. the space in `W 260`. Defaults to `" "`.
  public let separator: String

  /// Per-item float format override. Inherits from context when `nil`.
  public let formatOverride: FloatDisplayFormat?
  public var styleOverride: AbbreviableLabel.Style?

  init(
    label: AbbreviableLabel,
    value: DisplayFragment?,
    separator: String = ": ",
    formatOverride: FloatDisplayFormat? = nil,
    styleOverride: AbbreviableLabel.Style? = nil,
  ) {
    self.label = label
    self.separator = separator
    self.value = value
    self.formatOverride = formatOverride
    self.styleOverride = styleOverride
  }

  @available(*, deprecated, renamed: "init(label:value:separator:formatOverride:styleOverride:)")
  init(
    key: AbbreviableLabel,
    value: DisplayFragment?,
    separator: String = ": ",
    formatOverride: FloatDisplayFormat? = nil,
    styleOverride: AbbreviableLabel.Style? = nil,
  ) {
    self.label = key
    self.separator = separator
    self.value = value
    self.formatOverride = formatOverride
    self.styleOverride = styleOverride
  }
}

// MARK: - Convenience initialisers

extension Labeled {

  /// Creates a labelled value from a label string and optional value.
  public init(
    _ label: String,
    value: Any?,
    separator: String = ": ",
    format: FloatDisplayFormat? = nil,
  ) {
    self.init(
      label: AbbreviableLabel(label),
      value: DisplayFragment.make(from: value),
      separator: separator,
      formatOverride: format,
    )
  }
}

// MARK: - Rendering

/// SPI rendering helpers for consumers that need the individual label/value
/// pieces without exposing them as ordinary public API.
extension Labeled {

  /// Renders the label text only (no value or separator).
  @_spi(Internal) public func labelPart(with style: AbbreviableLabel.Style) -> String {
    label.abbreviableLabelText(with: style)
  }

  /// Renders the value only.
  @_spi(Internal) public static func valuePart(
    for label: Self,
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String = ", ",
  ) -> String? {
    return label.value?.render(
      using: format,
      with: labelStyle,
      delimiter: delimiter,
    )
  }
}

extension Labeled {

  // I THINK THIS SHOULD BE NAMED RENDER
  /// Renders `"<label><separator><value>"`, e.g. `"W 260"`.
  package func toString(
    using format: FloatDisplayFormat = .default,
    with labelStyle: AbbreviableLabel.Style = .standard,
  ) -> String {
    let effectiveFormat = formatOverride ?? format
    let effectiveStyle = styleOverride ?? labelStyle

    let label: String = labelPart(with: labelStyle)
    let sep: String = separator.stringValue
    
    let value: String? = Self.valuePart(
      for: self,
      using: effectiveFormat,
      with: effectiveStyle,
    )

    let result = [label, sep, value].compactMap { $0 }.joined()
    return result
  }
}
