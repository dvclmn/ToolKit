//
//  Model+Labeled.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/10/2025.
//

import CoreTools
import Foundation

/// A labelled value that can be wrapped in a display block or used as a numeric
/// component of a composite value such as a size.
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
    icon: IconLiteral? = nil,
    value: DisplayFragment?,
    separator: String = ": ",
    formatOverride: FloatDisplayFormat? = nil,
    styleOverride: AbbreviableLabel.Style? = nil,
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
    self.init(
      label,
      icon: nil,
      value: value,
      separator: separator,
      format: format
    )
  }

  /// Creates a labelled value with an icon for compatible view renderers.
  public init(
    _ label: String,
    icon: IconLiteral?,
    value: Any?,
    separator: String = ": ",
    format: FloatDisplayFormat? = nil,
  ) {
    self.init(
      label: AbbreviableLabel(label),
      icon: icon,
      value: DisplayFragment.make(from: value),
      separator: separator,
      formatOverride: format,
    )
  }
}

// MARK: - Rendering

extension Labeled {
  /// Renders the label and optional value separately for structured renderers.
  @_spi(Internal) public func renderedParts(
    using format: FloatDisplayFormat = .default,
    with labelStyle: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> (label: String, value: String?) {
    let parts = renderedAttributedParts(using: format, with: labelStyle, delimiter: delimiter)
    return (parts.label, parts.value.map { String($0.characters) })
  }

  /// Renders the label and optional value while preserving the value's attributes.
  @_spi(Internal) public func renderedAttributedParts(
    using format: FloatDisplayFormat = .default,
    with labelStyle: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> (label: String, value: AttributedString?) {
    (
      label: label.abbreviableLabelText(with: labelStyle),
      value: value?.renderAttributed(
        using: formatOverride ?? format,
        with: styleOverride ?? labelStyle,
        delimiter: delimiter,
      ),
    )
  }
}

extension Labeled {
  /// Renders the label, separator and value, or just the value with `.omitted`.
  package func render(
    using format: FloatDisplayFormat = .default,
    with labelStyle: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> String {
    String(renderAttributed(using: format, with: labelStyle, delimiter: delimiter).characters)
  }

  func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString {
    let parts = renderedAttributedParts(using: format, with: labelStyle, delimiter: delimiter)
    if labelStyle == .omitted {
      return parts.value ?? AttributedString()
    }
    var result = AttributedString(parts.label + separator)
    if let value = parts.value {
      result.append(value)
    }
    return result
  }
}
