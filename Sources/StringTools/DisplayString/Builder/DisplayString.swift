//
//  Model+DisplayString.swift
//  ToolKit
//
//  Created by Dave Coleman on 2/10/2025.
//

/// A collection of display blocks and the defaults used to render them as plain text.
public struct DisplayString {

  private let blocks: [DisplayBlock]

  /// Separator inserted between each top-level block. Defaults to `"\n"`.
  private let lineSeparator: String

  /// How individual float values are formatted.
  private let format: FloatDisplayFormat

  /// How block-level labels are displayed. Separated from `format`
  /// because label styling is a presentation concern, not a float-formatting concern.
  private let labelStyle: AbbreviableLabel.Style

  /// Creates a display string from existing blocks, preserving their order and boundaries.
  public init(
    _ blocks: [DisplayBlock],
    separator: String,
    format: FloatDisplayFormat,
    labelStyle: AbbreviableLabel.Style,
  ) {
    self.blocks = blocks
    self.lineSeparator = separator
    self.format = format
    self.labelStyle = labelStyle
  }
}

extension DisplayString {

  /// Creates a display string with a result-builder body.
  public init(
    _ separator: String = "\n",
    format: FloatDisplayFormat = .default,
    labelStyle: AbbreviableLabel.Style = .standard,
    @DisplayStringBuilder _ content: () -> [DisplayBlock],
  ) {
    self.lineSeparator = separator
    self.format = format
    self.labelStyle = labelStyle
    self.blocks = content()
  }
}

extension DisplayString {
  /// The fully rendered text.
  public var text: String {
    blocks.output(
      lineSeparator: lineSeparator,
      labelStyle: labelStyle,
      format: format,
    )
  }

  /// One string per top-level block. Each string can contain multiple lines.
  public var renderedBlocks: [String] {
    blocks.renderedBlocks(labelStyle: labelStyle, format: format)
  }

  /// The rendered top-level blocks, before joining with the line separator.
  public var lines: [String] { renderedBlocks }

  /// Returns a copy that renders floating-point values with the supplied number
  /// of decimal places.
  public func decimalPlaces(_ places: Int) -> DisplayString {
    var newFormat = format
    newFormat.decimalPlaces = places
    return DisplayString(blocks, separator: lineSeparator, format: newFormat, labelStyle: labelStyle)
  }

  /// Returns a copy with a default style for outer and component labels.
  /// A ``Labeled/labelStyle(_:)`` override takes precedence inside that pair’s value.
  public func labelStyle(_ style: AbbreviableLabel.Style) -> DisplayString {
    DisplayString(blocks, separator: lineSeparator, format: format, labelStyle: style)
  }
}

extension Array where Element == DisplayBlock {
  /// Renders and joins the display blocks.
  public func output(
    lineSeparator: String = "\n",
    labelStyle: AbbreviableLabel.Style = .standard,
    format: FloatDisplayFormat = .default,
  ) -> String {
    renderedBlocks(labelStyle: labelStyle, format: format).joined(lineSeparator)
  }

  /// Renders each display block independently. Each string can contain multiple lines.
  public func renderedBlocks(
    labelStyle: AbbreviableLabel.Style = .standard,
    format: FloatDisplayFormat = .default,
  ) -> [String] {
    map { $0.displayString(using: format, labels: labelStyle) }
  }

  /// Returns the rendered strings at their original block boundaries.
  public func lines(
    labelStyle: AbbreviableLabel.Style = .standard,
    format: FloatDisplayFormat = .default,
  ) -> [String] {
    renderedBlocks(labelStyle: labelStyle, format: format)
  }
}
