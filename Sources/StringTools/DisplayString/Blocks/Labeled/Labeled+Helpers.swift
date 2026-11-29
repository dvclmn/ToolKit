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
    with inheritedLabelStyle: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> (label: String, value: String?) {
    let parts = renderedAttributedParts(using: format, with: inheritedLabelStyle, delimiter: delimiter)
    return (parts.label, parts.value.map { String($0.characters) })
  }

  /// Returns the outer label in the supplied style, even when hidden, and preserves the value's attributes.
  /// The outer label uses the inherited style. The value receives
  /// `componentLabelStyleOverride` when set, or inherits the same style.
  @_spi(Internal) public func renderedAttributedParts(
    using format: FloatDisplayFormat = .default,
    with inheritedLabelStyle: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> (label: String, value: AttributedString?) {
    (
      label: label.abbreviableLabelText(with: inheritedLabelStyle),
      value: value?.renderAttributed(
        using: formatOverride ?? format,
        with: componentLabelStyleOverride ?? inheritedLabelStyle,
        delimiter: delimiter,
      ),
    )
  }
}

extension Labeled {
  /// Renders the label, separator and value, or just the value when the label is hidden.
  func render(
    using format: FloatDisplayFormat = .default,
    with inheritedLabelStyle: AbbreviableLabel.Style,
    delimiter: String = ", ",
  ) -> String {
    String(renderAttributed(using: format, with: inheritedLabelStyle, delimiter: delimiter).characters)
  }

  func renderAttributed(
    using format: FloatDisplayFormat,
    with inheritedLabelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString {
    let parts = renderedAttributedParts(using: format, with: inheritedLabelStyle, delimiter: delimiter)
    if labelIsHidden || inheritedLabelStyle == .omitted {
      return parts.value ?? AttributedString()
    }
    var result = AttributedString(parts.label + separator)
    if let value = parts.value {
      result.append(value)
    }
    return result
  }
}
