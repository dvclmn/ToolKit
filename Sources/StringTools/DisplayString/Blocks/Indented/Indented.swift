//
//  Model+Indented.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/10/2025.
//

import Foundation

/// A display block that renders nested content with tree-style indentation.
public struct Indented: Sendable {
  /// Optional text rendered before the indented content.
  public let title: String?
  
  /// The blocks rendered inside the indented section.
  public let content: [DisplayBlock]
  
  public let displayStyle: DisplayStyle
  /// Spaces before each plain line or after the leading glyph on tree continuation lines. Negative widths use zero spaces.
  public let indentation: Int
}

extension Indented {
  /// Creates an indented block from a result-builder body.
  public init(
    _ title: String? = nil,
    displayStyle: DisplayStyle = .treeGlyphs(.standard),
    indentation: Int = 2,
    @DisplayStringBuilder content: () -> [DisplayBlock],
  ) {
    self.title = title
    self.content = content()
    self.displayStyle = displayStyle
    self.indentation = max(0, indentation)
  }

  func render(
    using format: FloatDisplayFormat,
    with inheritedLabelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> String {

    let renderedBlocks =
      content.isEmpty
      ? ["(No items)"]
      : content.map {
        $0.displayString(
          using: format,
          labels: inheritedLabelStyle,
          delimiter: delimiter
        )
      }

    let renderer = LineRenderer(displayStyle: displayStyle, indentation: indentation)
    let indentedLines = renderer.indentedLines(renderedBlocks)

    let result = indentedLines.reduce(into: "") { output, line in
      output += "\n" + line
    }

    let effectiveTitle = title ?? ""

    return effectiveTitle + result + "\n"

  }
}
