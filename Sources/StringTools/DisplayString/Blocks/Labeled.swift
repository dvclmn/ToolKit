//
//  Model+Labeled.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/10/2025.
//

import CoreTools

/// A labelled value that can be wrapped in a display block or used as a numeric
/// component of ``FloatComponentsLabeled``.
///
/// Its separator applies within the pair, as in `"Width: 260"` or `"W 260"`.
/// The composite renderer supplies the delimiter between its rendered components.
public struct Labeled: Sendable {

  /// The label that identifies the value.
  public let label: AbbreviableLabel

  /// An optional icon for view renderers. Plain-text output uses the label text.
  public let icon: IconLiteral?

  /// A preferred visual presentation for renderers that support label display.
  public internal(set) var labelDisplayOverride: LabelDisplay?

  /// The label displayed before the value.
  @available(*, deprecated, renamed: "label")
  public var key: AbbreviableLabel { label }

  /// The optional value displayed after the label.
  public let value: DisplayFragment?

  /// Separator between the label text and the value. Defaults to `": "`.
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
    icon: IconLiteral? = nil,
  ) {
    self.label = label
    self.icon = icon
    self.labelDisplayOverride = nil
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
    self.init(
      label: key,
      value: value,
      separator: separator,
      formatOverride: formatOverride,
      styleOverride: styleOverride,
    )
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
    self.init(label, value: value, icon: nil, separator: separator, format: format)
  }

  /// Creates a labelled value with an icon for compatible view renderers.
  public init(
    _ label: String,
    value: Any?,
    icon: IconLiteral?,
    separator: String = ": ",
    format: FloatDisplayFormat? = nil,
  ) {
    self.init(
      label: AbbreviableLabel(label),
      value: DisplayFragment.make(from: value),
      separator: separator,
      formatOverride: format,
      icon: icon,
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

  /// Renders `"<label><separator><value>"`, e.g. `"W 260"`.
  package func render(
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
