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
    self.indentation = indentation
  }

  public func render(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style = .standard,
  ) -> String {

    let blocks =
      content.isEmpty
      ? ["(No items)"]
      : content.map {
        $0.render(using: format, with: labelStyle)
      }

    let elements = indentedElements(renderedBlocks: blocks)

    let result = elements.reduce(into: "") { partial, item in
      partial += "\n" + item
    }

    let effectiveTitle = title ?? ""

    return effectiveTitle + result + "\n"

  }

  private func indentedElements(
    renderedBlocks: [String],
//    indent: String = "  ",
//    isLastElement: Bool = false,
  ) -> [String] {
    let builder = LineRenderer(
      displayStyle: displayStyle,
      indentation: indentation
    )
    return builder.indentedLines(renderedBlocks)
  }
}

//extension Indented {
//  /// for ``DisplayStringBuilder``
//  static func makeFromLines (_ indentedLines: IndentedLines) -> Self {
//    let blocks: [DisplayBlock] = indentedLines.lines.map {
//      DisplayBlock.text(DisplayFragment($0))
//    }
//    return Self.init(title: indentedLines.title, content: blocks)
//  }
//
//}
