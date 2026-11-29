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

  /// Whether renderers should hide the label and icon while retaining their metadata.
  @_spi(Internal) public internal(set) var labelIsHidden = false

  /// The label displayed before the value.
  @available(*, deprecated, renamed: "label")
  public var key: AbbreviableLabel { label }

  /// The optional value displayed after the label.
  public let value: DisplayFragment?

  /// Separator between the label text and the value. Defaults to `": "`.
  public let separator: String

  /// Per-item float format override. Inherits from context when `nil`.
  public let formatOverride: FloatDisplayFormat?

  /// The label style inherited by components inside the value. The enclosing renderer styles the outer label.
  public var componentLabelStyleOverride: AbbreviableLabel.Style?

  init(
    label: AbbreviableLabel,
    icon: IconLiteral? = nil,
    value: DisplayFragment?,
    separator: String = ": ",
    formatOverride: FloatDisplayFormat? = nil,
    componentLabelStyleOverride: AbbreviableLabel.Style? = nil,
  ) {
    self.label = label
    self.icon = icon
    self.labelDisplayOverride = nil
    self.separator = separator
    self.value = value
    self.formatOverride = formatOverride
    self.componentLabelStyleOverride = componentLabelStyleOverride
  }
}

// MARK: - Convenience initialisers

extension Labeled {

  /// Creates a labelled value. Passing `nil` renders the text `"nil"`.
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
