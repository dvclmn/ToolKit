//
//  DisplayGroup.swift
//  ToolKit
//
//  Created by Dave Coleman on 28/11/2026.
//

import CoreTools

/// Groups display blocks so they can share a visual label preference.
///
/// The builder inserts the group's blocks in order at the group's position.
public struct DisplayGroup: Sendable {
  private let content: [DisplayBlock]
  private var labelDisplayOverride: LabelDisplay?

  public init(@DisplayStringBuilder content: () -> [DisplayBlock]) {
    self.content = content()
  }

  /// Returns a copy with a default visual display for its labelled blocks.
  ///
  /// Explicit label preferences and defaults from inner groups take precedence.
  public func labelDisplay(_ display: LabelDisplay) -> Self {
    var result = self
    result.labelDisplayOverride = display
    return result
  }

  var blocks: [DisplayBlock] {
    guard let labelDisplayOverride else { return content }
    return content.map { $0.withDefaultLabelDisplay(labelDisplayOverride) }
  }
}

private extension DisplayBlock {
  func withDefaultLabelDisplay(_ display: LabelDisplay) -> Self {
    switch self {
      case .labeled(let label) where label.labelDisplayOverride == nil:
        return .labeled(label.labelDisplay(display))
      case .indented(let section):
        return .indented(
          Indented(
            section.title,
            displayStyle: section.displayStyle,
            indentation: section.indentation,
          ) {
            section.content.map { $0.withDefaultLabelDisplay(display) }
          }
        )
      default:
        return self
    }
  }
}
