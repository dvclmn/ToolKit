//
//  AbbreviableLabel+Style.swift
//  ToolKit
//
//  Created by Dave Coleman on 23/2/2026.
//

extension AbbreviableLabel {
  /// Controls how an ``AbbreviableLabel`` is rendered.
  public enum Style: Equatable, Sendable {
    /// Render the standard label.
    case standard

    /// Render the abbreviated label when available.
    case abbreviated

    /// Render the value without its label or label/value separator.
    case omitted
  }
}

extension AbbreviableLabel.Style {
  public var isAbbreviated: Bool {
    if case .abbreviated = self {
      return true
    }
    return false
  }
}
