//
//  FloatDisplayFormat+Style.swift
//  ToolKit
//
//  Created by Dave Coleman on 26/11/2026.
//

extension FloatDisplayFormat {

  /// How the renderer interprets the input value.
  public enum Style: Equatable, Sendable {
    case number
    /// Renders a ratio as a percentage, with `1.0` representing `100%`.
    case percent
  }

}
