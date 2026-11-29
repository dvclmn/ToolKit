//
//  Labeled+Helpers.swift
//  ToolKit
//
//  Created by Dave Coleman on 29/11/2026.
//

import Foundation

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
  /// Renders the label, separator and value, or just the value when the label is hidden.
  func render(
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
    if labelIsHidden || labelStyle == .omitted {
      return parts.value ?? AttributedString()
    }
    var result = AttributedString(parts.label + separator)
    if let value = parts.value {
      result.append(value)
    }
    return result
  }
}
